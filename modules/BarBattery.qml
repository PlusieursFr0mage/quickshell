import QtQuick
import qs.components
import qs.config
import qs.services

// Batterie, style Ryoku : pile fine à gauche, pourcentage à droite
Cartouche {
    visible: Battery.available

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        BatteryIcon {
            anchors.verticalCenter: parent.verticalCenter
            level: Battery.level
            charging: Battery.charging
            color: Battery.accent
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.percent + " %"
            color: Battery.percent <= Theme.batteryLowLevel ? Battery.accent : Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }
    }
}
