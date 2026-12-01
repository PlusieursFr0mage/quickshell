import QtQuick
import qs.config

Item {
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.topMargin: Theme.topSize
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Theme.bottomSize
    width: Theme.leftSize

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Theme.dockPadding
        spacing: Theme.dockSpacing

        Repeater {
            model: Apps.dock

            DockItem {
                required property var modelData
                icon: modelData.icon
                command: modelData.command
            }
        }
    }
}
