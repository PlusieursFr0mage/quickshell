import QtQuick
import qs.config

// Entrée de la barre latérale : dessin, nom ; pleine quand la page est ouverte
Box {
    id: root
    property string sign: ""
    property string text: ""
    property string detail: ""
    property bool current: false
    signal clicked()

    height: 44
    color: current ? Theme.ivory : mouse.containsMouse ? Theme.hover : "transparent"

    Sign {
        id: glyph
        x: 14
        width: 24
        anchors.verticalCenter: parent.verticalCenter
        text: root.sign
        color: root.current ? Theme.ink : Theme.mutedColor
        font.pixelSize: 18
    }

    Text {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: root.current ? Theme.ink : Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: root.current ? Font.DemiBold : Font.Normal
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.detail
        color: root.current ? Theme.ink : Theme.mutedColor
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
