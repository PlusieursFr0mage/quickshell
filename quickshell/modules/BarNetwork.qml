import QtQuick
import qs.components
import qs.config
import qs.services

// Réseau : type (LAN / Wi-Fi), barres de qualité et pourcentage ; nom du réseau au survol
Row {
    id: root
    spacing: 6

    readonly property string label: NetworkState.kind === "wifi" ? "Wi-Fi " + NetworkState.percent + " %"
        : NetworkState.kind === "wired" ? "LAN"
        : "Hors ligne"

    BarText {
        anchors.verticalCenter: parent.verticalCenter
        text: hover.hovered && NetworkState.kind === "wifi" ? NetworkState.name : root.label
    }

    NetworkIcon {
        anchors.verticalCenter: parent.verticalCenter
        kind: NetworkState.kind
        level: NetworkState.quality
        color: NetworkState.accent
    }

    HoverHandler {
        id: hover
    }
}
