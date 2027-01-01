pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Dock masqué, ou présent contre le bord gauche
// Raccourci : qs ipc call dock toggle | display | hide
Singleton {
    id: root
    property bool shown: false

    IpcHandler {
        target: "dock"

        function toggle(): void {
            root.shown = !root.shown
        }
        function display(): void {
            root.shown = true
        }
        function hide(): void {
            root.shown = false
        }
    }
}
