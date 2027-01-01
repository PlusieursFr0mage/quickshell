import QtQuick
import qs.config
import qs.services

// Réseau dans la liste : sceau de sécurité, nom, état, signal, bouton
Box {
    id: root
    required property var network
    property bool selected: false
    signal clicked()

    readonly property bool linked: network.active
    readonly property bool busy: Wifi.isBusy(network)

    height: 64
    color: selected ? Theme.hover : mouse.containsMouse ? Theme.lacquer : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
        onDoubleClicked: Wifi.act(root.network)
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
            text: Wifi.sign(root.network)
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
        anchors.right: strength.visible ? strength.left : button.left
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.network.ssid
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: Wifi.stateText(root.network) + (root.network.band !== "" ? "  ·  " + root.network.band : "")
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
    }

    Signal {
        id: strength
        visible: root.network.inRange
        level: root.network.signal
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
        text: Wifi.actionText(root.network)
        primary: !root.linked && !root.busy && (root.selected || mouse.containsMouse)
        enabled: Wifi.canAct(root.network)
        onClicked: {
            root.clicked()
            Wifi.act(root.network)
        }
    }
}
