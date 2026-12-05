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

    readonly property string trimmed: query.trim()
    readonly property var results: search(query)

    // Aucune application trouvée : on propose la recherche web
    readonly property bool webFallback: trimmed !== "" && results.length === 0

    onQueryChanged: selected = 0

    // Écran qui a le focus selon niri ("" si inconnu)
    function currentOutput() {
        const ws = Niri.workspaces.find(w => w.is_focused)
        return ws ? (ws.output || "") : ""
    }

    function defaultOutput() {
        const output = currentOutput()
        if (output !== "")
            return output
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : ""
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
        return DesktopEntries.applications.values
            .filter(e => !e.noDisplay)
            .map(e => ({ entry: e, score: score(e, q) }))
            .filter(r => r.score > 0)
            .sort((a, b) => b.score - a.score || a.entry.name.localeCompare(b.entry.name))
            .slice(0, Theme.launcherMaxResults)
            .map(r => r.entry)
    }

    // Place le clavier dans le champ de recherche de la barre
    function focusSearch(output) {
        query = ""
        selected = 0
        activeOutput = output && output !== "" ? output : defaultOutput()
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
