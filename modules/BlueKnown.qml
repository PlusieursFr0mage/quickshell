import QtQuick
import qs.components
import qs.services

// Appareils déjà appairés, les connectés en premier
Item {
    BlueList {
        anchors.fill: parent
        devices: Devices.known
    }

    Empty {
        anchors.centerIn: parent
        visible: Devices.known.length === 0
        sign: "cloud"
        title: "Aucun appareil"
        detail: "Mets ton appareil en mode appairage, puis cherche-le."

        ActionButton {
            text: "Ajouter un appareil"
            primary: true
            onClicked: Devices.page = 1
        }
    }
}
