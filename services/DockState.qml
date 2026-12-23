pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Dock affiché ou masqué : largeur animée du bord gauche, avec rebond
// Raccourci : qs ipc call dock toggle | show | hide
Singleton {
    id: root

    property bool shown: true

    // Largeur animée (peut dépasser pendant le rebond)
    property real animatedWidth: shown ? Theme.leftSize : Theme.rightSize

    // Largeur visible du bord gauche : le cadre et le dock la suivent
    readonly property real width: Math.max(0, animatedWidth)

    // Espace réservé aux fenêtres : change d'un coup, sans animation,
    // pour que le compositeur ne redimensionne pas les fenêtres à chaque image
    readonly property int reserved: shown ? Theme.leftSize : Theme.rightSize

    // 0 = masqué, 1 = affiché (peut dépasser pendant le rebond)
    readonly property real progress: (animatedWidth - Theme.rightSize) / (Theme.leftSize - Theme.rightSize)

    Behavior on animatedWidth {
        NumberAnimation {
            duration: Theme.dockAnimationDuration
            easing.type: Easing.OutBack
            easing.overshoot: Theme.dockBounce
        }
    }

    function toggle() {
        shown = !shown
    }

    IpcHandler {
        target: "dock"

        function toggle(): void {
            root.toggle()
        }
        function show(): void {
            root.shown = true
        }
        function hide(): void {
            root.shown = false
        }
    }
}
