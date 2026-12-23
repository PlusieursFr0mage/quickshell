import QtQuick
import qs.config

// Entrée de menu Ryoku : texte à gauche, fond vermillon au survol
Rectangle {
    id: root
    property string text: ""
    signal clicked()

    implicitWidth: label.implicitWidth + 20
    implicitHeight: 34
    radius: Theme.menuItemRadius
    opacity: enabled ? 1 : 0.4
    color: mouse.containsMouse && enabled ? Theme.vermilion : "transparent"

    Text {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: mouse.containsMouse && root.enabled ? "white" : Theme.ivory
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
