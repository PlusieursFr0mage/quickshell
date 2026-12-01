import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.config

// Base des widgets de bureau : fenêtre sous les autres, fond verre flouté aux coins arrondis
PanelWindow {
    id: root
    default property alias content: glass.data

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "shellframe-widget"

    BackgroundEffect.blurRegion: Region {
        width: root.width
        height: root.height
        radius: Theme.widgetRadius
    }

    Rectangle {
        id: glass
        anchors.fill: parent
        radius: Theme.widgetRadius
        color: Theme.glassTint
        border.width: 1
        border.color: Theme.glassBorder
    }
}
