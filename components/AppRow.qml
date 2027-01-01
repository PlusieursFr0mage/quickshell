import Quickshell
import QtQuick
import qs.config
import qs.services

// Application du lanceur : nom et description, puis son genre et ses fenêtres ouvertes
Rectangle {
    id: root
    required property var item           // entrée du menu, AppImage, application épinglée ou recherche web
    property bool current: false
    readonly property bool aim: true
    signal pointed()
    signal chosen()

    readonly property bool web: item.sign !== undefined
    // Une application épinglée (Apps.qml) n'a qu'un nom : le reste vient du menu
    readonly property var entry: item.program ? DesktopEntries.heuristicLookup(String(item.program[0])) || null : web ? null : item
    readonly property string program: web ? "browser" : item.program ? String(item.program[0]) : item.isAppImage ? item.name : item.id
    readonly property string detail: web ? "Aucune application trouvée" : entry ? entry.comment || entry.genericName || "" : ""
    readonly property string command: web ? "" : Launcher.commandOf(item.program ? { command: item.program } : item)
    readonly property int opened: web ? 0 : Launcher.windowsOf(entry, program)
    readonly property string kind: web ? "WEB" : entry ? Launcher.kindOf(entry) : ""
    readonly property color soft: current ? Qt.alpha(Theme.ink, 0.7) : Theme.mutedColor

    height: 42
    color: current ? Theme.ivory : "transparent"

    AppSign {
        x: 11
        anchors.verticalCenter: parent.verticalCenter
        program: root.program
        entry: root.item.id !== undefined && !root.item.isAppImage ? root.item : null
        icon: root.item.icon || ""
        size: 18
        color: root.current ? Theme.ink : Theme.ivory
    }

    Column {
        x: 42
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - side.width - 22
        spacing: 1

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.item.name
            color: root.current ? Theme.ink : Theme.textColor
            font.family: Viseur.labelFont
            font.pixelSize: 15
            font.letterSpacing: 0.4
        }
        Text {
            width: parent.width
            visible: text !== ""
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.detail
            color: root.soft
            font.family: Viseur.labelFont
            font.pixelSize: 12
        }
    }

    Column {
        id: side
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            anchors.right: parent.right
            visible: text !== ""
            text: root.kind
            color: root.soft
            font.family: Viseur.labelFont
            font.pixelSize: 11
            font.letterSpacing: 1
        }
        Text {
            anchors.right: parent.right
            visible: root.opened > 0
            text: root.opened > 1 ? root.opened + " OUVERTES" : "OUVERTE"
            color: root.current ? Theme.ink : Theme.vermilion
            font.family: Viseur.labelFont
            font.pixelSize: 11
            font.letterSpacing: 1
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.pointed()
        onClicked: root.chosen()
    }
}
