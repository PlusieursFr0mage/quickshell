pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Ce qui est ouvert par-dessus le bureau, une seule chose à la fois
// Raccourcis : qs ipc call panel toggle ; qs ipc call overview toggle
Singleton {
    id: root

    property string page: ""            // "" | hub | overview
    property string output: ""
    // Modules dépliés autour de l'horloge, et celui qui est choisi
    property var open: ["mixer", "notices", "music", "system"]
    property string chosen: ""

    readonly property string mode: Launcher.active ? "launcher" : DockPanel.name !== "" ? "tool" : page
    readonly property string screenName: Launcher.active ? Launcher.activeOutput : DockPanel.name !== "" ? DockPanel.output : output

    function clear() {
        page = ""
        if (Launcher.active)
            Launcher.deactivate()
        DockPanel.close()
    }
    function toggle(what, screenName) {
        const same = page === what && mode === what
        clear()
        if (same)
            return
        output = screenName || Launcher.defaultOutput()
        chosen = ""
        page = what
    }
    // Déplie, choisit, puis replie un module
    function pick(name) {
        if (open.includes(name) && chosen === name) {
            open = open.filter(n => n !== name)
            chosen = ""
        } else {
            if (!open.includes(name))
                open = open.concat([name])
            chosen = name
        }
    }

    IpcHandler {
        target: "panel"

        function toggle(): void {
            root.toggle("hub", "")
        }
        function hide(): void {
            root.clear()
        }
    }
    IpcHandler {
        target: "overview"

        function toggle(): void {
            root.toggle("overview", "")
        }
    }
}
