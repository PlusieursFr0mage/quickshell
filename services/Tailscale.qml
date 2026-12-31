pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Client Tailscale, par sa commande officielle « tailscale ».
// Raccourcis : qs ipc call tailscale toggle (panneau) | connect (marche / arrêt)
Singleton {
    id: root

    // ── État ──

    property string problem: "loading"      // "" | loading | missing | stopped
    property var status: ({})
    property var prefs: ({})
    property var accounts: []

    readonly property string backend: status.BackendState || ""
    readonly property bool on: backend === "Running"
    readonly property bool needsLogin: backend === "NeedsLogin" || backend === "NoState"
    readonly property bool starting: backend === "Starting"
    readonly property bool usable: problem === "" && !needsLogin
    readonly property var self: status.Self || null
    readonly property string ip: ((self ? self.TailscaleIPs : null) || [])[0] || ""
    readonly property string tailnet: status.CurrentTailnet ? status.CurrentTailnet.Name : ""
    readonly property var health: (status.Health || []).filter(h => !/not (running|connected|in map poll)|stopped|logged out/i.test(h))

    // Sans être « operator », tout changement demande les droits root
    readonly property string user: Quickshell.env("USER") || ""
    readonly property bool allowed: user === "root" || prefs.OperatorUser === user

    onAllowedChanged: {
        if (allowed && failed)
            tell("Ton compte est autorisé", false)
    }

    property string selectedId: ""
    property string message: ""
    property bool failed: false
    readonly property bool working: action.running
    readonly property bool watched: DockPanel.name === "tailscale" && DockState.shown

    // ── Appareils ──

    readonly property var peers: Object.values(status.Peer || {}).map(p => ({
        key: p.ID,
        name: shortName(p),
        fullName: (p.DNSName || "").replace(/\.$/, ""),
        ip: (p.TailscaleIPs || [])[0] || "",
        os: p.OS || "",
        online: p.Online === true,
        active: p.Active === true,
        address: p.CurAddr || "",
        relay: p.Relay || "",
        rx: p.RxBytes || 0,
        tx: p.TxBytes || 0,
        lastSeen: p.LastSeen || "",
        owner: status.User && status.User[p.UserID] ? status.User[p.UserID].DisplayName : "",
        mine: self !== null && p.UserID === self.UserID,
        expired: p.Expired === true,
        exit: p.ExitNode === true,
        exitOption: p.ExitNodeOption === true,
        location: p.Location || null,
        routes: (p.PrimaryRoutes || []).join(", ")
    }))
    // Les serveurs Mullvad ont une position : ils vont dans « Sortie », pas avec tes appareils
    readonly property var devices: peers.filter(p => !(p.location && p.exitOption))
        .sort((a, b) => (b.online - a.online) || a.name.localeCompare(b.name))
    readonly property int onlineCount: devices.filter(d => d.online).length

    // Sorties : tes appareils, puis un serveur Mullvad par pays (le mieux classé)
    readonly property var exits: {
        const own = peers.filter(p => p.exitOption && !p.location)
        const best = {}
        for (const p of peers.filter(p => p.exitOption && p.location)) {
            const old = best[p.location.Country]
            if (!old || p.exit || (!old.exit && (p.location.Priority || 0) > (old.location.Priority || 0)))
                best[p.location.Country] = p
        }
        return own.sort((a, b) => (b.online - a.online) || a.name.localeCompare(b.name))
            .concat(Object.values(best).sort((a, b) => a.location.Country.localeCompare(b.location.Country)))
    }
    readonly property var exit: peers.find(p => p.exit) || null
    readonly property bool exitAuto: (prefs.AutoExitNode || "") !== ""

    // ── Réglages lus dans les préférences ──

    readonly property var routes: prefs.AdvertiseRoutes || []
    readonly property bool servesExit: routes.includes("0.0.0.0/0")
    readonly property string sharedRoutes: routes.filter(r => r !== "0.0.0.0/0" && r !== "::/0").join(", ")
    readonly property bool autoUpdate: prefs.AutoUpdate !== undefined && prefs.AutoUpdate !== null && prefs.AutoUpdate.Apply === true

    function shortName(p) {
        return (p.DNSName || "").split(".")[0] || p.HostName || "?"
    }
    function kanjiOf(device) {
        const os = device.os.toLowerCase()
        return /android|ios|iphone/.test(os) ? "電" : /tvos/.test(os) ? "映" : /linux|windows|macos|bsd/.test(os) ? "机" : "器"
    }
    function exitName(p) {
        return p.location ? p.location.Country + (p.location.City ? " · " + p.location.City : "") : p.name
    }
    function size(bytes) {
        const units = ["o", "Ko", "Mo", "Go", "To"]
        let i = 0
        while (bytes >= 1000 && i < units.length - 1) {
            bytes /= 1000
            i++
        }
        return (i > 0 && bytes < 10 ? bytes.toFixed(1).replace(".", ",") : Math.round(bytes)) + " " + units[i]
    }
    function ago(date) {
        const t = new Date(date).getTime()
        if (!(t > 0))
            return ""
        const min = Math.max(1, Math.round((Date.now() - t) / 60000))
        return min < 60 ? "il y a " + min + " min" : min < 1440 ? "il y a " + Math.round(min / 60) + " h" : "il y a " + Math.round(min / 1440) + " j"
    }
    // Chemin : direct, par un relais, ou encore inconnu
    function pathOf(d) {
        return !d.online ? (ago(d.lastSeen) || "Hors ligne") : d.address !== "" ? "Direct" : d.active && d.relay !== "" ? "Relais " + d.relay.toUpperCase() : "En ligne"
    }

    function tell(text, isError) {
        message = text
        failed = isError === true
        if (text !== "")
            messageTimer.restart()
    }
    Timer {
        id: messageTimer
        interval: 6000
        onTriggered: root.message = ""
    }

    // ── Lecture ──

    function refresh() {
        if (!reader.running)
            reader.running = true
        else
            reader.again = true
    }

    Process {
        id: reader
        property bool again: false
        command: ["sh", "-c", `command -v tailscale >/dev/null || { printf missing; exit; }
            tailscale status --json 2>/dev/null || { printf stopped; exit; }
            printf '\\036'; tailscale debug prefs 2>/dev/null
            printf '\\036'; tailscale switch --list --json 2>/dev/null || tailscale switch --list 2>/dev/null`]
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

    function parse(text) {
        if (text === "missing" || text.endsWith("stopped") && !text.includes("\x1e")) {
            problem = text === "missing" ? "missing" : "stopped"
            status = {}
            return
        }
        const part = text.split("\x1e")
        try {
            status = JSON.parse(part[0])
            prefs = JSON.parse(part[1] || "{}")
        } catch (e) {
            console.warn("tailscale : réponse illisible", e)
            return
        }
        accounts = parseAccounts(part[2] || "")
        problem = ""
    }
    function parseAccounts(text) {
        try {
            return JSON.parse(text).map(a => ({ key: a.id, name: a.account || a.nickname, tailnet: a.tailnet, current: a.selected }))
        } catch (e) {
            // Versions plus anciennes : un tableau « ID  Tailnet  Account* »
            return text.split("\n").slice(1).map(l => l.trim().split(/\s{2,}/)).filter(c => c.length >= 3)
                .map(c => ({ key: c[0], tailnet: c[1], name: c[2].replace(/\*$/, ""), current: c[2].endsWith("*") }))
        }
    }

    Timer {
        interval: root.watched ? 4000 : 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    onWatchedChanged: {
        if (watched)
            refresh()
        else
            pings = {}
    }

    // ── Actions ──

    // Une commande à la fois ; « done » s'affiche quand elle a réussi
    function run(args, done) {
        if (action.running)
            return
        action.done = done || ""
        action.command = ["tailscale"].concat(args)
        action.running = true
    }

    Process {
        id: action
        property string done: ""
        property string errors: ""
        stderr: StdioCollector {
            onStreamFinished: action.errors = text
        }
        onExited: code => Qt.callLater(() => {
            root.refresh()
            if (code !== 0)
                root.tell(root.explain(errors), true)
            else if (/forwarding is disabled/.test(errors))
                root.tell("Actif, mais Linux doit autoriser le transfert IP (voir la doc)", true)
            else
                root.tell(done, false)
        })
    }

    function explain(text) {
        if (/[Aa]ccess denied|permission denied|must be root|operator/.test(text))
            return "Refusé : clique sur « Autoriser »"
        const line = text.split("\n").map(l => l.trim()).filter(l => l !== "" && !l.startsWith("Warning: client version")).pop() || "Échec de la commande"
        return line.replace(/^error:\s*/i, "")
    }

    function set(flag, value, done) {
        run(["set", "--" + flag + "=" + value], done)
    }
    function setPower(value) {
        if (value)
            run(["up"], "Connecté")
        else
            run(["down"], "Déconnecté")
    }
    function useExit(value) {
        set("exit-node", value, value === "" ? "Sortie directe" : "Internet passe par ce nœud")
    }
    function setHostname(name) {
        set("hostname", name.trim(), "Nom changé")
    }
    function setRoutes(text) {
        set("advertise-routes", text.split(/[\s,;]+/).filter(t => t !== "").join(","), "Réseaux partagés mis à jour")
    }
    function switchTo(account) {
        run(["switch", account], "Compte changé")
    }
    function logout() {
        run(["logout"], "Déconnecté de Tailscale")
    }

    // Première connexion, ou compte en plus : ouvre la page que donne Tailscale
    function login() {
        if (loginProcess.running)
            return
        loginProcess.opened = false
        loginProcess.errors = ""
        loginProcess.command = accounts.length > 0 && !needsLogin ? ["tailscale", "login", "--operator=" + user] : ["tailscale", "up"]
        loginProcess.running = true
        tell("Ouverture de la page de connexion…", false)
    }
    readonly property bool loggingIn: loginProcess.running
    function cancelLogin() {
        loginProcess.signal(15)
    }
    Process {
        id: loginProcess
        property bool opened: false
        property string errors: ""
        stderr: SplitParser {
            onRead: line => {
                const url = line.match(/https?:\/\/\S+/)
                if (url && !loginProcess.opened) {
                    loginProcess.opened = true
                    root.openUrl(url[0])
                    root.tell("Termine la connexion dans ton navigateur", false)
                } else if (line.trim() !== "") {
                    loginProcess.errors += line + "\n"
                }
            }
        }
        onExited: code => {
            root.refresh()
            if (code === 0)
                root.tell("Connecté", false)
            else if (code !== 15)
                root.tell(root.explain(errors), true)
        }
    }

    // ── Ping ──

    property var pings: ({})        // { appareil: texte }
    function ping(device) {
        if (pinger.running)
            return
        note(device.key, "Ping…")
        pinger.key = device.key
        pinger.command = ["tailscale", "ping", "--c", "4", "--timeout", "3s", device.ip]
        pinger.running = true
    }
    function note(key, text) {
        const next = Object.assign({}, pings)
        next[key] = text
        pings = next
    }
    Process {
        id: pinger
        property string key: ""
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.trim().split("\n").reverse().map(l => l.match(/ via (\S+) in ([\d.]+)(µs|ms|s)/)).find(x => x)
                if (!m) {
                    root.note(pinger.key, "Pas de réponse")
                    return
                }
                const time = m[2].replace(".", ",") + " " + m[3]
                const relay = m[1].match(/^(DERP|peer-relay)\((.*)\)/)
                root.note(pinger.key, time + (relay ? " par relais" + (relay[1] === "DERP" ? " " + relay[2].toUpperCase() : "") : " en direct"))
            }
        }
    }

    // ── Fichiers ──

    readonly property bool sending: sender.running
    // files vide : ouvre un sélecteur (zenity ou kdialog)
    function send(device, files) {
        if (sender.running)
            return
        sender.command = ["sh", "-c", `target=$1; shift
            if [ $# -eq 0 ]; then
                if command -v zenity >/dev/null; then chosen=$(zenity --file-selection --multiple --separator='
') || exit 4
                elif command -v kdialog >/dev/null; then chosen=$(kdialog --getopenfilename --multiple --separate-output "$HOME") || exit 4
                else exit 3; fi
                set -f; IFS='
'; set -- $chosen
            fi
            echo start; exec tailscale file cp --update-interval 0 "$@" "$target:"`, "sh", device.ip].concat(files || [])
        sender.name = device.name
        sender.running = true
    }
    Process {
        id: sender
        property string name: ""
        property string errors: ""
        stdout: SplitParser {
            onRead: root.tell("Envoi à " + sender.name + "…", false)
        }
        stderr: StdioCollector {
            onStreamFinished: sender.errors = text
        }
        onExited: code => Qt.callLater(() => {
            if (code === 0)
                root.tell("Envoyé à " + name, false)
            else if (code === 3)
                root.tell("Installe « zenity », ou glisse un fichier sur l’appareil", true)
            else if (code !== 4)
                root.tell(root.explain(errors), true)
        })
    }

    // Déplace les fichiers reçus dans les téléchargements
    function receive() {
        if (receiver.running)
            return
        receiver.command = ["sh", "-c", `dir=$1; [ -n "$dir" ] || dir=$(xdg-user-dir DOWNLOAD 2>/dev/null); [ -d "$dir" ] || dir=$HOME
            tailscale file get --verbose --conflict=rename "$dir" && printf '\n%s' "$dir"`, "sh", TailscaleConfig.downloads]
        receiver.running = true
    }
    Process {
        id: receiver
        property string output: ""
        property string errors: ""
        stdout: StdioCollector {
            onStreamFinished: receiver.output = text
        }
        stderr: StdioCollector {
            onStreamFinished: receiver.errors = text
        }
        onExited: code => Qt.callLater(() => {
            // Une ligne « wrote … » par fichier, puis le dossier
            const count = (output + errors).split("\n").filter(l => l.startsWith("wrote ")).length
            const folder = output.split("\n").pop().split("/").pop()
            if (code !== 0)
                root.tell(root.explain(errors), true)
            else if (count === 0)
                root.tell("Aucun fichier reçu", false)
            else
                root.tell(count + (count === 1 ? " fichier reçu dans " : " fichiers reçus dans ") + folder, false)
        })
    }

    // ── Diagnostic ──

    property var network: null      // résultat de « tailscale netcheck »
    readonly property bool checking: checker.running
    function check() {
        network = null
        checker.running = true
    }
    Process {
        id: checker
        command: ["tailscale", "netcheck", "--format=json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.network = JSON.parse(text.slice(text.indexOf("{")))
                } catch (e) {
                    root.tell("Diagnostic impossible", true)
                }
            }
        }
    }

    // ── Divers ──

    function openUrl(url) {
        Quickshell.execDetached(["xdg-open", url])
    }
    function copy(text) {
        copier.text = text
        copier.command = ["sh", "-c", 'command -v wl-copy >/dev/null && printf %s "$1" | wl-copy', "sh", text]
        copier.running = true
        tell("Copié : " + text, false)
    }
    // Sans wl-clipboard, Quickshell copie lui-même
    Process {
        id: copier
        property string text: ""
        onExited: code => {
            if (code !== 0)
                Quickshell.clipboardText = text
        }
    }
    function ssh(device) {
        Quickshell.execDetached(TailscaleConfig.terminal.concat(["ssh",
            (TailscaleConfig.sshUser !== "" ? TailscaleConfig.sshUser + "@" : "") + (device.fullName || device.ip)]))
    }
    // Commande root dans un terminal, où taper son mot de passe
    function asRoot(command) {
        Quickshell.execDetached(TailscaleConfig.terminal.concat(["sh", "-c", 'echo "$1"; sh -c "$1" || { echo; echo "Entrée pour fermer"; read -r _; }', "sh", command]))
        followUp.restart()
    }
    function authorize() {
        asRoot("sudo tailscale set --operator=" + user)
    }
    function startService() {
        asRoot("sudo systemctl enable --now tailscaled")
    }
    // Relit souvent pendant qu'on tape son mot de passe
    Timer {
        id: followUp
        interval: 2000
        repeat: true
        property int left: 0
        onRunningChanged: if (running) left = 20
        onTriggered: {
            root.refresh()
            if (--left <= 0)
                stop()
        }
    }

    IpcHandler {
        target: "tailscale"

        function toggle(): void {
            DockPanel.toggleFromShortcut("tailscale")
        }
        function connect(): void {
            root.setPower(!root.on)
        }
    }
}
