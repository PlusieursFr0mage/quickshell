import QtQuick
import qs.components
import qs.config
import qs.services

// Petite horloge au-dessus d'un outil ; avec « back », elle ramène au panneau central
Box {
    id: root
    property bool back: true
    property string label: "PANNEAU"
    readonly property bool aim: back
    signal clicked()

    width: 290
    height: 66
    color: Theme.ink
    border.width: 1
    border.color: Theme.line

    DotText {
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatTime(Time.now, "HH:mm")
        dot: 4
        gap: 1.5
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9

        Sign {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.back
            text: "left"
            color: Theme.vermilion
            font.pixelSize: 11
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: over.containsMouse ? Theme.vermilion : Theme.textColor
        }
    }
    MouseArea {
        id: over
        anchors.fill: parent
        enabled: root.back
        hoverEnabled: root.back
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Brackets {}
}
