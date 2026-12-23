pragma Singleton
import Quickshell
import Quickshell.Services.UPower
import QtQuick
import qs.config

Singleton {
    readonly property var device: UPower.displayDevice

    readonly property bool available: device !== null && device.isPresent
    readonly property real level: available ? device.percentage : 0     // 0 à 1
    readonly property int percent: Math.round(level * 100)

    readonly property bool charging: available && device.state === UPowerDeviceState.Charging

    readonly property bool low: available && percent <= Theme.batteryLowLevel

    // Couleur selon le niveau
    readonly property color accent: percent <= Theme.batteryCriticalLevel ? Theme.batteryCritical
        : percent <= Theme.batteryLowLevel ? Theme.batteryLow
        : Theme.batteryNormal
}
