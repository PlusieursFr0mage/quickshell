import QtQuick
import qs.components
import qs.config
import qs.services

// Recherche d'appareils à proximité
Item {
    Item {
        id: header
        x: 10
        width: parent.width - 10
        height: 44

        Radar {
            id: radar
            anchors.verticalCenter: parent.verticalCenter
            running: Devices.scanning
        }
        Text {
            anchors.left: radar.right
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: Devices.scanning ? "Recherche en cours…" : "Recherche en pause"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Chip {
                visible: Devices.unnamed.length > 0
                text: "Sans nom (" + Devices.unnamed.length + ")"
                selected: Devices.showUnnamed
                onClicked: Devices.showUnnamed = !Devices.showUnnamed
            }
            Chip {
                text: Devices.scanning ? "Pause" : "Chercher"
                enabled: Devices.joining === null
                onClicked: Devices.adapter.discovering = !Devices.scanning
            }
        }
    }

    BlueList {
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.bottom: parent.bottom
        width: parent.width
        devices: Devices.found
    }

    Empty {
        anchors.centerIn: parent
        visible: Devices.found.length === 0
        sign: "search"
        title: "Rien à proximité pour l’instant"
        detail: "Mets l’appareil en mode appairage : souvent un bouton à garder appuyé quelques secondes, jusqu’à ce que le voyant clignote."
    }
}
