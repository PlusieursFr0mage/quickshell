import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.config

// Ligne de résultat : icône, nom, type à droite ; vermillon quand elle est sélectionnée
Rectangle {
    id: root
    required property var entry
    property bool selected: false

    signal activated()
    signal hovered()

    readonly property string iconSource: {
        const icon = entry.icon || ""
        if (icon === "")
            return ""
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true)
    }

    height: Theme.launcherRowHeight
    radius: Theme.menuItemRadius
    color: selected ? Theme.vermilion : "transparent"

    IconImage {
        id: icon
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        visible: root.iconSource !== ""
        source: root.iconSource
    }

    // Repli si l'application n'a pas d'icône trouvable
    Rectangle {
        anchors.fill: icon
        visible: root.iconSource === ""
        radius: 5
        color: "transparent"
        border.width: 1
        border.color: root.selected ? "white" : Theme.line

        Text {
            anchors.centerIn: parent
            text: root.entry.name.charAt(0).toUpperCase()
            color: root.selected ? "white" : Theme.ivory
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.Bold
        }
    }

    Text {
        anchors.left: icon.right
        anchors.leftMargin: 10
        anchors.right: kind.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: root.entry.name
        color: root.selected ? "white" : Theme.ivory
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Text {
        id: kind
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: root.entry.isAppImage === true ? "AppImage" : "Application"
        color: root.selected ? "#ccffffff" : Theme.muted
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: root.hovered()
        onClicked: root.activated()
    }
}
