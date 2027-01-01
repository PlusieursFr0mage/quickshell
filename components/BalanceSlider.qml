import QtQuick
import qs.config

// Équilibre gauche / droite ; s'accroche au centre, double-clic pour y revenir
Item {
    id: root
    property real value: 0          // -1 à 1
    signal moved(real value)

    implicitHeight: 28

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        color: Theme.line

        Rectangle {
            x: Math.min(0.5, (root.value + 1) / 2) * parent.width
            width: Math.abs(root.value) / 2 * parent.width
            height: parent.height
            color: Theme.vermilion
        }
        Rectangle {
            anchors.centerIn: parent
            width: 1
            height: 12
            color: Theme.mutedColor
        }
    }
    Rectangle {
        x: (root.value + 1) / 2 * (parent.width - width)
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        color: Theme.ivory
    }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function follow(x) {
            const v = Math.max(-1, Math.min(1, (x - 7) / (width - 14) * 2 - 1))
            root.moved(Math.abs(v) < 0.06 ? 0 : Math.round(v * 100) / 100)
        }
        onPressed: event => follow(event.x)
        onPositionChanged: event => follow(event.x)
        onDoubleClicked: root.moved(0)
    }
}
