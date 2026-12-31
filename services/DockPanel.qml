pragma Singleton
import Quickshell
import QtQuick
import qs.config

// Panneau qui sort du dock, dans l'angle bas gauche : un seul à la fois ("weather", "tailscale", "docker" ou "virt")
Singleton {
    id: root

    property string name: WeatherConfig.openAtStart ? "weather" : ""
    property string output: Quickshell.screens.length > 0 ? Quickshell.screens[0].name : ""   // écran où il sort

    // Un panneau est sorti : un clic ailleurs le ferme, sauf pendant qu'on choisit un fichier
    // dans une autre fenêtre
    readonly property bool dismissable: name !== "" && DockState.shown && !Tailscale.sending && !Docker.picking && !Virt.picking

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
            output = screenName
            name = panel
        }
    }

    // Depuis un raccourci : dock masqué, on le fait revenir avec le panneau
    function toggleFromShortcut(panel) {
        if (!DockState.shown) {
            DockState.shown = true
            if (name === panel)
                return
        }
        toggle(panel, name !== "" ? output : Quickshell.screens[0].name)
    }
}
