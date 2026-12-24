pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Barre affichée ou masquée : hauteur animée du bord haut, même rebond que le dock
// Raccourci : qs ipc call bar toggle | show | hide
Singleton {
    id: root

    property bool shown: true

    // Une recherche (Mod+Space) fait revenir la barre masquée, le temps de la recherche
    readonly property bool open: shown || Launcher.active

    // Hauteur animée (peut dépasser pendant le rebond)
    property real animatedHeight: open ? Theme.topSize : Theme.bottomSize

    // Hauteur visible du bord haut : le cadre, la barre et le dock la suivent
    readonly property real height: Math.max(0, animatedHeight)

    // Espace réservé aux fenêtres : change d'un coup, et seulement avec le raccourci,
    // pour que les fenêtres ne bougent pas pendant une recherche
    readonly property int reserved: shown ? Theme.topSize : Theme.bottomSize

    // 0 = masquée, 1 = affichée (peut dépasser pendant le rebond)
    readonly property real progress: (animatedHeight - Theme.bottomSize) / (Theme.topSize - Theme.bottomSize)

    Behavior on animatedHeight {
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
        target: "bar"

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
