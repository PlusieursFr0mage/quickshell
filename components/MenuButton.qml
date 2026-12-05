import QtQuick
import qs.config

// Bouton de menu : fond teinté de la couleur d'accent
Rectangle {
    id: root
    property string text: ""
    property color accent: Theme.textColor
    signal clicked()

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 32
    radius: 10
    opacity: enabled ? 1 : 0.4
    color: Qt.rgba(accent.r, accent.g, accent.b, mouse.containsMouse ? 0.3 : 0.16)

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.accent
        font.family: Theme.fontFamily
        font.pixelSize: 12
        font.weight: Font.Medium
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
