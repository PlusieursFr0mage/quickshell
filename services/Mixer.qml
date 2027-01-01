pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

// État du son lu dans PipeWire, et actions sur les applications, sorties et entrées
Singleton {
    id: root

    readonly property bool open: DockPanel.name === "sound"
    property int page: 0                    // 0 applications, 1 sorties, 2 entrées
    property PwNode selected: null
    // Plus de 100 % : demandé avec le bouton, ou déjà en cours à l'ouverture
    property bool boostAsked: false
    readonly property var louder: sinks.concat(sources, players, recorders).filter(n => n.ready && n.audio.volume > 1.005)
    readonly property bool boost: boostAsked || louder.length > 0
    property string message: ""
    property bool failed: false

    readonly property bool ready: Pipewire.ready
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    // ── Listes ──

    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio !== null)
    readonly property var sinks: devices(PwNodeType.AudioSink)
    readonly property var sources: devices(PwNodeType.AudioSource)
    readonly property var players: streams(PwNodeType.AudioOutStream)
    readonly property var recorders: streams(PwNodeType.AudioInStream)
    readonly property var list: page === 0 ? players.concat(recorders) : page === 1 ? sinks : sources

    function devices(type) {
        // Asahi déclare aussi ses micros bruts, marqués « do not use »
        return nodes.filter(n => n.type === type && !/do not use/i.test(n.description)).sort((a, b) => nameOf(a).localeCompare(nameOf(b)))
    }
    // Sans les vumètres, ni les maillons internes des filtres (enceintes du MacBook, par exemple)
    function streams(type) {
        return nodes.filter(n => n.type === type && n.properties["stream.monitor"] !== "true"
            && n.properties["application.name"] !== "Quickshell Peak Detect"
            && !n.properties["node.link-group"])
            .sort((a, b) => nameOf(a).localeCompare(nameOf(b)) || a.id - b.id)
    }

    // PipeWire ne donne le volume que des éléments suivis
    PwObjectTracker {
        objects: root.nodes
    }

    // ── Textes ──

    function nameOf(n) {
        if (!n)
            return ""
        return n.isStream ? n.properties["application.name"] || n.description || n.name
            : n.description || n.nickname || n.name
    }
    // Ce que joue l'application
    function mediaOf(n) {
        const media = n ? n.properties["media.name"] || "" : ""
        return media === nameOf(n) ? "" : media
    }
    function detailOf(n) {
        if (!n)
            return ""
        if (n.isStream)
            return mediaOf(n) || (n.isSink ? "Lecture" : "Enregistrement")
        return isMain(n) ? "Par défaut" : busOf(n)
    }
    // Sans micro, PipeWire peut prendre l'écoute d'une sortie comme entrée par défaut
    function isMain(n) {
        return n !== null && n !== undefined && !n.isStream && n === (n.isSink ? sink : source)
    }
    function busOf(n) {
        const p = n.properties
        if (p["device.api"] === "bluez5")
            return "Bluetooth"
        if (p["device.bus"] === "usb")
            return "USB"
        if (/hdmi|displayport/i.test(n.name + " " + n.description))
            return "HDMI"
        return n.isSink ? "Sortie" : "Entrée"
    }
    function signOf(n) {
        if (!n)
            return "note"
        if (n.isStream)
            return n.isSink ? "note" : "record"
        const text = [n.properties["device.form-factor"], n.properties["device.icon-name"], n.name, n.description].join(" ").toLowerCase()
        if (!n.isSink)
            return /webcam|camera/.test(text) ? "screen" : "mic"
        return /head(set|phone)|casque|écouteur|airpods/.test(text) || busOf(n) === "Bluetooth" ? "phones"
            : busOf(n) === "HDMI" || /\btv\b/.test(text) ? "screen" : "speaker"
    }
    // Icône de l'application, vide si elle est inconnue
    function iconOf(n) {
        if (!n || !n.isStream)
            return ""
        const p = n.properties
        for (const name of [p["application.icon-name"], p["application.id"], p["application.process.binary"], p["application.name"]]) {
            if (!name)
                continue
            const entry = DesktopEntries.heuristicLookup(name)
            const icon = entry && entry.icon ? entry.icon : name.toLowerCase()
            const path = icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true)
            if (path !== "")
                return path
        }
        return ""
    }

    function tell(text, isError) {
        message = text
        failed = isError === true
        if (text !== "")
            messageTimer.restart()
    }

    // ── Volume ──

    function limitOf(n) {
        return boost ? 1.5 : 1
    }
    // En le désactivant, tout ce qui dépasse revient à 100 %
    function toggleBoost() {
        if (!boost) {
            boostAsked = true
            return
        }
        const over = louder
        boostAsked = false
        for (const n of over)
            n.audio.volume = 1
        if (over.length > 0)
            tell(over.map(n => nameOf(n)).join(", ") + (over.length > 1 ? " ramenés à 100 %" : " ramené à 100 %"), false)
    }
    function setVolume(n, value) {
        if (!n || !n.ready || !n.audio)
            return
        n.audio.volume = Math.max(0, Math.min(limitOf(n), value))
        if (n.audio.muted && value > 0)
            n.audio.muted = false
    }
    function step(n, delta) {
        if (n && n.audio)
            setVolume(n, n.audio.volume + delta)
    }
    function toggleMute(n) {
        if (n && n.ready && n.audio)
            n.audio.muted = !n.audio.muted
    }

    // Équilibre gauche / droite, de -1 à 1 (stéréo seulement)
    function isStereo(n) {
        return n !== null && n.audio !== null && n.audio.volumes.length === 2
    }
    function balanceOf(n) {
        if (!isStereo(n))
            return 0
        const [l, r] = n.audio.volumes
        const top = Math.max(l, r)
        return top === 0 ? 0 : (r - l) / top
    }
    function setBalance(n, value) {
        if (!isStereo(n))
            return
        const top = Math.max(n.audio.volumes[0], n.audio.volumes[1])
        n.audio.volumes = [top * Math.min(1, 1 - value), top * Math.min(1, 1 + value)]
    }

    // ── Sorties et entrées ──

    function useDefault(n) {
        if (!n || n.isStream)
            return
        if (n.isSink)
            Pipewire.preferredDefaultAudioSink = n
        else
            Pipewire.preferredDefaultAudioSource = n
        tell(nameOf(n) + (n.isSink ? " est la sortie par défaut" : " est l’entrée par défaut"), false)
    }

    // Applications reliées à une sortie ou une entrée
    function usersOf(n) {
        return players.concat(recorders).filter(s => peerOf(s) === n)
    }
    // Sortie (ou entrée) réellement utilisée par une application
    function peerOf(stream) {
        if (!stream)
            return null
        for (const g of Pipewire.linkGroups.values) {
            if (stream.isSink && g.source === stream && g.target && !g.target.isStream)
                return g.target
            if (!stream.isSink && g.target === stream && g.source && !g.source.isStream)
                return g.source
        }
        return null
    }

    // Choix imposés à une application : { id de l'application: numéro de la sortie }
    property var targets: ({})

    function targetOf(stream) {
        const serial = stream ? targets[stream.id] : undefined
        if (serial === undefined)
            return null
        return sinks.concat(sources).find(n => n.properties["object.serial"] === serial) || null
    }
    // device null : l'application suit la sortie par défaut
    function route(stream, device) {
        if (!stream || mover.running)
            return
        mover.what = nameOf(stream) + (device ? " → " + nameOf(device) : " suit le réglage par défaut")
        mover.command = ["pw-metadata", "--", String(stream.id), "target.object",
            device ? device.properties["object.serial"] : "-1", "Spa:Id"]
        mover.running = true
    }

    Process {
        id: mover
        property string what: ""
        onExited: code => root.tell(code === 0 ? mover.what : "Déplacement impossible : « pw-metadata » a échoué", code !== 0)
    }

    // Suit les choix, y compris ceux faits ailleurs
    Process {
        running: root.open
        command: ["pw-metadata", "-m"]
        stdout: SplitParser {
            onRead: line => {
                const m = line.match(/^(update|remove): id:(\d+)(?: key:'target\.object'(?: value:'([^']*)')?)?/)
                if (!m || (m[1] === "update" && m[3] === undefined))
                    return
                if (m[1] === "remove" && !line.includes("target.object") && line.includes("key:"))
                    return
                const next = Object.assign({}, root.targets)
                if (m[1] === "remove" || m[3] === "-1" || m[3] === "")
                    delete next[m[2]]
                else
                    next[m[2]] = m[3]
                root.targets = next
            }
        }
    }

    // ── Navigation ──

    function select(step) {
        const i = list.indexOf(selected)
        const next = list[Math.max(0, Math.min(list.length - 1, i + step))]
        if (next)
            selected = next
    }

    // Panneau ouvert, « pw-metadata » redonne tous les choix en cours
    onOpenChanged: {
        if (open) {
            targets = ({})
            message = ""
        }
    }

    onPageChanged: selected = null

    Timer {
        id: messageTimer
        interval: 5000
        onTriggered: root.message = ""
    }
}
