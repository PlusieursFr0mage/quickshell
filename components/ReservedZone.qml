import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Fenêtre invisible qui réserve l'espace d'un bord ("top", "bottom", "left", "right")
PanelWindow {
    id: root
    required property string side

    readonly property bool horizontal: side === "top" || side === "bottom"
    readonly property int size: side === "left" ? DockState.reserved
        : side === "top" ? BarState.reserved
        : Theme.edges[side]

    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "shellframe-zone"

    anchors {
        top: root.side !== "bottom"
        bottom: root.side !== "top"
        left: root.side !== "right"
        right: root.side !== "left"
    }

    implicitWidth: horizontal ? 0 : size
    implicitHeight: horizontal ? size : 0
    exclusiveZone: size
}
