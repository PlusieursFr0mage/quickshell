import QtQuick
import qs.components
import qs.services

// Réseaux déjà enregistrés, le plus récent en premier
Item {
    WifiList {
        anchors.fill: parent
        networks: Wifi.saved
    }

    Empty {
        anchors.centerIn: parent
        visible: Wifi.saved.length === 0
        sign: "cloud"
        title: "Aucun réseau enregistré"
        detail: "Ceux que tu rejoins apparaîtront ici."
    }
}
