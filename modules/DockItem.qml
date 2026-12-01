import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config

Rectangle {
    id: root
    required property string icon
    required property var command

    width: Theme.dockItemSize
    height: Theme.dockItemSize
    radius: 8
    color: mouse.containsMouse ? Theme.hover : "transparent"

    IconImage {
        anchors.fill: parent
        anchors.margins: 6
        source: Quickshell.iconPath(root.icon, true)
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: Quickshell.execDetached(root.command)
    }
}
