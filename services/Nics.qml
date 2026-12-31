pragma Singleton
import Quickshell
import QtQuick

// Cartes réseau et réseaux virtuels : du XML de libvirt aux formulaires, et retour.
// Le XML d'origine est modifié sur place : ce que le panneau ne connaît pas est gardé
Singleton {
    id: root

    readonly property var modes: ({ nat: "Internet partagé", route: "Routé", none: "Isolé", bridge: "Pont", open: "Ouvert" })

    function find(xml, re) {
        return Virt.find(xml, re)
    }
    function safe(text) {
        return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/'/g, "&apos;")
    }
    // Remplace un élément (ou l'enlève si text est vide) ; l'ordre n'a pas d'importance pour libvirt
    function put(xml, tag, text, parent) {
        const gone = xml.replace(new RegExp("\\n?[ \\t]*<" + tag + "(?:\\s[^>]*)?(?:/>|>[^]*?</" + tag + ">)", "g"), "")
        return text === "" ? gone : gone.replace(new RegExp("\\s*</" + parent + ">\\s*$"), "\n      " + text + "\n</" + parent + ">")
    }

    // ── Adresses ──

    function number(ip) {
        const m = ip.match(/^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/)
        return m && m.slice(1).every(n => Number(n) < 256) ? m.slice(1).reduce((t, n) => t * 256 + Number(n), 0) : -1
    }
    function dotted(n) {
        return [16777216, 65536, 256, 1].map(d => Math.floor(n / d) % 256).join(".")
    }
    function isIp(text) {
        return number(text) >= 0 || /^[0-9a-fA-F:]+$/.test(text) && text.includes(":")
    }
    // Première et dernière adresse utilisable d'un réseau
    function bounds(address, prefix) {
        const size = Math.pow(2, 32 - prefix)
        const start = Math.floor(number(address) / size) * size
        return [start + 1, start + size - 2]
    }
    function within(ip, address, prefix) {
        const b = bounds(address, prefix)
        return number(ip) >= b[0] && number(ip) <= b[1]
    }
    function list(text) {
        return text.split(/[\s,;]+/).filter(t => t !== "")
    }
    function randomMac() {
        const pair = () => Math.floor(Math.random() * 256).toString(16).padStart(2, "0")
        return ["52", "54", "00", pair(), pair(), pair()].join(":")
    }

    // ── Cartes ──

    // libvirt compte en Kio par seconde
    function megabits(kib) {
        return kib === "" ? "" : String(Math.round(Number(kib) * 8192 / 1e5) / 10)
    }
    function kibibytes(text) {
        return Math.max(1, Math.round(Number(text.replace(",", ".")) * 1e6 / 8192))
    }
    function read(xml) {
        const type = find(xml, /<interface type='([^']+)'/)
        return {
            raw: xml,
            mac: find(xml, /<mac address='([^']+)'/).toLowerCase(),
            kind: ["network", "bridge", "direct", "user"].includes(type) ? type : "other",
            source: find(xml, /<source [^>]*?(?:network|bridge|dev)='([^']+)'/),
            model: find(xml, /<model type='([^']+)'/),
            link: !/<link state='down'/.test(xml),
            isolated: /<port isolated='yes'/.test(xml),
            mtu: find(xml, /<mtu size='(\d+)'/),
            down: megabits(find(xml, /<inbound [^>]*average='(\d+)'/)),
            up: megabits(find(xml, /<outbound [^>]*average='(\d+)'/))
        }
    }
    // Réservation et DNS d'une carte dans son réseau
    function networkFor(kind, source, networks) {
        return kind === "network" ? networks.find(n => n.name === source) || null : null
    }
    function hostOf(nic, networks) {
        const n = networkFor(nic.kind, nic.source, networks)
        const host = n ? n.hosts.find(h => h.mac === nic.mac) : null
        return { ip: host ? host.ip : "", name: host ? host.name : "", dns: n ? dnsOf(n.config, nic.mac) : "" }
    }
    function formOf(nic, networks) {
        return Object.assign({}, nic, { raw: undefined, now: undefined, addresses: undefined }, hostOf(nic, networks))
    }

    function sourceXml(f) {
        return f.kind === "network" ? "<source network='" + safe(f.source) + "'/>" : f.kind === "bridge" ? "<source bridge='" + safe(f.source) + "'/>"
            : f.kind === "direct" ? "<source dev='" + safe(f.source) + "' mode='bridge'/>" : ""
    }
    // before : la même carte avant modification ; seuls les réglages changés touchent au XML
    function write(xml, before, f) {
        let x = xml
        if (f.kind !== before.kind || f.source !== before.source) {
            x = x.replace(/<interface type='[^']+'/, "<interface type='" + f.kind + "'")
            x = put(x, "source", sourceXml(f), "interface")
            // Nom de carte propre à l'ancien branchement
            if (f.kind !== before.kind)
                x = put(x, "target", "", "interface")
        }
        if (f.mac !== before.mac)
            x = put(x, "mac", "<mac address='" + f.mac + "'/>", "interface")
        if (f.model !== before.model)
            x = put(x, "model", "<model type='" + safe(f.model) + "'/>", "interface")
        if (f.link !== before.link)
            x = put(x, "link", f.link ? "" : "<link state='down'/>", "interface")
        const canIsolate = f.kind === "network" || f.kind === "bridge"
        if (f.isolated !== before.isolated || !canIsolate)
            x = put(x, "port", f.isolated && canIsolate ? "<port isolated='yes'/>" : "", "interface")
        if (f.mtu !== before.mtu)
            x = put(x, "mtu", f.mtu === "" ? "" : "<mtu size='" + f.mtu + "'/>", "interface")
        if (f.down !== before.down || f.up !== before.up)
            x = put(x, "bandwidth", f.down === "" && f.up === "" ? "" : "<bandwidth>"
                + (f.down === "" ? "" : "<inbound average='" + kibibytes(f.down) + "'/>") + (f.up === "" ? "" : "<outbound average='" + kibibytes(f.up) + "'/>") + "</bandwidth>", "interface")
        return x
    }

    // Étapes à faire faire à nics.sh pour enregistrer une carte
    function plan(m, nic, f, networks) {
        const steps = []
        const blank = { kind: "", source: "", mac: "", model: "", link: true, isolated: false, mtu: "", down: "", up: "" }
        const last = []
        if (nic) {
            const xml = write(nic.raw, nic, f)
            if (xml !== nic.raw)
                steps.push("define-nic " + nic.mac + "\n" + xml)
            if (m.running && xml !== nic.raw) {
                // Carte, modèle et MTU sont fixés à l'allumage
                const fixed = !nic.now || f.mac !== nic.now.mac || f.model !== nic.now.model || f.mtu !== nic.now.mtu || f.kind !== nic.now.kind
                last.push("live-nic\n" + (fixed ? "<extinction-necessaire/>" : write(nic.now.raw, nic.now, f)))
            }
        } else {
            steps.push("add-nic\n" + write("<interface type='network'>\n</interface>", blank, f))
        }
        return steps.concat(hostSteps(nic, f, networks), last)
    }
    function removal(m, nic, networks) {
        return ["remove-nic " + nic.mac].concat(hostSteps(nic, null, networks))
    }
    // Réservation d'adresse et DNS : effacés de l'ancien réseau, inscrits dans le nouveau
    function hostSteps(nic, f, networks) {
        const steps = []
        const old = nic ? networkFor(nic.kind, nic.source, networks) : null
        const next = f ? networkFor(f.kind, f.source, networks) : null
        const was = nic ? hostOf(nic, networks) : { ip: "", name: "", dns: "" }
        const will = f && next && next.dhcp ? { ip: f.ip, name: f.name, dns: list(f.dns).join(", ") } : { ip: "", name: "", dns: "" }
        if (old === next && nic && f && nic.mac === f.mac && JSON.stringify(was) === JSON.stringify(will))
            return steps
        const hostXml = (mac, h) => "<host mac='" + mac + "'" + (h.name !== "" ? " name='" + safe(h.name) + "'" : "") + " ip='" + h.ip + "'/>"
        for (const n of old && next && old !== next ? [old, next] : [next || old]) {
            if (!n)
                continue
            let x = n.config
            if (n === old)
                x = setDns(setHost(x, nic.mac, ""), nic.mac, "")
            if (n === next)
                x = setDns(setHost(x, f.mac, will.ip === "" ? "" : hostXml(f.mac, will)), f.mac, will.dns)
            if (x === n.config)
                continue
            steps.push("define-net " + n.name + "\n" + x)
            // Le DNS ne change qu'en redémarrant le réseau ; une réservation passe à chaud
            const options = t => (t.match(/<dnsmasq:option /g) || []).length + ":" + (t.match(/<dnsmasq:option [^>]*>/g) || []).join("")
            if (options(x) !== options(n.config)) {
                steps.push("restart-net " + n.name)
            } else if (n.active) {
                if (n === old && was.ip !== "")
                    steps.push("drop-host " + n.name + "\n" + hostXml(nic.mac, was))
                if (n === next && will.ip !== "")
                    steps.push("add-host " + n.name + "\n" + hostXml(f.mac, will))
            }
        }
        return steps
    }
    function setHost(xml, mac, host) {
        const gone = xml.replace(new RegExp("\\n?[ \\t]*<host mac='" + mac + "'[^>]*(?:/>|>[^]*?</host>)", "gi"), "")
        return host === "" ? gone : gone.replace(/(<ip (?![^>]*family='ipv6')[^>]*>[^]*?)(\s*<\/dhcp>)/, "$1\n      " + host + "$2")
    }

    // DNS propre à une machine : libvirt n'a pas ce réglage, son serveur DHCP (dnsmasq) si
    function tag(mac) {
        return "vm" + mac.replace(/:/g, "")
    }
    function dnsOf(xml, mac) {
        return find(xml, new RegExp("dhcp-option=tag:" + tag(mac) + ",option:dns-server,([^']+)'")).split(",").filter(t => t !== "").join(", ")
    }
    function setDns(xml, mac, servers) {
        if (dnsOf(xml, mac) === servers && servers !== "")
            return xml
        let x = xml.replace(new RegExp("\\n?[ \\t]*<dnsmasq:option value='[^']*(?:set|tag):" + tag(mac) + ",[^']*'/>", "g"), "")
            .replace(/\n?[ \t]*<dnsmasq:options>\s*<\/dnsmasq:options>/, "")
        if (servers === "")
            return x
        if (!/xmlns:dnsmasq=/.test(x))
            x = x.replace(/<network/, "<network xmlns:dnsmasq='http://libvirt.org/schemas/network/dnsmasq/1.0'")
        if (!/<dnsmasq:options>/.test(x))
            x = x.replace(/\s*<\/network>\s*$/, "\n  <dnsmasq:options>\n  </dnsmasq:options>\n</network>")
        return x.replace(/\s*<\/dnsmasq:options>/, "\n    <dnsmasq:option value='dhcp-mac=set:" + tag(mac) + "," + mac + "'/>\n    <dnsmasq:option value='dhcp-option=tag:"
            + tag(mac) + ",option:dns-server," + list(servers).join(",") + "'/>\n  </dnsmasq:options>")
    }

    // ── Réseaux ──

    function ipv4(xml) {
        return (xml.match(/<ip (?![^>]*family='ipv6')[^>]*?(?:\/>|>[^]*?<\/ip>)/) || [""])[0]
    }
    function dnsBlock(xml) {
        return (xml.match(/<dns(?:\s[^>]*)?>[^]*?<\/dns>/) || [""])[0]
    }
    function readNetwork(xml) {
        const ip = ipv4(xml)
        const dns = dnsBlock(xml)
        const mask = find(ip, /netmask='([^']+)'/)
        const prefix = find(ip, / prefix='(\d+)'/) || (mask === "" ? "" : String(number(mask).toString(2).replace(/0/g, "").length))
        const forward = (xml.match(/<forward[^>]*>/) || [""])[0]
        return {
            mode: forward === "" ? "none" : find(forward, /mode='([^']+)'/) || "nat",
            out: find(forward, /dev='([^']+)'/),
            address: find(ip, /address='([\d.]+)'/),
            prefix: prefix,
            dhcp: /<range /.test(ip) || /<host mac/.test(ip),
            first: find(ip, /<range [^>]*start='([^']+)'/),
            last: find(ip, /<range [^>]*end='([^']+)'/),
            hosts: (ip.match(/<host [^>]*mac='[^>]*>/g) || []).map(h => ({ mac: find(h, /mac='([^']+)'/).toLowerCase(), ip: find(h, / ip='([^']+)'/), name: find(h, / name='([^']+)'/) })),
            dns: (dns.match(/<forwarder addr='[^']+'\/>/g) || []).map(d => find(d, /addr='([^']+)'/)).join(", "),
            domain: find(xml, /<domain [^>]*name='([^']+)'/),
            records: Virt.blocks(dns, "host").map(h => find(h, /ip='([^']+)'/) + " " + (h.match(/<hostname>[^<]+/g) || []).map(n => n.slice(10)).join(" "))
        }
    }
    // Pour comparer un réseau qui tourne à ses réglages enregistrés (libvirt en complète certains)
    function signature(xml) {
        return JSON.stringify(readNetwork(xml)) + (xml.match(/<dnsmasq:option [^>]*>/g) || []).join("")
    }
    function lines(text) {
        return text.split("\n").map(l => l.trim()).filter(l => l !== "")
    }
    function writeNetwork(xml, f) {
        const before = readNetwork(xml)
        let x = xml
        if (f.mode !== before.mode || f.out !== before.out)
            x = put(x, "forward", f.mode === "none" ? "" : "<forward mode='" + f.mode + "'" + (f.out !== "" ? " dev='" + safe(f.out) + "'" : "") + "/>", "network")
        if (f.domain !== before.domain)
            x = put(x, "domain", f.domain === "" ? "" : "<domain name='" + safe(f.domain) + "'/>", "network")

        // Adresses : bloc refait, sauf ce qui sert au démarrage par le réseau
        const old = ipv4(x)
        const boot = (old.match(/<bootp [^>]*\/>/) || [""])[0]
        const tftp = (old.match(/<tftp [^>]*\/>/) || [""])[0]
        const block = f.address === "" ? "" : "<ip address='" + f.address + "' prefix='" + f.prefix + "'>" + tftp + (f.dhcp ? "\n    <dhcp>\n      <range start='" + f.first + "' end='" + f.last + "'/>\n"
            + lines(f.hosts).map(l => l.split(/\s+/)).map(h => "      <host mac='" + h[0].toLowerCase() + "'" + (h[2] ? " name='" + safe(h[2]) + "'" : "") + " ip='" + h[1] + "'/>\n").join("") + boot + "    </dhcp>" : "") + "\n  </ip>"
        x = old !== "" ? x.replace(old, () => block) : x.replace(/\s*<\/network>\s*$/, () => "\n  " + block + "\n</network>")

        // DNS : serveurs et noms remplacés, le reste du bloc gardé
        const dns = dnsBlock(x) || (x.match(/<dns [^>]*\/>/) || [""])[0]
        const inside = dns.replace(/^<dns[^>]*>/, "").replace(/<\/dns>$/, "").replace(/\s*<forwarder addr='[^']+'\/>/g, "").replace(/\s*<host [^]*?<\/host>/g, "").trim()
        const content = list(f.dns).map(d => "<forwarder addr='" + d + "'/>").join("")
            + lines(f.records).map(l => l.split(/\s+/)).map(r => "<host ip='" + r[0] + "'>" + r.slice(1).map(n => "<hostname>" + safe(n) + "</hostname>").join("") + "</host>").join("") + inside
        const head = (dns.match(/^<dns[^>\/]*/) || ["<dns"])[0]
        x = put(x, "dns", content === "" && head === "<dns" ? "" : head + ">" + content + "</dns>", "network")
        return x
    }
}
