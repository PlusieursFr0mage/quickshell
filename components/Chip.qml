import QtQuick
import qs.config

// Choix dans une liste : plein quand il est sélectionné, filet clair au survol
Box {
    id: root
    property string text: ""
    property bool selected: false
    readonly property bool aim: true        // cible du cadre orange
    signal clicked()

    implicitWidth: label.implicitWidth + 20
    implicitHeight: 28
    opacity: enabled ? 1 : 0.4
    color: selected ? Theme.ivory : "transparent"
    border.width: 1
    border.color: selected || mouse.containsMouse ? Theme.ivory : Theme.line

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.selected ? Theme.ink : Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
        font.weight: root.selected ? Font.DemiBold : Font.Normal
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
