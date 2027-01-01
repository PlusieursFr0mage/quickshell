import QtQuick
import qs.components
import qs.config

// Languette du dock : dépasse à peine du bord quand il est replié
Item {
    id: root
    property bool wide: false
    property bool running: false
    property bool focused: false
    property string label: ""
    readonly property color ink: focused ? Theme.ink : Theme.ivory      // couleur du dessin
    readonly property bool aim: true
    default property alias content: slot.data
    signal clicked()

    width: 46
    height: 42

    Rectangle {
        x: root.wide ? 0 : root.focused ? -30 : root.running ? -35 : -39
        width: 46
        height: 42
        color: root.focused ? Theme.ivory : root.wide ? Theme.ink : Qt.alpha(Theme.ivory, root.running ? 0.55 : 0.24)
        border.width: root.wide && !root.focused ? 1 : 0
        border.color: mouse.containsMouse ? Theme.ivory : Theme.line

        Behavior on x {
            NumberAnimation {
                duration: 260
                easing.type: Easing.OutBack
                easing.overshoot: 1.2
            }
        }
        Item {
            id: slot
            anchors.fill: parent
            opacity: root.wide ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 120
                }
            }
        }
        // Ouverte
        Rectangle {
            visible: root.wide && root.running && !root.focused
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 4
            width: 5
            height: 5
            color: Theme.vermilion
        }
    }
    Box {
        visible: mouse.containsMouse && root.wide
        x: 58
        anchors.verticalCenter: parent.verticalCenter
        width: name.implicitWidth + 18
        height: 28
        color: Theme.ink
        border.width: 1
        border.color: Theme.line

        Text {
            id: name
            anchors.centerIn: parent
            text: root.label
            color: Theme.textColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.wide
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
