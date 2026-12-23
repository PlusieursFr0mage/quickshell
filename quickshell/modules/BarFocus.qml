import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

// Application au premier plan, façon macOS : icône + nom en gras ; « Bureau » sans fenêtre
Row {
    id: root
    property real maxWidth: Theme.barFocusMaxWidth

    readonly property var window: Niri.focusedWindow
    readonly property string appId: window ? (window.app_id || "") : ""
    readonly property var entry: appId !== "" ? (DesktopEntries.heuristicLookup(appId) || null) : null
    readonly property string iconSource: appId === "" ? ""
        : Quickshell.iconPath(entry ? entry.icon : appId.toLowerCase(), true)
    readonly property string appName: window === null ? "Bureau"
        : entry ? entry.name
        : prettify(appId)

    function prettify(id) {
        if (id === "")
            return window && window.title ? window.title : ""
        const last = id.split(".").pop().replace(/[-_]/g, " ")
        return last.charAt(0).toUpperCase() + last.slice(1)
    }

    spacing: 8

    IconImage {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.iconSource !== ""
        width: 16
        height: 16
        source: root.iconSource
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Math.max(0, root.maxWidth - 24))
        elide: Text.ElideRight
        text: root.appName
        color: Theme.ivory
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: Font.Bold
    }
}
