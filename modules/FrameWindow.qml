import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.config
import qs.services

// Fenêtre plein écran : flou + bordure teintée + barre + dock + résultats de recherche
PanelWindow {
    id: root

    // Le champ de recherche de la barre est actif sur cet écran
    readonly property bool searchActive: Launcher.active && Launcher.activeOutput === screen.name
    readonly property bool showResults: searchActive && Launcher.webFallback

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "shellframe"

    // Le clavier n'est capturé que pendant la recherche ; le panneau Tailscale le reçoit si on clique dedans
    WlrLayershell.keyboardFocus: searchActive
        ? WlrKeyboardFocus.Exclusive
        : bay.wantsKeyboard ? WlrKeyboardFocus.OnDemand
        : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    BackgroundEffect.blurRegion: BlurRegion {
        width: root.width
        height: root.height
        dropdown: Qt.rect(
            results.x,
            results.y,
            root.showResults ? results.width : 0,
            root.showResults ? results.height : 0
        )
    }

    // Pendant la recherche ou avec un panneau du dock, tout l'écran capte la souris :
    // un clic en dehors les ferme
    mask: searchActive || DockPanel.dismissable ? fullMask : ringMask

    Region {
        id: fullMask
        x: 0
        y: 0
        width: root.width
        height: root.height
    }

    RingMask {
        id: ringMask
        width: root.width
        height: root.height
        // Taille finale d'emblée : inutile de la recalculer à chaque image
        bayWidth: bay.open ? bay.targetWidth : 0
        bayHeight: bay.targetHeight
    }

    FrameRing {
        id: ring
        anchors.fill: parent
        bayWidth: bay.width
        bayHeight: bay.height
    }

    FrameRules {
        anchors.fill: parent
    }

    // Un signal parcourt le contour quand un panneau sort, ou change
    FramePulse {
        id: pulse
        anchors.fill: parent
        outline: visible ? ring.contour(1, false) : ""
    }
    Connections {
        target: bay
        function onSceneChanged() {
            if (bay.scene !== "") {
                pulse.play()
                bay.sweep()
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.searchActive
        onClicked: Launcher.deactivate()
    }

    Bar {
        id: bar
        screenName: root.screen.name
        searchActive: root.searchActive
    }

    Dock {
        id: dock
        screenName: root.screen.name
    }

    // Sort du dock, dans l'angle bas gauche
    DockBay {
        id: bay
        screenName: root.screen.name
    }

    SearchResults {
        id: results
        visible: root.showResults
        // Juste sous le champ de recherche de la barre
        x: Math.min(bar.searchX, root.width - width - 12)
        y: bar.searchBottom + 6
        z: 10
    }

    // Clic hors du panneau du dock : le ferme, puis continue sa route (barre, dock…).
    // Les boutons des panneaux s'en chargent eux-mêmes
    MouseArea {
        anchors.fill: parent
        z: 20
        enabled: DockPanel.dismissable
        acceptedButtons: Qt.AllButtons
        onPressed: event => {
            event.accepted = false
            const inside = item => item.visible && item.contains(mapToItem(item, event.x, event.y))
            if (!inside(bay) && !inside(dock.panelButtons))
                DockPanel.close()
        }
    }
}
