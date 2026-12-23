import QtQuick
import qs.config

// Dock à gauche : icônes centrées verticalement
Item {
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.topMargin: Theme.topSize
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Theme.bottomSize
    width: Theme.leftSize

    Column {
        anchors.centerIn: parent
        spacing: Theme.dockSpacing

        Repeater {
            model: Apps.dock

            DockItem {
                required property var modelData
                app: modelData
            }
        }
    }
}
