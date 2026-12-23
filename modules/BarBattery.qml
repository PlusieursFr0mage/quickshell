import QtQuick
import qs.components
import qs.config
import qs.services

// Batterie pour la barre : icône à gauche, pourcentage à droite
Rectangle {

    anchors.verticalCenter: parent.verticalCenter
    width: icon.implicitWidth + Theme.backgroundGap
    height: Theme.backgroundSize
    color: Theme.background
    radius: Theme.backgroundRadius

    // Batterie pour la barre : icône avec le pourcentage à l'intérieur
    BatteryIcon {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Battery.available
        level: Battery.level
        percent: Battery.percent
        charging: Battery.charging
        color: Battery.accent
    }
}
