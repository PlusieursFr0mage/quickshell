import QtQuick
import qs.components
import qs.config
import qs.services

// Docker dans le dock : coloré quand des conteneurs tournent. Clic : panneau
CutRect {
    id: root
    required property string screenName
    readonly property bool open: DockPanel.isOpen("docker", screenName)
    readonly property bool active: Docker.activeCount > 0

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

    CrateIcon {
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
        onClicked: DockPanel.toggle("docker", root.screenName)
    }
}
