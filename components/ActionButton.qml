import QtQuick
import qs.config

// Bouton : plein quand il est principal, à filet sinon
Box {
    id: root
    property string text: ""
    property bool primary: false
    readonly property bool aim: true        // cible du cadre orange
    signal clicked()

    implicitWidth: label.implicitWidth + 28
    implicitHeight: 34
    opacity: enabled ? 1 : 0.4
    color: !primary ? "transparent" : mouse.containsMouse ? Theme.vermilion : Theme.ivory
    border.width: 1
    border.color: primary ? color : mouse.containsMouse ? Theme.ivory : Theme.line

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.primary ? Theme.ink : Theme.textColor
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
