import QtQuick
import qs.config

// Choix d'une sortie ou d'une entrée pour une application
CutRect {
    id: root
    property string text: ""
    property string detail: ""
    property bool selected: false
    signal clicked()

    height: detail === "" ? 34 : 44
    radius: 8
    color: selected ? Theme.hover : mouse.containsMouse ? Theme.lacquer : "transparent"

    Rectangle {
        id: dot
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: "transparent"
        border.width: root.selected ? 4 : 1
        border.color: root.selected ? Theme.vermilion : Theme.mutedColor
    }

    Column {
        anchors.left: dot.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.text
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.weight: root.selected ? Font.DemiBold : Font.Normal
        }
        Text {
            width: parent.width
            visible: root.detail !== ""
            elide: Text.ElideRight
            text: root.detail
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: 10
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
