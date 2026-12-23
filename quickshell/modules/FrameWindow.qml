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
    readonly property bool showResults: searchActive && Launcher.trimmed !== ""

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "shellframe"

    // Le clavier n'est capturé que pendant la recherche
    WlrLayershell.keyboardFocus: searchActive
        ? WlrKeyboardFocus.Exclusive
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

    // Pendant la recherche, tout l'écran capte la souris : un clic en dehors la ferme
    mask: searchActive ? fullMask : ringMask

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
    }

    FrameRing {
        anchors.fill: parent
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.searchActive
        onClicked: Launcher.deactivate()
    }

    Bar {
        screenName: root.screen.name
        searchActive: root.searchActive
    }

    Dock {}

    // Sous le champ de recherche, centré comme lui
    SearchResults {
        id: results
        visible: root.showResults
        x: Math.round((root.width - width) / 2)
        y: Theme.topSize - (Theme.topSize - Theme.barSearchHeight) / 2 + 6
        z: 10
    }
}
