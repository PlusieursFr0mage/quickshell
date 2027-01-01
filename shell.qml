import Quickshell
import qs.modules

// Style viseur, d'après NoesiphOS (MIT, © 2026 noesiph). Une série de fenêtres par écran ;
// les avis ne s'affichent que sur le premier
Scope {
    Variants {
        model: Quickshell.screens

        ScreenShell {
            required property var modelData
            screen: modelData
        }
    }
    Toasts {}
}
