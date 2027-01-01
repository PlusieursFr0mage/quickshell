import Quickshell
import qs.components
import qs.services

// Tout ce qui existe pour un écran : fond, repères et panneaux, disposition, place laissée par les fenêtres
Scope {
    id: root
    required property var screen

    Backdrop {
        screen: root.screen
    }
    ShellWindow {
        screen: root.screen
    }
    LayoutNotice {
        screen: root.screen
    }
    Variants {
        // En haut les bureaux ; à gauche, seulement pour le dock ; ailleurs, rien
        model: DockState.shown ? ["top", "left"] : ["top"]

        ReservedZone {
            required property string modelData
            screen: root.screen
            side: modelData
        }
    }
}
