import Quickshell
import qs.components

// Tout ce qui existe pour un écran : le cadre, l'horloge de bureau et les 4 zones réservées
Scope {
    id: root
    required property var screen

    FrameWindow {
        screen: root.screen
    }

    ClockWidget {
        screen: root.screen
    }

    Variants {
        model: ["top", "bottom", "left", "right"]

        ReservedZone {
            required property string modelData
            screen: root.screen
            side: modelData
        }
    }
}
