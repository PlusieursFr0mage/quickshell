import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.components
import qs.config

// Bluetooth, style Ryoku : accent quand un appareil est connecté, estompé quand il est éteint.
// Un clic ouvre (ou ferme) Aoba. Masqué sans adaptateur
Cartouche {
    id: root
    pressable: true
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter !== null && adapter.enabled
    readonly property var connected: on ? adapter.devices.values.filter(d => d.connected) : []

    visible: adapter !== null

    Row {
        anchors.verticalCenter: parent.verticalCenter
        BluetoothIcon {
            anchors.verticalCenter: parent.verticalCenter
            color: root.connected.length > 0 ? Theme.vermilion : Theme.mutedColor
            opacity: root.on ? 1 : 0.4
        }
    }

    TapHandler {
        margin: root.padding
        onTapped: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/aoba"])
    }
}
