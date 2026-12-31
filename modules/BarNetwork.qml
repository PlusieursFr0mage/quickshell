import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Réseau, style Ryoku : « Wi-Fi » ou « LAN » suivi des barres de qualité ;
// un clic ouvre (ou ferme) Musen, le gestionnaire Wi-Fi
Cartouche {
    id: root
    pressable: true

    readonly property string label: NetworkState.kind === "wifi" ? "Wi-Fi"
        : NetworkState.kind === "wired" ? "LAN"
        : "Hors ligne"

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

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
    }

    TapHandler {
        margin: root.padding
        onTapped: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/musen"])
    }
}
