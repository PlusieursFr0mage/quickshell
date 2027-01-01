import QtQuick
import qs.components
import qs.config
import qs.services

// Tous les ports publiés, conteneurs actifs d'abord ; dessous, les réseaux entre conteneurs
DockerList {
    id: root
    values: Docker.portList
    empty: "Aucun port publié : tes conteneurs ne sont pas joignables depuis l’ordinateur."

    delegate: DockerItem {
        id: row
        required property var modelData
        readonly property bool live: modelData.container.running
        width: ListView.view.width
        sign: "door"
        on: live
        title: Docker.address(modelData)
        detail: modelData.container.name + "  ·  " + (!live ? "arrêté" : modelData.local ? "cet ordinateur" : modelData.everywhere ? "ouvert au réseau" : modelData.ip)
        onClicked: if (live) Docker.openPort(modelData)

        side: [
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "→ " + row.modelData.port + (row.modelData.proto === "tcp" ? "" : "/" + row.modelData.proto)
                color: Theme.mutedColor
                font.family: Theme.monoFont
                font.pixelSize: 11
            },
            Chip {
                anchors.verticalCenter: parent.verticalCenter
                text: "Copier"
                onClicked: Docker.copy(Docker.address(row.modelData))
            },
            Chip {
                anchors.verticalCenter: parent.verticalCenter
                visible: row.live && Docker.isWeb(row.modelData)
                text: "Ouvrir"
                selected: true
                onClicked: Docker.openPort(row.modelData)
            }
        ]
    }

    footer: Column {
        id: networks
        width: ListView.view.width
        topPadding: 14
        visible: root.values.length > 0

        Text {
            x: 10
            bottomPadding: 6
            text: "Réseaux"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
        Repeater {
            model: Docker.networks.filter(n => !n.builtin || n.users.length > 0)

            DockerItem {
                id: net
                required property var modelData
                width: networks.width
                sign: "net"
                on: modelData.users.length > 0
                title: modelData.name
                detail: modelData.users.length > 0 ? modelData.users.join(", ") : "Inutilisé"

                side: [
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: net.modelData.subnet
                        color: Theme.mutedColor
                        font.family: Theme.monoFont
                        font.pixelSize: 11
                    },
                    ConfirmChip {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !net.modelData.builtin && net.modelData.users.length === 0
                        label: "Supprimer"
                        question: "Supprimer ?"
                        onConfirmed: Docker.removeNetwork(net.modelData)
                    }
                ]
            }
        }
    }
}
