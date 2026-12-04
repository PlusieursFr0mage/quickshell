import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components

// Fenêtre plein écran : flou + bordure teintée + barre + dock
PanelWindow {
    id: root
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "shellframe"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    BackgroundEffect.blurRegion: BlurRegion {
        width: root.width
        height: root.height
    }

    mask: RingMask {
        width: root.width
        height: root.height
    }

    FrameRing {
        anchors.fill: parent
    }

    Bar {
	    screenName: root.screen.name
    }

    Dock {}
}
