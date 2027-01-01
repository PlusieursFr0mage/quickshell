pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Images du dossier de fonds d'écran, et changement de fond avec awww
Singleton {
    id: root

    readonly property string output: DockPanel.output    // écran où le panneau est affiché
    property bool touched: false         // une tranche a déjà été choisie

    property var all: []                 // [{ path, name }]
    property string folder: ""           // dossier réellement utilisé
    property bool scanned: false

    property string query: ""
    property int selected: 0
    property string transition: WallpaperConfig.transition
    property bool allOutputs: true       // appliquer partout, ou seulement sur l'écran ouvert

    property string errorText: ""
    property string failure: ""
    property var pending: null           // demande reçue pendant qu'awww travaille

    readonly property var results: filter(all, query)
    readonly property var current: results[selected] || null
    readonly property string displayedHere: Look.images[output] || ""

    onQueryChanged: {
        selected = 0
        failure = ""
    }
    onSelectedChanged: failure = ""
    onDisplayedHereChanged: {
        if (!touched && query === "")
            selectDisplayed()
    }

    function filter(list, text) {
        const words = text.toLowerCase().split(/\s+/).filter(w => w !== "")
        return list.filter(w => words.every(word => w.name.toLowerCase().includes(word)))
    }

    function select(index) {
        touched = true
        selected = index
    }

    // Se place sur l'image affichée en ce moment
    function selectDisplayed() {
        const i = results.findIndex(w => w.path === displayedHere)
        selected = Math.max(0, i)
    }

    function move(delta) {
        const n = results.length
        touched = true
        if (n > 0)
            selected = (selected + delta + n) % n
    }

    function pickRandom() {
        const n = results.length
        touched = true
        if (n > 1)
            selected = (selected + 1 + Math.floor(Math.random() * (n - 1))) % n
    }

    function nextTransition() {
        const list = WallpaperConfig.transitions
        transition = list[(list.indexOf(transition) + 1) % list.length]
    }

    function apply(wallpaper) {
        if (!wallpaper)
            return
        const args = ["--resize", WallpaperConfig.resize,
            "--transition-type", transition,
            "--transition-duration", String(WallpaperConfig.transitionDuration),
            "--transition-fps", String(WallpaperConfig.transitionFps)]
        if (!allOutputs && output !== "")
            args.push("--outputs", output)
        pending = args.concat([wallpaper.path])
        runPending()
    }

    function runPending() {
        if (applier.running || pending === null)
            return
        // Démarre awww-daemon s'il ne répond pas encore, puis envoie l'image
        applier.command = ["sh", "-c",
            'if ! awww query >/dev/null 2>&1; then '
            + 'setsid awww-daemon >/dev/null 2>&1 </dev/null & '
            + 'i=0; while [ $i -lt 50 ] && ! awww query >/dev/null 2>&1; do sleep 0.1; i=$((i+1)); done; fi; '
            + 'exec awww img "$@"', "sh"].concat(pending)
        pending = null
        errorText = ""
        applier.running = true
    }

    function readList(text) {
        const lines = text.split("\n").filter(l => l !== "")
        folder = lines.shift() || ""
        all = lines.map(path => ({
            path: path,
            name: path.split("/").pop().replace(/\.[^.]+$/, "").replace(/[-_]+/g, " ")
        }))
        scanned = true
        if (!touched)
            selectDisplayed()
    }

    // Première ligne : le dossier utilisé ; ensuite un chemin par ligne
    Process {
        id: scanner
        command: ["sh", "-c",
            'd=$1; printf "%s\\n" "$d"; '
            + 'find -L "$d" -maxdepth "$2" -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" '
            + '-o -iname "*.webp" -o -iname "*.gif" -o -iname "*.bmp" \\) 2>/dev/null | sort -f',
            "sh", WallpaperConfig.folder, String(WallpaperConfig.depth)]

        stdout: StdioCollector {
            onStreamFinished: root.readList(text)
        }
    }

    Process {
        id: applier

        stderr: StdioCollector {
            onStreamFinished: root.errorText = text.trim()
        }

        onExited: exitCode => {
            root.failure = exitCode === 0 ? ""
                : exitCode === 127 ? "awww est introuvable : vérifie qu’il est installé"
                : "awww a échoué (code " + exitCode + ")"
            if (root.failure === "") {
                Wallpaper.display()
                // Irogami en tire les couleurs, si « Suivre le fond d'écran » est activé
                Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/irogami", "follow", applier.command[applier.command.length - 1]])
            } else {
                // Le panneau s'est refermé en appliquant : il revient pour montrer l'erreur
                DockPanel.name = "wallpapers"
            }
            if (root.pending !== null)
                Qt.callLater(root.runPending)
        }
    }

    // À chaque ouverture : des images ont pu être ajoutées
    function refresh() {
        touched = false
        query = ""
        scanner.running = true
        Wallpaper.refresh()
    }

    Component.onCompleted: refresh()
    Connections {
        target: DockPanel
        function onNameChanged() {
            if (root.failure === "" && (DockPanel.name === "wallpapers" || DockPanel.name === "themes"))
                root.refresh()
        }
    }
}
