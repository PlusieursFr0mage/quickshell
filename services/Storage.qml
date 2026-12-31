pragma Singleton
import Quickshell
import QtQuick

// Disques et dossiers partagés d'une machine : du XML de libvirt aux formulaires, et retour.
// Le XML d'origine est modifié sur place : ce que le panneau ne connaît pas est gardé
Singleton {
    id: root

    function find(xml, re) {
        return Virt.find(xml, re)
    }
    // Pose un attribut sur le premier élément de ce nom, ou l'enlève si value est vide
    function attribute(xml, tag, name, value) {
        return xml.replace(new RegExp("<" + tag + "(?=[\\s/>])[^>]*>"), t => {
            const bare = t.replace(new RegExp(" " + name + "='[^']*'"), "")
            return value === "" ? bare : bare.replace(/(\/?>)$/, () => " " + name + "='" + Nics.safe(value) + "'" + t.match(/\/?>$/)[0])
        })
    }

    // ── Disques ──

    // Mo par seconde
    function mega(bytes) {
        return bytes === "" || bytes === "0" ? "" : String(Math.round(Number(bytes) / 1e4) / 100).replace(".", ",")
    }
    function bytes(text) {
        return text === "" ? 0 : Math.round(Number(text.replace(",", ".")) * 1e6)
    }
    function read(xml) {
        const driver = (xml.match(/<driver [^>]*>/) || [""])[0]
        const both = find(xml, /<total_bytes_sec>(\d+)/)
        return {
            raw: xml,
            target: find(xml, /<target dev='([^']+)'/),
            path: find(xml, /<source [^>]*?(?:file|dev|name|volume)='([^']+)'/),
            cd: /device='cdrom'/.test(xml),
            write: !/<readonly\/>/.test(xml),
            device: /<disk type='block'/.test(xml),
            bus: find(xml, /<target [^>]*bus='([^']+)'/),
            format: find(driver, / type='([^']+)'/),
            cache: find(driver, / cache='([^']+)'/),
            io: find(driver, / io='([^']+)'/),
            trim: / discard='unmap'/.test(driver),
            zeroes: / detect_zeroes='(on|unmap)'/.test(driver),
            readonly: /<readonly\/>/.test(xml),
            shared: /<shareable\/>/.test(xml),
            serial: find(xml, /<serial>([^<]*)/),
            readMax: mega(find(xml, /<read_bytes_sec>(\d+)/) || both),
            writeMax: mega(find(xml, /<write_bytes_sec>(\d+)/) || both),
            operations: find(xml, /<total_iops_sec>(\d+)/),
            order: Number(find(xml, /<boot order='(\d+)'/) || 0)
        }
    }
    readonly property var fields: ["bus", "cache", "io", "trim", "zeroes", "readonly", "shared", "serial", "readMax", "writeMax", "operations"]
    // Réglages enregistrés que la machine allumée n'a pas encore pris
    function pending(d) {
        return d.now === null || fields.concat(d.cd ? [] : ["path"]).some(k => d.now[k] !== d[k])
    }
    // Premier emplacement libre sur ce bus : vda, vdb… ou sda, sdb…
    function freeTarget(m, bus, except) {
        const prefix = bus === "virtio" ? "vd" : bus === "ide" ? "hd" : bus === "fdc" ? "fd" : "sd"
        const taken = m.storage.concat(m.storage.map(d => d.now).filter(d => d)).filter(d => d.target !== except).map(d => d.target)
        for (let i = 0; i < 26; i++)
            if (!taken.includes(prefix + String.fromCharCode(97 + i)))
                return prefix + String.fromCharCode(97 + i)
        return prefix + "z"
    }
    // Seuls les réglages changés touchent au XML
    function write(m, xml, before, f) {
        let x = xml
        if (f.bus !== before.bus) {
            x = Nics.put(x, "address", "", "disk")
            x = Nics.put(x, "target", "<target dev='" + freeTarget(m, f.bus, before.target) + "' bus='" + f.bus + "'/>", "disk")
        }
        if (!/<driver /.test(x))
            x = Nics.put(x, "driver", "<driver name='qemu'/>", "disk")
        if (f.cache !== before.cache)
            x = attribute(x, "driver", "cache", f.cache)
        if (f.io !== before.io)
            x = attribute(x, "driver", "io", f.io)
        if (f.trim !== before.trim)
            x = attribute(x, "driver", "discard", f.trim ? "unmap" : "")
        if (f.zeroes !== before.zeroes || f.trim !== before.trim)
            x = attribute(x, "driver", "detect_zeroes", !f.zeroes ? "" : f.trim ? "unmap" : "on")
        if (f.readonly !== before.readonly)
            x = Nics.put(x, "readonly", f.readonly ? "<readonly/>" : "", "disk")
        if (f.shared !== before.shared)
            x = Nics.put(x, "shareable", f.shared ? "<shareable/>" : "", "disk")
        if (f.serial !== before.serial)
            x = Nics.put(x, "serial", f.serial === "" ? "" : "<serial>" + Nics.safe(f.serial) + "</serial>", "disk")
        if (f.readMax !== before.readMax || f.writeMax !== before.writeMax || f.operations !== before.operations) {
            // libvirt refuse un total à côté d'une limite par sens : ces lignes-là sont refaites, les autres gardées
            const kept = (x.match(/<iotune>([^]*?)<\/iotune>/) || ["", ""])[1].replace(/\s*<(?:total|read|write)_(?:bytes|iops)_sec>\d+<\/\w+>/g, "").trim()
            const line = (tag, n) => n > 0 ? "<" + tag + ">" + n + "</" + tag + ">" : ""
            const inside = line("read_bytes_sec", bytes(f.readMax)) + line("write_bytes_sec", bytes(f.writeMax)) + line("total_iops_sec", Number(f.operations || 0)) + kept
            x = Nics.put(x, "iotune", inside === "" ? "" : "<iotune>" + inside + "</iotune>", "disk")
        }
        return x
    }
    readonly property var blank: ({ target: "", bus: "", cache: "", io: "", trim: false, zeroes: false, readonly: false, shared: false, serial: "", readMax: "", writeMax: "", operations: "" })

    // Étapes de storage.sh. origin : d'où vient un nouveau disque, { kind, name, size, format, full, path }
    function add(m, f, origin, first) {
        const target = freeTarget(m, f.bus, "")
        const empty = origin.kind === "cd" && origin.path === ""
        const start = "<disk type='" + (origin.kind === "device" ? "block" : "file") + "' device='" + (origin.kind === "cd" ? "cdrom" : "disk") + "'>\n<driver name='qemu' type='" + (empty ? "raw" : "@FORMAT@") + "'/>\n"
            + (empty ? "" : "<source " + (origin.kind === "device" ? "dev" : "file") + "='@CHEMIN@'/>\n") + (origin.kind === "cd" ? "<readonly/>\n" : "") + "</disk>"
        const steps = origin.kind === "new" ? ["new-volume " + [origin.size, origin.format, origin.full ? "full" : "thin", origin.name].join(" ")]
            : origin.kind === "device" ? ["use-device " + origin.path] : empty ? [] : ["use-file " + origin.path]
        steps.push("add-disk " + target + "\n" + write(m, start, Object.assign({}, blank, { readonly: origin.kind === "cd" }), f))
        return first ? steps.concat(["first " + target]) : steps
    }
    // change : { size, iso } ou null pour chacun ; first : démarrer dessus
    function edit(m, d, f, change, first) {
        const steps = []
        if (change.size)
            steps.push("grow " + d.target + ":" + change.size + ":" + d.path)
        if (change.iso !== null)
            steps.push("cd " + d.target + ":" + change.iso)
        const xml = write(m, d.raw, d, f)
        // L'image du lecteur vient de changer : son XML d'avant ne vaut plus
        if (xml !== d.raw)
            steps.push("define-disk " + d.target + "\n" + (change.iso !== null ? Nics.put(xml, "source", "", "disk") : xml))
        // Dans cet ordre, l'image repasse après les autres réglages
        if (change.iso !== null && steps.length > 1)
            steps.push(steps.splice(steps.findIndex(s => s.startsWith("cd ")), 1)[0])
        if (m.running && ["readMax", "writeMax", "operations"].some(k => f[k] !== d[k]))
            steps.push("limits " + [d.target, bytes(f.readMax), bytes(f.writeMax), Number(f.operations || 0)].join(" "))
        if (first)
            steps.push("first " + (f.bus !== d.bus ? freeTarget(m, f.bus, d.target) : d.target))
        return steps
    }

    // ── Dossiers partagés ──

    function readShare(xml) {
        return {
            raw: xml,
            tag: find(xml, /<target dir='([^']+)'/),
            path: find(xml, /<source [^>]*?(?:dir|name|file|socket)='([^']+)'/),
            driver: find(xml, /<driver [^>]*type='([^']+)'/) || "9p",
            readonly: /<readonly\/>/.test(xml),
            cache: find(xml, /<cache mode='([^']+)'/),
            xattr: / xattr='on'/.test(xml)
        }
    }
    function writeShare(xml, before, f) {
        let x = xml
        if (f.path !== before.path)
            x = Nics.put(x, "source", "<source dir='" + Nics.safe(f.path) + "'/>", "filesystem")
        if (f.tag !== before.tag)
            x = Nics.put(x, "target", "<target dir='" + Nics.safe(f.tag) + "'/>", "filesystem")
        if (f.readonly !== before.readonly)
            x = Nics.put(x, "readonly", f.readonly ? "<readonly/>" : "", "filesystem")
        if (f.cache !== before.cache || f.xattr !== before.xattr) {
            if (!/<binary/.test(x))
                x = Nics.put(x, "binary", "<binary></binary>", "filesystem")
            x = x.replace(/<binary([^>]*)\/>/, "<binary$1></binary>")
            x = attribute(x, "binary", "xattr", f.xattr ? "on" : "")
            x = Nics.put(x, "cache", "", "binary")
            if (f.cache !== "")
                x = x.replace(/<\/binary>/, "<cache mode='" + f.cache + "'/></binary>")
            x = x.replace(/\n?[ \t]*<binary>\s*<\/binary>/, "")
        }
        return x
    }
    readonly property string newShare: "<filesystem type='mount' accessmode='passthrough'>\n<driver type='virtiofs'/>\n</filesystem>"
    function share(s, f) {
        const xml = writeShare(s ? s.raw : newShare, s || { path: "", tag: "", readonly: false, cache: "", xattr: false }, f)
        return (!s || f.path !== s.path ? ["folder " + f.path] : []).concat([(s ? "define-fs " + s.tag : "add-fs " + f.tag) + "\n" + xml])
    }
    function sharePending(s) {
        return s.now === null || ["path", "readonly", "cache", "xattr"].some(k => s.now[k] !== s[k])
    }
    // À taper dans la machine, en administrateur : monté tout de suite, et à chaque démarrage
    function mountCommand(s) {
        const place = "/mnt/" + s.tag
        const type = s.driver === "virtiofs" ? "virtiofs defaults,nofail" : "9p trans=virtio,version=9p2000.L,nofail"
        return "mkdir -p " + place + "; echo '" + s.tag + " " + place + " " + type + " 0 0' >> /etc/fstab; mount " + place
    }
}
