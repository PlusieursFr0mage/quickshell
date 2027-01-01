import QtQuick
import qs.config

// Interrupteur carré : plein et clair quand il est allumé
Rectangle {
    id: root
    property bool on: false
    readonly property bool aim: true        // cible du cadre orange
    signal clicked()

    implicitWidth: 40
    implicitHeight: 20
    opacity: enabled ? 1 : 0.35
    color: on ? Theme.ivory : "transparent"
    border.width: 1
    border.color: on || mouse.containsMouse ? Theme.ivory : Theme.line

    Rectangle {
        x: root.on ? parent.width - width - 4 : 4
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 12
        color: root.on ? Theme.ink : Viseur.half

        Behavior on x {
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
