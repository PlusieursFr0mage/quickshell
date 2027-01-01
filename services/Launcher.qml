pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

Singleton {
    id: root

    property bool active: false          // champ de recherche actif (clavier capturé)
    property string activeOutput: ""     // écran sur lequel il est actif
    property string query: ""
    property int selected: 0

    // AppImages trouvées dans Theme.appImageDir
    property var appImages: []
    property var scanBuffer: []

    readonly property string trimmed: query.trim()
    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay)
    // Une AppImage qui a déjà une entrée de menu du même nom n'est pas listée deux fois
    readonly property var images: {
        const known = new Set(apps.map(e => e.name.toLowerCase()))
        return appImages.filter(a => !known.has(a.name.toLowerCase()))
    }
    readonly property int total: apps.length + images.length
    readonly property var matches: search(query)
    readonly property var results: matches.slice(0, Theme.launcherMaxResults)

    // Aucune application trouvée : on propose la recherche web
    readonly property bool webFallback: trimmed !== "" && results.length === 0

    onQueryChanged: selected = 0

    // Écran qui a le focus selon Umbriel ("" si inconnu)
    function currentOutput() {
        const ws = Umbriel.workspaces.find(w => w.is_focused)
        return ws ? (ws.output || "") : ""
    }

    function defaultOutput() {
        const output = currentOutput()
        if (output !== "")
            return output
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : ""
    }

    // Transforme un chemin d'AppImage en entrée comparable à une entrée .desktop
    function makeEntry(path) {
        const file = path.split("/").pop().replace(/\.AppImage$/i, "")
        const name = file
            .replace(/[-_ ](v?\d|aarch64|arm64|x86|amd64|linux).*$/i, "")
            .replace(/[-_]+/g, " ")
            .trim()

        return {
            name: name,
            genericName: "",
            comment: "AppImage",
            keywords: ["appimage"],
            noDisplay: false,
            icon: name.toLowerCase().replace(/ /g, "-"),
            isAppImage: true,
            execute: () => Quickshell.execDetached([
                "sh", "-c", "chmod +x \"$1\" 2>/dev/null; exec \"$1\"", "sh", path
            ])
        }
    }

    function scanAppImages() {
        if (scanner.running)
            return
        scanBuffer = []
        scanner.running = true
    }

    function subsequence(text, q) {
        let i = 0
        for (const c of text) {
            if (c === q[i])
                i++
            if (i === q.length)
                return true
        }
        return false
    }

    function score(entry, q) {
        const name = entry.name.toLowerCase()
        if (name === q)
            return 100
        if (name.startsWith(q))
            return 90
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            return 70
        if (name.includes(q))
            return 60
        const extra = [entry.genericName, entry.comment, String(entry.keywords || "")]
            .join(" ").toLowerCase()
        if (extra.includes(q))
            return 30
        if (subsequence(name, q))
            return 10
        return 0
    }

    function search(text) {
        const q = text.trim().toLowerCase()
        if (q === "")
            return []

        return apps.concat(images)
            .map(e => ({ entry: e, score: score(e, q) }))
            .filter(r => r.score > 0)
            .sort((a, b) => b.score - a.score || a.entry.name.localeCompare(b.entry.name))
            .map(r => r.entry)
    }

    // ── Détails d'une application ──

    // Commande sans les codes %u, %F… ni le dossier du programme
    function commandOf(entry) {
        const parts = Array.from(entry.command || []).filter(p => !/^%[a-zA-Z]$/.test(p))
        if (parts.length === 0)
            return ""
        return [parts[0].split("/").pop()].concat(parts.slice(1)).join(" ")
    }
    function kindOf(entry) {
        if (entry.isAppImage)
            return "APPIMAGE"
        const names = [["Game", "JEU"], ["TerminalEmulator", "TERMINAL"], ["WebBrowser", "WEB"], ["FileManager", "FICHIERS"],
            ["Development", "CODE"], ["Graphics", "IMAGE"], ["AudioVideo", "MÉDIA"], ["Audio", "SON"], ["Video", "VIDÉO"],
            ["Office", "BUREAU"], ["Education", "ÉTUDES"], ["Science", "SCIENCE"], ["Settings", "RÉGLAGES"],
            ["Network", "RÉSEAU"], ["System", "SYSTÈME"], ["Utility", "OUTIL"]]
        const own = Array.from(entry.categories || [])
        const found = names.find(n => own.includes(n[0]))
        return found ? found[1] : ""
    }
    // Nombre de fenêtres ouvertes
    function windowsOf(entry, program) {
        const id = entry && entry.id ? entry.id.toLowerCase() : ""
        const names = [id, id.split(".").pop(), entry && entry.startupClass ? entry.startupClass.toLowerCase() : "", program.toLowerCase()].filter(n => n !== "")
        return Object.values(Umbriel.windows).filter(w => names.includes(w.app_id.toLowerCase())).length
    }

    // Place le clavier dans le champ de recherche du panneau central
    function focusSearch(output) {
        scanAppImages()
        query = ""
        selected = 0
        activeOutput = output && output !== "" ? output : defaultOutput()
        DockPanel.close()
        Hub.page = ""
        active = true
    }

    function deactivate() {
        active = false
        query = ""
    }

    function toggle() {
        if (active)
            deactivate()
        else
            focusSearch("")
    }

    function moveSelection(delta) {
        const n = results.length
        if (n === 0)
            return
        selected = (selected + delta + n) % n
    }

    function launch(entry) {
        // Quickshell coupe mal les commandes à guillemets simples (Tor Browser) :
        // on les confie telles quelles au shell, sans les codes %u, %k…
        const line = entry.execString || ""
        if (line.includes("'"))
            Quickshell.execDetached(["sh", "-c", line.replace(/%[a-zA-Z]/g, "")])
        else
            entry.execute()
        deactivate()
    }

    // Recherche web dans Helium (ou la commande de repli)
    function searchWeb(text) {
        const url = Theme.searchUrl.replace("%s", encodeURIComponent(text))
        const browser = DesktopEntries.heuristicLookup(Theme.searchBrowserId)
        const command = browser && browser.command && browser.command.length > 0
            ? Array.from(browser.command)
            : Array.from(Theme.searchBrowserFallback)
        Quickshell.execDetached(command.concat([url]))
        deactivate()
    }

    // Entrée : lance l'application sélectionnée, sinon cherche sur le web
    function submit() {
        if (results.length > 0)
            launch(results[selected])
        else if (trimmed !== "")
            searchWeb(trimmed)
    }

    // Liste les fichiers .AppImage du dossier (un chemin par ligne)
    Process {
        id: scanner
        running: true
        command: [
            "sh", "-c",
            "find \"$1\" -maxdepth 2 -type f -iname '*.AppImage' 2>/dev/null | sort",
            "sh", Theme.appImageDir
        ]

        stdout: SplitParser {
            onRead: line => root.scanBuffer.push(root.makeEntry(line))
        }

        onExited: {
            root.appImages = root.scanBuffer
            root.scanBuffer = []
        }
    }

    // Commandes : qs ipc call launcher toggle | focus | hide
    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggle()
        }
        function focus(): void {
            root.focusSearch("")
        }
        function hide(): void {
            root.deactivate()
        }
    }
}
