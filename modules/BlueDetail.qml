import QtQuick
import qs.components
import qs.config
import qs.services

// Appareil sélectionné : état, nom, réglages, oubli
Item {
    id: root
    readonly property var device: Devices.selected
    property bool confirming: false     // « Oublier » demande une confirmation

    onDeviceChanged: {
        confirming = false
        showName()
    }

    function showName() {
        if (name.input.activeFocus)
            return
        name.text = device ? device.name : ""
        Qt.callLater(() => name.input.ensureVisible(0))     // montre le début des noms longs
    }
    Connections {
        target: root.device

        function onNameChanged() {
            root.showName()
        }
    }

    Rectangle {
        width: 1
        height: parent.height
        x: -20
        color: Theme.line
    }

    Column {
        anchors.centerIn: parent
        visible: root.device === null
        spacing: 12

        DotText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Bluetooth"
            color: Theme.line
            dot: 3
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Choisis un appareil"
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }
    }

    Column {
        width: parent.width
        visible: root.device !== null
        spacing: 14

        Box {
            width: parent.width
            height: 132
            color: Theme.ink
            border.width: 1
            border.color: root.device && root.device.connected ? Theme.vermilion : Theme.line

            Sign {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: battery.visible ? -12 : 0
                text: Kinds.sign(root.device)
                color: root.device && root.device.connected ? Theme.vermilion : Theme.mutedColor
                font.pixelSize: 62
            }
            BatteryTag {
                id: battery
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                visible: root.device !== null && root.device.connected && root.device.batteryAvailable
                level: root.device ? root.device.battery : 0
            }
        }

        Field {
            id: name
            width: parent.width
            placeholder: root.device ? root.device.deviceName : ""
            input.readOnly: !root.device || !root.device.paired
            onAccepted: {
                Devices.rename(root.device, text)
                input.focus = false
            }
            input.onActiveFocusChanged: root.showName()
        }

        Text {
            text: root.device ? Kinds.label(root.device) + "  ·  " + root.device.address : ""
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: 10
        }

        SettingRow {
            width: parent.width
            visible: root.device !== null && root.device.paired
            title: "Reconnexion automatique"
            detail: "Dès qu’il est à portée"
            on: root.device !== null && root.device.trusted
            onToggled: root.device.trusted = !root.device.trusted
        }
        SettingRow {
            width: parent.width
            line: false
            title: "Bloquer"
            detail: "Refuse toute connexion"
            on: root.device !== null && root.device.blocked
            onToggled: root.device.blocked = !root.device.blocked
        }
    }

    ActionButton {
        id: forgetButton
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        visible: root.device !== null && Devices.isKnown(root.device)
        width: root.confirming ? parent.width : 96
        height: 38
        primary: root.confirming
        text: root.confirming ? "Oublier pour de bon ?" : "Oublier"
        onClicked: {
            if (root.confirming)
                Devices.forget(root.device)
            else
                root.confirming = true
        }

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    ActionButton {
        anchors.left: forgetButton.visible ? forgetButton.right : parent.left
        anchors.leftMargin: forgetButton.visible ? 8 : 0
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 38
        visible: root.device !== null && !root.confirming && !root.device.blocked
        primary: true
        text: root.device ? Devices.actionText(root.device) : ""
        enabled: root.device !== null && (text === "Annuler" || !Devices.isBusy(root.device))
        onClicked: Devices.act(root.device)
    }

    // Changer d'avis : cliquer ailleurs
    Timer {
        running: root.confirming
        interval: 4000
        onTriggered: root.confirming = false
    }
}
