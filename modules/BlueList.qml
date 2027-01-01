import QtQuick
import Quickshell
import qs.components
import qs.services

// Liste d'appareils ; les lignes restent en place quand un appareil apparaît
ListView {
    id: root
    property var devices: []

    clip: true
    spacing: 4
    boundsBehavior: Flickable.StopAtBounds
    model: ScriptModel {
        values: root.devices
    }

    delegate: DeviceRow {
        required property var modelData
        width: root.width
        device: modelData
        selected: Devices.selected === modelData
        onClicked: Devices.selected = modelData
    }

    displaced: Transition {
        NumberAnimation { property: "y"; duration: 220; easing.type: Easing.OutCubic }
    }
    move: displaced
}
