import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.components
import qs.config
import qs.services

// Application au premier plan : son icône seule
Cartouche {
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

    visible: iconSource !== ""
    padding: 6

    IconImage {
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 18
        source: root.iconSource
    }
}
