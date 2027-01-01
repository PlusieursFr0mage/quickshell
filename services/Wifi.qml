pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// État du Wi-Fi lu avec nmcli, et actions sur les réseaux
Singleton {
    id: root

    readonly property string script: Quickshell.shellPath("lib/wifi.sh")

    readonly property bool open: DockPanel.name === "wifi"
    property int page: 0                // 0 réseaux, 1 enregistrés, 2 interfaces
    property string selectedKey: ""
    property string message: ""
    property bool failed: false

    // ── État ──

    property string problem: "loading"  // "" | loading | nonmcli | stopped
    property bool hardware: true        // interrupteur matériel ou mode avion
    property bool on: false
    property var interfaces: []         // {name, state, connection, uuid, mac, driver, cidr, ip, gateway, dns, ip6, gateway6}
    property var available: []          // réseaux à portée, un par nom
    property var saved: []              // profils enregistrés
    property bool scanning: false

    property string chosen: ""          // interface choisie
    readonly property var iface: interfaces.find(i => i.name === chosen)
        || interfaces.find(i => i.state === "connected") || interfaces[0] || null
    readonly property string ifaceName: iface ? iface.name : ""
    readonly property bool usable: problem === "" && iface !== null && on

    readonly property var list: page === 0 ? available : page === 1 ? saved : []
    readonly property var selected: list.find(n => n.key === selectedKey) || null
    readonly property var active: available.find(n => n.active) || saved.find(n => n.active) || null

    // ── Mot de passe demandé : { ssid, security, uuid, retry } ; ssid vide = réseau masqué
    property var prompt: null
    property var revealed: ({ uuid: "", text: "" })

    // Connexion en cours
    property string busyKey: ""         // nom du réseau
    property var attempt: null

    function tell(text, isError) {
        message = text
        failed = isError === true
        if (text !== "")
            messageTimer.restart()
    }

    // ── Lecture de nmcli ──

    // Découpe « a:b\:c » en respectant les échappements de nmcli -t
    function fields(line) {
        const out = [""]
        for (let i = 0; i < line.length; i++) {
            if (line[i] === "\\" && i + 1 < line.length)
                out[out.length - 1] += line[++i]
            else if (line[i] === ":")
                out.push("")
            else
                out[out.length - 1] += line[i]
        }
        return out
    }
    // Blocs « clé:valeur » séparés par une ligne vide
    function blocks(text) {
        return text.split(/\n\s*\n/).filter(b => b.trim() !== "").map(b => {
            const o = {}
            for (const line of b.split("\n")) {
                const i = line.indexOf(":")
                if (i > 0) {
                    const key = line.slice(0, i).replace(/\[\d+\]$/, "")
                    o[key] = o[key] ? o[key] + ", " + line.slice(i + 1) : line.slice(i + 1)
                }
            }
            return o
        })
    }

    function securityOf(text) {
        if (/802\.1X/.test(text))
            return "enterprise"
        if (/WPA[12]/.test(text))
            return "wpa-psk"
        if (/WPA3|SAE/.test(text))
            return "sae"
        if (/OWE/.test(text))
            return "owe"
        return /WEP/.test(text) ? "wep" : "none"
    }
    function bandOf(freq) {
        return freq < 3000 ? "2,4 GHz" : freq < 5925 ? "5 GHz" : "6 GHz"
    }

    function parse(text) {
        if (text === "nonmcli" || text === "stopped") {
            problem = text
            return
        }
        const part = text.split("\x1e")
        if (part.length < 6)
            return

        const radio = fields(part[0].trim())
        hardware = radio[0] !== "disabled"
        on = radio[1] === "enabled" && hardware

        // Interfaces
        const info = {}
        for (const b of blocks(part[5]))
            info[b["GENERAL.DEVICE"]] = b
        interfaces = part[1].split("\n").map(l => fields(l)).filter(f => f[1] === "wifi").map(f => {
            const b = info[f[0]] || {}
            return {
                name: f[0],
                state: f[2].replace(/ .*/, ""),
                connection: f[3] || "",
                uuid: f[4] || "",
                mac: b["GENERAL.HWADDR"] || "",
                driver: b["GENERAL.DRIVER"] || "",
                cidr: (b["IP4.ADDRESS"] || "").split(", ")[0],
                ip: (b["IP4.ADDRESS"] || "").replace(/\/\d+/g, ""),
                gateway: b["IP4.GATEWAY"] === "--" ? "" : b["IP4.GATEWAY"] || "",
                dns: b["IP4.DNS"] || "",
                ip6: (b["IP6.ADDRESS"] || "").split(", ").filter(a => !a.startsWith("fe80"))[0] || "",
                gateway6: b["IP6.GATEWAY"] || ""
            }
        })
        const device = ifaceName

        // Profils enregistrés
        const times = {}
        for (const line of part[3].split("\n")) {
            const f = fields(line)
            times[f[0]] = { last: Number(f[2]) || 0, active: f[3] === "yes" }
        }
        const profiles = blocks(part[4]).filter(b => b["802-11-wireless.mode"] !== "ap").map(b => {
            const uuid = b["connection.uuid"]
            const mgmt = b["802-11-wireless-security.key-mgmt"] || ""
            return {
                uuid: uuid,
                name: b["connection.id"],
                ssid: b["802-11-wireless.ssid"],
                auto: b["connection.autoconnect"] === "yes",
                metered: b["connection.metered"] === "yes",
                security: mgmt === "" || mgmt === "--" ? "none" : /eap/.test(mgmt) ? "enterprise"
                    : mgmt === "none" ? "wep" : mgmt,
                last: (times[uuid] || {}).last || 0,
                active: (times[uuid] || {}).active === true
            }
        // Profil créé par la connexion en cours : ignoré jusqu'à son succès
        }).filter(p => !(attempt !== null && attempt.uuid === "" && p.ssid === busyKey))
            .sort((a, b) => (b.active - a.active) || b.last - a.last)

        // Réseaux à portée : la meilleure borne de chaque nom
        const near = {}
        for (const line of part[2].split("\n")) {
            const f = fields(line)
            if (f.length < 9 || f[8] !== device || f[1] === "")
                continue
            const used = f[0] === "*"
            const signal = Number(f[6])
            const known = near[f[1]]
            if (known && !used && (known.active || known.signal >= signal)) {
                known.count++
                continue
            }
            const freq = parseInt(f[4])
            near[f[1]] = {
                ssid: f[1], active: used, bssid: f[2], channel: f[3], band: bandOf(freq),
                rate: f[5], signal: signal, label: f[7] || "Ouvert", security: securityOf(f[7]),
                count: known ? known.count + 1 : 1
            }
        }

        const merge = (ssid, n, p) => ({
            key: "", ssid: ssid, inRange: n !== undefined,
            active: p ? p.active : n ? n.active : false,
            signal: n ? n.signal : 0,
            band: n ? n.band : "", channel: n ? n.channel : "", rate: n ? n.rate : "",
            bssid: n ? n.bssid : "", count: n ? n.count : 0,
            security: n ? n.security : p.security,
            label: n ? n.label : ({ none: "Ouvert", enterprise: "802.1X", sae: "WPA3", owe: "OWE", wep: "WEP" })[p.security] || "WPA",
            uuid: p ? p.uuid : "", name: p ? p.name : ssid,
            auto: p ? p.auto : false, metered: p ? p.metered : false, last: p ? p.last : 0
        })
        available = Object.keys(near).map(ssid => {
            const m = merge(ssid, near[ssid], profiles.find(p => p.ssid === ssid))
            m.active = near[ssid].active || m.active
            m.key = ssid
            return m
        }).sort((a, b) => (b.active - a.active) || ((b.uuid !== "") - (a.uuid !== "")) || b.signal - a.signal)
        saved = profiles.map(p => {
            const m = merge(p.ssid, near[p.ssid], p)
            m.key = p.uuid
            return m
        })
        problem = ""
    }

    // ── Textes ──

    function isBusy(n) {
        return n !== null && busyKey !== "" && n.ssid === busyKey
    }
    function sign(n) {
        if (!n)
            return "wave"
        return n.active ? "wave" : n.security === "none" || n.security === "owe" ? "open"
            : n.security === "enterprise" ? "key" : "lock"
    }
    function stateText(n) {
        if (isBusy(n))
            return "Connexion…"
        if (n.active)
            return "Connecté"
        if (!n.inRange)
            return "Hors de portée"
        return n.uuid !== "" ? "Enregistré" : n.label
    }
    function actionText(n) {
        return isBusy(n) ? "Annuler" : n.active ? "Déconnecter" : "Connecter"
    }
    function canAct(n) {
        return isBusy(n) || (busyKey === "" && (n.active || n.inRange || n.uuid !== ""))
    }

    // Messages de nmcli, en français
    function explain(text, ssid) {
        if (/[Ss]ecrets were required|802-11-wireless-security\.psk|\bpsk\b/.test(text))
            return "Mot de passe refusé par " + ssid
        if (/could not be found|No network with SSID/.test(text))
            return ssid + " n’est plus à portée"
        if (/IP configuration/.test(text))
            return ssid + " ne donne pas d’adresse IP"
        if (/ipv[46]\.|IPv[46] address/.test(text))
            return "Adresse refusée par NetworkManager : vérifie les champs"
        if (/[Tt]imeout/.test(text))
            return ssid + " ne répond pas"
        if (/[Ii]nsufficient privileges|[Nn]ot authorized/.test(text))
            return "NetworkManager refuse : droits insuffisants"
        return text.replace(/^Error:\s*/, "").split("\n")[0] || "Échec de la connexion à " + ssid
    }

    // ── Configuration d'un réseau : adresse, DNS, carte ──

    // null, ou { uuid, name, values } avec les valeurs brutes de nmcli
    property var config: null
    property bool applying: false

    function openConfig(uuid, name) {
        if (uuid === "" || settingsReader.running)
            return
        settingsReader.target = { uuid: uuid, name: name }
        settingsReader.command = ["sh", script, "settings", uuid]
        settingsReader.running = true
    }

    // wanted : { propriété: valeur } ; seules les différences sont envoyées
    function saveConfig(wanted) {
        if (orders.running)
            return
        const old = config.values
        const keys = Object.keys(wanted).filter(k => wanted[k] !== old[k])
        if (keys.length === 0) {
            config = null
            return
        }
        const using = interfaces.find(i => i.uuid === config.uuid)
        // L'adresse MAC et l'énergie demandent une vraie reconnexion
        const mode = !using ? "save" : keys.some(k => k.startsWith("802-11")) ? "up" : "reapply"
        const pairs = values => keys.reduce((list, k) => list.concat([k, values[k]]), [])
        applying = true
        tell("", false)
        order(["configure", config.uuid, using ? using.name : ifaceName, mode, String(keys.length * 2)]
            .concat(pairs(wanted), pairs(old)), using ? "Réglages appliqués à " + config.name : "Réglages enregistrés pour " + config.name)
    }

    // ── Actions ──

    function act(n) {
        if (!n || !usable || !canAct(n))
            return
        if (isBusy(n)) {
            cancel()
        } else if (n.active) {
            order(["down", ifaceName], n.ssid + " est déconnecté")
        } else if (n.uuid !== "") {
            connect(n.ssid, n.security, ["up", n.uuid, ifaceName], "", n.uuid)
        } else if (n.security === "enterprise") {
            tell("Réseau d’entreprise : crée-le une fois avec « nmtui », il apparaîtra ici", true)
        } else if (n.security === "wep") {
            tell("Sécurité WEP, trop ancienne : non prise en charge", true)
        } else if (n.security === "none" || n.security === "owe") {
            connect(n.ssid, n.security, ["create", ifaceName, n.ssid, n.security, "no"], "", "")
        } else {
            prompt = { ssid: n.ssid, security: n.security, uuid: "", retry: false }
        }
    }

    function askHidden() {
        prompt = { ssid: "", security: "", uuid: "", retry: false }
    }

    // Réponse à la fenêtre de mot de passe
    function submit(ssid, password) {
        const p = prompt
        prompt = null
        if (p.uuid !== "")
            connect(p.ssid, p.security, ["repass", p.uuid, ifaceName], password, p.uuid)
        else if (p.ssid !== "")
            connect(p.ssid, p.security, ["create", ifaceName, p.ssid, p.security, "no"], password, "")
        else
            connect(ssid, password === "" ? "none" : "wpa-psk",
                ["create", ifaceName, ssid, password === "" ? "none" : "wpa-psk", "yes"], password, "")
    }

    function connect(ssid, security, args, password, uuid) {
        tell("", false)
        attempt = { ssid: ssid, security: security, uuid: uuid, password: password, cancelled: false,
            hidden: args[0] === "create" && args[4] === "yes" }
        busyKey = ssid
        connector.answer = ""
        connector.command = ["sh", script].concat(args)
        connector.running = true
    }

    function cancel() {
        attempt.cancelled = true
        connector.signal(15)
    }

    function finish(answer) {
        const a = attempt
        const m = answer.match(/MUSEN\t(ok|error)\t([^]*)/)
        busyKey = ""
        attempt = null
        refresh()
        if (!open)
            return
        if (a.cancelled) {
            tell("Connexion annulée", false)
        } else if (m && m[1] === "ok") {
            tell("Connecté à " + a.ssid, false)
        } else {
            const text = m ? m[2].trim() : ""
            const reason = explain(text, a.ssid)
            tell(reason, true)
            // Mauvais mot de passe : on le redemande
            if (reason.startsWith("Mot de passe") && (a.security === "wpa-psk" || a.security === "sae") && !a.hidden)
                prompt = { ssid: a.ssid, security: a.security, uuid: a.uuid, retry: true }
        }
    }

    // Petite commande, avec un message une fois faite
    property string doneText: ""
    function order(args, done) {
        if (orders.running)
            return
        doneText = done
        orders.command = ["sh", script].concat(args)
        orders.running = true
    }

    function forget(n) {
        order(["forget", n.uuid], n.name + " a été oublié")
    }
    function setAuto(n) {
        order(["set", n.uuid, "connection.autoconnect", n.auto ? "no" : "yes"], "")
    }
    function setMetered(n) {
        order(["set", n.uuid, "connection.metered", n.metered ? "unknown" : "yes"], "")
    }
    function setPower(value) {
        tell("", false)
        order(["radio", value ? "on" : "off"], "")
    }
    function reveal(n) {
        if (revealed.uuid === n.uuid) {
            revealed = { uuid: "", text: "" }
            return
        }
        secret.uuid = n.uuid
        secret.command = ["sh", script, "password", n.uuid]
        secret.running = true
    }

    function scan() {
        if (!usable || scanner.running || busyKey !== "")
            return
        scanning = true
        scanner.command = ["sh", script, "scan", ifaceName]
        scanner.running = true
    }

    function select(step) {
        const i = list.findIndex(n => n.key === selectedKey)
        const next = list[Math.max(0, Math.min(list.length - 1, i + step))]
        if (next)
            selectedKey = next.key
    }

    function refresh() {
        if (reader.running)
            reader.again = true
        else
            reader.running = true
    }

    // Une connexion ou un réglage en cours se termine panneau fermé
    onOpenChanged: {
        if (open) {
            tell("", false)
            refresh()
            scan()
        } else {
            prompt = null
            config = null
            revealed = { uuid: "", text: "" }
        }
    }

    onPageChanged: {
        selectedKey = ""
        config = null
    }
    onSelectedKeyChanged: revealed = { uuid: "", text: "" }
    onChosenChanged: refresh()
    onUsableChanged: if (usable && open) scan()

    // ── Processus ──

    Process {
        id: reader
        property bool again: false
        running: true
        command: ["sh", root.script, "state"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
        onExited: {
            if (again) {
                again = false
                Qt.callLater(root.refresh)
            }
        }
    }

    // nmcli signale chaque changement ; on relit une fois le calme revenu
    Process {
        running: root.open
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: settle.restart()
        }
    }
    Timer {
        id: settle
        interval: 250
        onTriggered: root.refresh()
    }

    // Signal des réseaux, et nouvelle recherche de temps en temps
    Timer {
        running: root.open && root.page < 2
        interval: 5000
        repeat: true
        property int turn: 0
        onTriggered: {
            turn++
            if (turn % 4 === 0)
                root.scan()
            else
                root.refresh()
        }
    }

    Process {
        id: scanner
        onExited: scanDelay.restart()
    }
    // La recherche continue un instant après la réponse de nmcli
    Timer {
        id: scanDelay
        interval: 2500
        onTriggered: {
            root.scanning = false
            root.refresh()
        }
    }

    Process {
        id: connector
        property string answer: ""
        stdinEnabled: true
        stdout: StdioCollector {
            onStreamFinished: connector.answer = text
        }
        onStarted: {
            if (root.attempt.password !== "")
                write(root.attempt.password + "\n")
            root.attempt.password = ""
        }
        onExited: Qt.callLater(() => root.finish(connector.answer))
    }

    Process {
        id: orders
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/MUSEN\t(ok|error|restored)\t([^]*)/)
                if (root.applying && m && m[1] === "ok")
                    root.config = null
                if (m && m[1] === "restored")
                    root.tell("La connexion a échoué avec ces réglages : les anciens sont remis", true)
                else if (m && m[1] === "error")
                    root.tell(root.explain(m[2].trim(), ""), true)
                else if (root.doneText !== "")
                    root.tell(root.doneText, false)
            }
        }
        onExited: {
            root.applying = false
            root.refresh()
        }
    }

    Process {
        id: settingsReader
        property var target: null
        stdout: StdioCollector {
            onStreamFinished: {
                const values = root.blocks(text)[0]
                if (values)
                    root.config = { uuid: settingsReader.target.uuid, name: settingsReader.target.name, values: values }
                else
                    root.tell("Réglages illisibles pour " + settingsReader.target.name, true)
            }
        }
    }

    Process {
        id: secret
        property string uuid: ""
        stdout: StdioCollector {
            onStreamFinished: {
                const password = text.replace(/\n$/, "")
                if (password === "")
                    root.tell("Mot de passe illisible : droits insuffisants, ou non enregistré", true)
                else
                    root.revealed = { uuid: secret.uuid, text: password }
            }
        }
    }

    Timer {
        id: messageTimer
        interval: 7000
        onTriggered: root.message = ""
    }
}
