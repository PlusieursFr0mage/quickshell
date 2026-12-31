import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Appareils du réseau, en ligne d'abord ; un clic déplie les actions. On peut y glisser des fichiers
ListView {
    id: root
    clip: true
    spacing: 2
    boundsBehavior: Flickable.StopAtBounds
    model: ScriptModel {
        objectProp: "key"
        values: Tailscale.devices
    }

    delegate: CutRect {
        id: row
        required property var modelData
        readonly property bool opened: Tailscale.selectedId === modelData.key
        readonly property string ping: Tailscale.pings[modelData.key] || ""

        width: root.width
        height: opened ? 52 + actions.height + 12 : 52
        radius: 10
        color: drop.containsDrag ? Theme.line : opened ? Theme.hover : mouse.containsMouse ? Theme.lacquer : "transparent"
        border.width: drop.containsDrag ? 1 : 0
        border.color: Theme.vermilion
        clip: true

        Behavior on height {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            id: mouse
            width: parent.width
            height: 52
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Tailscale.selectedId = row.opened ? "" : row.modelData.key
        }
        DropArea {
            id: drop
            anchors.fill: parent
            keys: ["text/uri-list"]
            enabled: row.modelData.online
            onDropped: event => {
                event.accept()
                Tailscale.send(row.modelData, event.urls.map(u => decodeURIComponent(String(u).replace(/^file:\/\//, ""))))
            }
        }

        Text {
            id: glyph
            x: 10
            y: 13
            width: 24
            horizontalAlignment: Text.AlignHCenter
            text: Tailscale.kanjiOf(row.modelData)
            color: row.modelData.online ? Theme.vermilion : Theme.mutedColor
            opacity: row.modelData.online ? 1 : 0.5
            font.family: Theme.kanjiFont
            font.pixelSize: 19
            font.weight: Font.Light
        }
        Column {
            anchors.left: glyph.right
            anchors.leftMargin: 10
            anchors.right: state.left
            anchors.rightMargin: 10
            y: 9
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: row.modelData.name
                color: row.modelData.online ? Theme.textColor : Theme.mutedColor
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                elide: Text.ElideRight
                text: row.modelData.ip + (row.modelData.mine || row.modelData.owner === "" ? "" : "  ·  " + row.modelData.owner)
                color: Theme.mutedColor
                font.family: Theme.monoFont
                font.pixelSize: 10
            }
        }
        Text {
            id: state
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 18
            text: row.modelData.expired ? "Clé expirée" : row.ping !== "" ? row.ping : Tailscale.pathOf(row.modelData)
            color: row.modelData.expired ? Theme.vermilion : row.modelData.address !== "" && row.modelData.online || row.ping.includes("direct") ? Irezumi.green : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }

        Column {
            id: actions
            x: 44
            y: 52
            width: parent.width - 56
            visible: row.height > 56
            spacing: 8

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: [row.modelData.os, "↓ " + Tailscale.size(row.modelData.rx), "↑ " + Tailscale.size(row.modelData.tx), row.modelData.routes].filter(t => t !== "").join("   ")
                color: Theme.mutedColor
                font.family: Theme.monoFont
                font.pixelSize: 10
            }
            Flow {
                width: parent.width
                spacing: 6

                Chip {
                    text: "Copier l’IP"
                    onClicked: Tailscale.copy(row.modelData.ip)
                }
                Chip {
                    visible: row.modelData.fullName !== ""
                    text: "Copier le nom"
                    onClicked: Tailscale.copy(row.modelData.fullName)
                }
                Chip {
                    visible: row.modelData.online
                    text: "Ping"
                    onClicked: Tailscale.ping(row.modelData)
                }
                Chip {
                    visible: row.modelData.online && !/android|ios/i.test(row.modelData.os)
                    text: "SSH"
                    onClicked: Tailscale.ssh(row.modelData)
                }
                Chip {
                    visible: row.modelData.online
                    text: "Envoyer un fichier"
                    onClicked: Tailscale.send(row.modelData, [])
                }
                Chip {
                    visible: row.modelData.exitOption
                    text: row.modelData.exit ? "Arrêter la sortie" : "Sortir par lui"
                    selected: row.modelData.exit
                    onClicked: Tailscale.useExit(row.modelData.exit ? "" : row.modelData.ip)
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: root.count === 0
        width: 260
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "Aucun autre appareil. Installe Tailscale sur ton téléphone ou un autre ordinateur, avec le même compte."
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }
}
