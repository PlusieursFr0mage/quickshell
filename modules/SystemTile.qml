import QtQuick
import qs.components
import qs.config

// Case du module Système : pleine quand elle est active
Box {
    id: root
    property string title: ""
    property string detail: ""
    property bool on: false
    property bool small: false
    readonly property bool aim: true
    signal clicked()

    width: 188
    height: 72
    opacity: enabled ? 1 : 0.5
    color: on ? Theme.ivory : Theme.ink
    border.width: 1
    border.color: on || mouse.containsMouse ? Theme.ivory : Theme.line

    Text {
        x: root.small ? 4 : 12
        y: root.small ? (parent.height - height) / 2 : 11
        width: parent.width - 2 * x
        elide: Text.ElideRight
        horizontalAlignment: root.small ? Text.AlignHCenter : Text.AlignLeft
        text: root.title.charAt(0).toUpperCase() + root.title.slice(1)
        color: root.on ? Theme.ink : Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: root.small ? 13 : 15
        font.weight: Font.Medium
    }
    Text {
        x: 12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        width: parent.width - 24
        visible: !root.small
        elide: Text.ElideRight
        text: root.detail
        color: root.on ? Theme.ink : Theme.mutedColor
        opacity: root.on ? 0.72 : 1
        font.family: Theme.fontFamily
        font.pixelSize: 13
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
