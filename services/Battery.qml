pragma Singleton
import Quickshell
import Quickshell.Services.UPower
import qs.config
import QtQuick

Singleton {
    readonly property var device: UPower.displayDevice

    readonly property bool available: device !== null && device.isPresent
    readonly property real level: available ? device.percentage : 0     // 0 à 1
    readonly property int percent: Math.round(level * 100)

    readonly property bool charging: available && device.state === UPowerDeviceState.Charging
    readonly property bool pluggedIn: charging
        || (available && (device.state === UPowerDeviceState.FullyCharged
            || device.state === UPowerDeviceState.PendingCharge))

    // Couleur selon l'état
    readonly property color accent: pluggedIn ? Theme.batteryCharging
        : percent <= Theme.batteryCriticalLevel ? Theme.batteryCritical
        : percent <= Theme.batteryLowLevel ? Theme.batteryLow
        : Theme.textColor
}
