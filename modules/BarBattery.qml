import QtQuick
import qs.components
import qs.config
import qs.services

// Batterie pour la barre : icône à gauche, pourcentage à droite
Row {
    visible: Battery.available
    spacing: 6

    BatteryIcon {
        anchors.verticalCenter: parent.verticalCenter
        level: Battery.level
        charging: Battery.charging
        color: Battery.accent
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Battery.percent + "%"
        color: Battery.accent
        font.family: Theme.fontFamily
        font.pixelSize: 12
        font.weight: Font.Medium
    }
}
