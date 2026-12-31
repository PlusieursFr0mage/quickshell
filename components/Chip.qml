import QtQuick
import qs.config

// Choix dans une liste : fond d'accent quand il est sélectionné
CutRect {
    id: root
    property string text: ""
    property bool selected: false
    signal clicked()

    implicitWidth: label.implicitWidth + 22
    implicitHeight: 28
    radius: 8
    color: selected ? Theme.vermilion : mouse.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: selected ? Theme.vermilion : Theme.line

    Glow {
        radius: root.radius
        visible: root.selected && Irezumi.glow
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.selected ? Theme.accentText : Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
        font.weight: root.selected ? Font.DemiBold : Font.Normal
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
