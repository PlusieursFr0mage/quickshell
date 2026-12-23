import QtQuick
import qs.components
import qs.config
import qs.services

// Réseau, style Ryoku : « Wi-Fi » ou « LAN » suivi des barres de qualité ; nom et pourcentage au survol
Row {
    id: root
    spacing: 6

    readonly property string label: NetworkState.kind === "wifi"
        ? (hover.hovered ? NetworkState.name + " · " + NetworkState.percent + " %" : "Wi-Fi")
        : NetworkState.kind === "wired" ? "LAN"
        : "Hors ligne"

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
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
