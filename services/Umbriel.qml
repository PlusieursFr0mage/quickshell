pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Pont vers le compositeur Umbriel (remplace Niri.qml).
// Écoute « umbriel subscribe workspaces,windows » : chaque événement est un instantané complet.
// Expose les mêmes données qu'avant, normalisées :
//   workspaces : [{ id, idx (1, 2, 3…), index (valeur d'Umbriel), name, output, layout, is_active, is_focused }]
//   windows    : { id: { id, app_id, title, workspace } }
//   focusedWindow : la fenêtre au premier plan, ou null
Singleton {
    id: root

    property var workspaces: []
    property var windows: ({})
    property var focusedWindow: null

    // La disposition d'un espace affiché vient de changer, par un raccourci ou autrement
    signal layoutChanged(var workspace)

    // Espaces d'un écran, dans l'ordre
    function forOutput(name) {
        return workspaces
            .filter(w => w.output === name)
            .sort((a, b) => a.idx - b.idx)
    }

    // Fenêtres d'un espace (null : aucune)
    function windowsOf(ws) {
        return ws ? Object.values(windows).filter(w => w.workspace === ws.id) : []
    }

    // Change d'espace par sa position sur un écran (syntaxe d'Umbriel 1.0 : --index)
    function focusWorkspace(output, idx) {
        const ws = workspaces.find(w => w.output === output && w.idx === idx)
        if (!ws)
            return
        const args = ["umbriel", "msg", "workspace-switch", "--index", String(ws.index)]
        if (ws.output !== "")
            args.push("--output", ws.output)
        Quickshell.execDetached(args)
    }

    // Mode de disposition suivant : scrolling, dwindle, master, stacking.
    // Umbriel n'agit que sur l'espace actif : si le focus est sur un autre écran, on l'amène d'abord ici
    function nextLayout(ws) {
        if (!ws)
            return
        const elsewhere = !ws.is_focused && workspaces.some(w => w.is_focused)
        if (elsewhere && ws.output !== "")
            Quickshell.execDetached(["sh", "-c",
                'umbriel msg workspace-switch --index "$1" --output "$2" && umbriel msg workspace-set-layout toggle',
                "sh", String(ws.index), ws.output])
        else
            Quickshell.execDetached(["umbriel", "msg", "workspace-set-layout", "toggle"])
    }

    // ── Normalisation : accepte les variantes de noms de champs ──

    function pick(obj, keys, fallback) {
        for (const k of keys) {
            if (obj[k] !== undefined && obj[k] !== null)
                return obj[k]
        }
        return fallback
    }

    function listOf(data, key) {
        if (Array.isArray(data))
            return data
        if (data && Array.isArray(data[key]))
            return data[key]
        if (data && data.ok !== undefined)
            return listOf(data.ok, key)
        return []
    }

    function normalizeWindow(w) {
        return {
            id: pick(w, ["id", "window_id"], ""),
            app_id: String(pick(w, ["app_id", "appId", "app", "class", "wm_class"], "")),
            title: String(pick(w, ["title", "name"], "")),
            workspace: pick(w, ["workspace", "workspace_id"], null)
        }
    }

    function setWorkspaces(data) {
        const raw = listOf(data, "workspaces")
        // Umbriel peut numéroter à partir de 0 : on affiche toujours à partir de 1
        const base = raw.some(w => pick(w, ["index", "idx"], 1) === 0) ? 1 : 0
        const before = workspaces
        workspaces = raw.map(w => {
            const index = Number(pick(w, ["index", "idx"], 0))
            return {
                id: pick(w, ["id"], ""),
                idx: index + base,
                index: index,
                name: String(pick(w, ["name", "display_name"], "")),
                output: String(pick(w, ["output", "output_name", "monitor"], "")),
                layout: String(pick(w, ["layout"], "")).toLowerCase(),
                is_active: Boolean(pick(w, ["active", "is_active", "visible"], false)),
                is_focused: Boolean(pick(w, ["focused", "is_focused"], false))
            }
        })
        for (const w of workspaces) {
            const old = before.find(b => b.id === w.id)
            if (w.is_active && old && old.layout !== "" && w.layout !== "" && old.layout !== w.layout)
                layoutChanged(w)
        }
    }

    function setWindows(data) {
        const next = {}
        for (const w of listOf(data, "windows")) {
            const win = normalizeWindow(w)
            next[win.id] = win
        }
        windows = next
    }

    function handle(event) {
        if (event.event === "workspaces")
            setWorkspaces(event.data)
        else if (event.event === "windows")
            setWindows(event.data)
        else
            return
        focusRefresh.restart()
    }

    // ── Flux d'événements ──

    Process {
        id: stream
        running: true
        command: ["umbriel", "subscribe", "workspaces,windows"]

        stdout: SplitParser {
            onRead: line => {
                try {
                    root.handle(JSON.parse(line))
                } catch (e) {
                    console.warn("umbriel : événement illisible", e)
                }
            }
        }

        // Relance si Umbriel redémarre ou si la connexion se coupe
        onExited: restart.start()
    }

    Timer {
        id: restart
        interval: 2000
        onTriggered: stream.running = true
    }

    // ── Fenêtre au premier plan : demandée à Umbriel après chaque changement ──

    Timer {
        id: focusRefresh
        interval: 30
        onTriggered: {
            if (!focusQuery.running)
                focusQuery.running = true
        }
    }

    Process {
        id: focusQuery
        command: ["umbriel", "focused-window", "--json"]
        property string buffer: ""

        stdout: SplitParser {
            onRead: line => focusQuery.buffer += line
        }

        onExited: {
            let win = null
            try {
                const obj = JSON.parse(buffer)
                const entry = obj && obj.ok !== undefined ? obj.ok : obj
                if (entry && !entry.err)
                    win = root.normalizeWindow(Array.isArray(entry) ? entry[0] : entry)
            } catch (e) {
                win = null   // « no focused window » ou réponse vide
            }
            root.focusedWindow = win
            buffer = ""
        }
    }
}
