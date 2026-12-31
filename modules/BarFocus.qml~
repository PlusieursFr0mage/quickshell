import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

// Application au premier plan : son icône seule
Item {
    id: root

    readonly property var window: Umbriel.focusedWindow
    readonly property string appId: window ? (window.app_id || "") : ""

    // Entrée .desktop correspondante (donne l'icône)
    readonly property var entry: appId !== "" ? (DesktopEntries.heuristicLookup(appId) || null) : null
    readonly property string iconSource: {
        if (appId === "")
            return ""
        const icon = entry ? (entry.icon || "") : appId.toLowerCase()
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true)
    }

    implicitWidth: 18
    implicitHeight: 18

    IconImage {
        anchors.fill: parent
        visible: root.iconSource !== ""
        source: root.iconSource
    }
}
