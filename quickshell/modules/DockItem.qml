import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

// Bouton du dock : carré au trait ivoire, trait vermillon à gauche quand l'application est ouverte
Rectangle {
    id: root
    required property var app

    readonly property var entry: DesktopEntries.heuristicLookup(app.desktop) || null
    readonly property string iconSource: {
        const icon = entry ? (entry.icon || "") : app.desktop
        if (icon === "")
            return ""
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true)
    }
    readonly property bool running: Object.values(Niri.windows).some(w => w.app_id === root.app.appId)

    width: Theme.dockItemSize
    height: Theme.dockItemSize
    radius: Theme.dockItemRadius
    color: mouse.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: Theme.line

    function launch() {
        if (entry)
            entry.execute()
        else if (app.command && app.command.length > 0)
            Quickshell.execDetached(app.command)
    }

    // Indicateur « ouverte »
    Rectangle {
        visible: root.running
        x: -10
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: 16
        radius: 2
        color: Theme.vermilion
    }

    IconImage {
        anchors.fill: parent
        anchors.margins: 9
        visible: root.iconSource !== ""
        source: root.iconSource
    }

    // Repli : initiale de l'application
    Text {
        anchors.centerIn: parent
        visible: root.iconSource === ""
        text: root.app.name.charAt(0)
        color: Theme.ivory
        font.family: Theme.fontFamily
        font.pixelSize: 16
        font.weight: Font.Bold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.launch()
    }
}
