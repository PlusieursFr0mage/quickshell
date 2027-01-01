import QtQuick
import qs.config
import qs.services

// Appareil dans la liste : sceau du type, nom, état, batterie, bouton
Box {
    id: root
    required property var device
    property bool selected: false
    signal clicked()

    // Un appareil oublié disparaît juste avant sa ligne : d'où les « ? »
    readonly property bool linked: device?.connected ?? false
    readonly property bool busy: device ? Devices.isBusy(device) : false
    readonly property string action: device ? Devices.actionText(device) : ""

    height: 64
    color: selected ? Theme.hover : mouse.containsMouse ? Theme.lacquer : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
        onDoubleClicked: Devices.act(root.device)
    }

    Box {
        id: seal
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 42
        height: 42
        color: root.linked ? Theme.vermilion : "transparent"
        border.width: root.linked ? 0 : 1
        border.color: Theme.line

        Sign {
            anchors.centerIn: parent
            text: Kinds.sign(root.device)
            color: root.linked ? Theme.accentText : Theme.mutedColor
            font.pixelSize: 21
        }

        // Respire pendant une connexion
        SequentialAnimation on opacity {
            running: root.busy
            loops: Animation.Infinite
            alwaysRunToEnd: true
            NumberAnimation { to: 0.35; duration: 450; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 450; easing.type: Easing.InOutSine }
        }
    }

    Column {
        anchors.left: seal.right
        anchors.leftMargin: 14
        anchors.right: battery.visible ? battery.left : button.left
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.device?.name ?? ""
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.device ? Kinds.label(root.device) + "  ·  " + Devices.stateText(root.device) : ""
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
    }

    BatteryTag {
        id: battery
        visible: root.linked && (root.device?.batteryAvailable ?? false)
        level: root.device?.battery ?? 0
        anchors.right: button.left
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
    }

    ActionButton {
        id: button
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 104
        visible: !(root.device?.blocked ?? false)
        text: root.action
        primary: !root.linked && !root.busy && (root.selected || mouse.containsMouse)
        enabled: root.action === "Annuler" || !root.busy
        onClicked: {
            root.clicked()
            Devices.act(root.device)
        }
    }
}
