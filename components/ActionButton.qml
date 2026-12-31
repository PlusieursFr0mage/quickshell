import QtQuick
import qs.config

// Bouton : plein quand il est principal, à filet sinon
CutRect {
    id: root
    property string text: ""
    property bool primary: false
    signal clicked()

    implicitWidth: label.implicitWidth + 28
    implicitHeight: 34
    radius: 9
    opacity: enabled ? 1 : 0.4
    color: primary ? (mouse.containsMouse ? Qt.lighter(Theme.vermilion, 1.12) : Theme.vermilion)
        : mouse.containsMouse ? Theme.hover : "transparent"
    border.width: primary ? 0 : 1
    border.color: Theme.line

    Glow {
        radius: root.radius
        visible: root.primary && root.enabled && Irezumi.glow
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.primary ? Theme.accentText : Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
        font.weight: root.primary ? Font.DemiBold : Font.Medium
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
