import QtQuick
import qs.config

// Thème enregistré : aperçu, nom, coche quand il est appliqué
Item {
    id: root
    required property var theme
    property bool selected: false
    property bool active: false

    signal clicked()
    signal applied()
    signal removed()

    ThemePreview {
        id: preview
        width: parent.width
        c: root.theme.colors
        border.width: root.selected ? 2 : 1
        border.color: root.selected ? Theme.vermilion : Theme.line
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onDoubleClicked: root.applied()
    }

    Box {
        visible: root.active
        anchors.right: preview.right
        anchors.bottom: preview.bottom
        anchors.margins: 9
        width: 24
        height: 24
        color: Theme.vermilion

        Sign {
            anchors.centerIn: parent
            text: "check"
            color: Theme.accentText
            font.pixelSize: 17
        }
    }

    Text {
        anchors.top: preview.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.rightMargin: root.theme.own ? 80 : 0
        elide: Text.ElideRight
        text: root.theme.name
        color: Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.weight: Font.Medium
    }

    Text {
        id: remove
        anchors.top: preview.bottom
        anchors.topMargin: 8
        anchors.right: parent.right
        visible: root.theme.own
        text: "Supprimer"
        color: removeMouse.containsMouse ? Theme.vermilion : Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.smallFontSize

        MouseArea {
            id: removeMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removed()
        }
    }
}
