pragma Singleton
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Bureaux connus de niri : [{ id, idx, name, output, is_active, is_focused, ... }]
    property var workspaces: []

    // Fenêtres ouvertes, indexées par id : { 12: { id, title, app_id, ... } }
    property var windows: ({})
    property var focusedId: null

    readonly property var focusedWindow:
        focusedId !== null && windows[focusedId] ? windows[focusedId] : null

    // Bureaux d'un écran, dans l'ordre
    function forOutput(name) {
        return workspaces
            .filter(w => w.output === name)
            .sort((a, b) => a.idx - b.idx)
    }

    function focusWorkspace(idx) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(idx)])
    }

    function handle(event) {
        if (event.WorkspacesChanged) {
            workspaces = event.WorkspacesChanged.workspaces
        } else if (event.WorkspaceActivated) {
            const id = event.WorkspaceActivated.id
            const focused = event.WorkspaceActivated.focused
            const target = workspaces.find(w => w.id === id)
            if (!target)
                return

            workspaces = workspaces.map(w => {
                const copy = Object.assign({}, w)
                if (w.output === target.output)
                    copy.is_active = (w.id === id)
                if (focused)
                    copy.is_focused = (w.id === id)
                return copy
            })
        } else if (event.WindowsChanged) {
            const next = {}
            let focus = null
            for (const w of event.WindowsChanged.windows) {
                next[w.id] = w
                if (w.is_focused)
                    focus = w.id
            }
            windows = next
            focusedId = focus
        } else if (event.WindowOpenedOrChanged) {
            const w = event.WindowOpenedOrChanged.window
            const next = Object.assign({}, windows)
            next[w.id] = w
            windows = next
            if (w.is_focused)
                focusedId = w.id
        } else if (event.WindowClosed) {
            const id = event.WindowClosed.id
            const next = Object.assign({}, windows)
            delete next[id]
            windows = next
            if (focusedId === id)
                focusedId = null
        } else if (event.WindowFocusChanged) {
            focusedId = event.WindowFocusChanged.id
        }
    }

    Process {
        running: true
        command: ["niri", "msg", "--json", "event-stream"]

        stdout: SplitParser {
            onRead: data => {
                try {
                    root.handle(JSON.parse(data))
                } catch (e) {
                    console.warn("niri : événement illisible", e)
                }
            }
        }
    }
}
