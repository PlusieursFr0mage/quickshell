import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config
import qs.services

// Bouton du dock, style Ryoku : logo de l'application, filet ivoire au survol,
// trait vermillon à gauche quand l'application est ouverte
Rectangle {
    id: root
    required property string icon
    required property var command

    readonly property string program: command.length > 0 ? String(command[0]) : ""

    // Logo : celui de l'entrée .desktop de l'application, sinon le nom d'icône d'Apps.qml
    readonly property var entry: program !== "" ? (DesktopEntries.heuristicLookup(program) || null) : null
    readonly property string iconSource: {
        const candidates = [entry ? entry.icon : "", root.icon, program.toLowerCase()]
        for (const name of candidates) {
            if (!name)
                continue
            if (name.startsWith("/"))
                return "file://" + name
            const path = Quickshell.iconPath(name, true)
            if (path !== "")
                return path
        }
        return ""
    }

    // Ouverte si une fenêtre Umbriel porte le nom de la commande (kitty, firefox, org.gnome.Nautilus…)
    readonly property bool running: program !== ""
        && Object.values(Umbriel.windows).some(w => (w.app_id || "").toLowerCase().includes(root.program.toLowerCase()))

    width: Theme.dockItemSize
    height: Theme.dockItemSize
    radius: Theme.dockItemRadius
    color: mouse.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: mouse.containsMouse ? Theme.glassBorder : "transparent"

    Behavior on border.color {
        ColorAnimation {
            duration: 150
        }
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
        anchors.margins: 6
        visible: root.iconSource !== ""
        source: root.iconSource
    }

    // Repli si aucun logo n'est trouvé : initiale
    Text {
        anchors.centerIn: parent
        visible: root.iconSource === ""
        text: root.program.charAt(0).toUpperCase()
        color: Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 16
        font.weight: Font.Bold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.entry ? root.entry.execute() : Quickshell.execDetached(root.command)
    }
}
