import QtQuick
import qs.components
import qs.config
import qs.services

// Réseau actuel : icône, nom, type (LAN / Wi-Fi) et qualité
Item {
    id: root

    readonly property string detail: [
        NetworkState.typeLabel,
        NetworkState.qualityLabel,
        NetworkState.kind === "wifi" ? NetworkState.percent + " %" : ""
    ].filter(s => s !== "").join(" · ")

    readonly property real textWidth: Math.min(
        Math.max(nameText.implicitWidth, detailText.implicitWidth),
        Theme.barNetworkMaxWidth
    )

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: 8

        NetworkIcon {
            anchors.verticalCenter: parent.verticalCenter
            kind: NetworkState.kind
            level: NetworkState.quality
            color: NetworkState.accent
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: nameText
                width: root.textWidth
                elide: Text.ElideRight
                text: NetworkState.name
                color: Theme.textColor
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
            }
            Text {
                id: detailText
                width: root.textWidth
                elide: Text.ElideRight
                visible: root.detail !== ""
                text: root.detail
                color: Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: 10
            }
        }
    }
}
