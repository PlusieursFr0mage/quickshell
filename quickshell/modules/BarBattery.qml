import QtQuick
import qs.components
import qs.config
import qs.services

// Batterie : pile fine à gauche, pourcentage à droite
Row {
    visible: Battery.available
    spacing: 6

    BatteryIcon {
        anchors.verticalCenter: parent.verticalCenter
        level: Battery.level
        charging: Battery.charging
        color: Battery.accent
    }

    BarText {
        anchors.verticalCenter: parent.verticalCenter
        text: Battery.percent + " %"
        color: Battery.low ? Battery.accent : Theme.muted
    }
}
