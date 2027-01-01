pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Outil ouvert par-dessus le bureau : un seul à la fois ("weather", "tailscale", "docker", "virt",
// "wallpapers", "themes", "bluetooth", "wifi", "sound" ou "processes")
Singleton {
    id: root

    property string name: WeatherConfig.openAtStart ? "weather" : ""
    property string output: Quickshell.screens.length > 0 ? Quickshell.screens[0].name : ""   // écran où il s'ouvre

    // Un clic ailleurs le ferme, sauf pendant qu'on choisit un fichier dans une autre fenêtre
    readonly property bool dismissable: !Tailscale.sending && !Docker.picking && !Virt.picking

    function close() {
        name = ""
    }
    function isOpen(panel, screenName) {
        return name === panel && output === screenName
    }
    function toggle(panel, screenName) {
        if (isOpen(panel, screenName)) {
            name = ""
        } else {
            Hub.clear()
            output = screenName
            name = panel
        }
    }
    function toggleFromShortcut(panel) {
        toggle(panel, name !== "" ? output : Launcher.defaultOutput())
    }

    // Raccourcis : qs ipc call fonds toggle, et de même themes, bluetooth, wifi, son, processus
    IpcHandler {
        target: "fonds"

        function toggle(): void {
            root.toggleFromShortcut("wallpapers")
        }
    }
    IpcHandler {
        target: "themes"

        function toggle(): void {
            root.toggleFromShortcut("themes")
        }
    }
    IpcHandler {
        target: "bluetooth"

        function toggle(): void {
            root.toggleFromShortcut("bluetooth")
        }
    }
    IpcHandler {
        target: "wifi"

        function toggle(): void {
            root.toggleFromShortcut("wifi")
        }
    }
    IpcHandler {
        target: "son"

        function toggle(): void {
            root.toggleFromShortcut("sound")
        }
    }
    IpcHandler {
        target: "processus"

        function toggle(): void {
            root.toggleFromShortcut("processes")
        }
    }
}
