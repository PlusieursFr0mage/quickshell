pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Repères des bords (bureaux, batterie, musique) affichés ou masqués
// Raccourci : qs ipc call bar toggle | display | hide
Singleton {
    id: root
    property bool shown: true

    IpcHandler {
        target: "bar"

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
