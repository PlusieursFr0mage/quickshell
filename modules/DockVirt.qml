import QtQuick
import qs.components
import qs.config
import qs.services

// Machines virtuelles dans le dock : coloré quand l'une est allumée. Clic : panneau
CutRect {
    id: root
    required property string screenName
    readonly property bool open: DockPanel.isOpen("virt", screenName)
    readonly property bool active: Virt.activeCount > 0

    width: Theme.dockItemSize
    height: Theme.dockItemSize
    radius: Theme.dockItemRadius
    color: mouse.containsMouse || open ? Theme.hover : "transparent"
    border.width: 1
    border.color: open ? Theme.vermilion : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: 200
        }
    }

    NestIcon {
        anchors.centerIn: parent
        size: 24
        color: Theme.mutedColor
        accent: root.active ? Theme.vermilion : Theme.mutedColor
        opacity: root.active ? 1 : 0.5
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: DockPanel.toggle("virt", root.screenName)
    }
}
