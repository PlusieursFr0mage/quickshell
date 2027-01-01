import QtQuick
import qs.components
import qs.config
import qs.services

// Réseaux à portée
Item {
    Item {
        id: header
        x: 10
        width: parent.width - 10
        height: 44

        Radar {
            id: radar
            anchors.verticalCenter: parent.verticalCenter
            running: Wifi.scanning
        }
        Text {
            anchors.left: radar.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: Wifi.scanning ? "Recherche en cours…"
                : Wifi.available.length + (Wifi.available.length > 1 ? " réseaux à portée" : " réseau à portée")
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Chip {
                text: "Réseau masqué"
                enabled: Wifi.busyKey === ""
                onClicked: Wifi.askHidden()
            }
            Chip {
                text: "Chercher"
                enabled: !Wifi.scanning
                opacity: enabled ? 1 : 0.4
                onClicked: Wifi.scan()
            }
        }
    }

    WifiList {
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.bottom: parent.bottom
        width: parent.width
        networks: Wifi.available
    }

    Empty {
        anchors.centerIn: parent
        visible: Wifi.available.length === 0
        sign: "search"
        title: "Aucun réseau à portée pour l’instant"
        detail: "La recherche reprend toute seule. Un réseau masqué se rejoint par son nom, avec le bouton du haut."
    }
}
