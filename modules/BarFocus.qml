import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

Item {
    id: root

    readonly property var window: Niri.focusedWindow
    readonly property string appId: window ? (window.app_id || "") : ""

    // Entrée .desktop correspondante (donne un joli nom et une icône)
    readonly property var entry: appId !== "" ? (DesktopEntries.heuristicLookup(appId) || null) : null
    readonly property string iconSource: Quickshell.iconPath(
        entry ? entry.icon : appId.toLowerCase(), true)


    Rectangle {

        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: Theme.topSize
        color: "transparent"

        IconImage {
            id: icon
      		anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            visible: root.iconSource !== ""
      		width: 18
      		height: 18
      		source: root.iconSource
    	}
    }
}
