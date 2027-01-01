import QtQuick
import qs.config

// Curseur de volume : glisser, cliquer ou molette. Un trait orange dessous montre le son en direct
Item {
    id: root
    property real value: 0          // 0 à limit
    property real limit: 1
    property real peak: -1          // niveau sonore, -1 : pas de vumètre
    property bool muted: false
    signal moved(real value)
    signal stepped(real delta)

    implicitHeight: 28

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 8
        color: "transparent"

        // Segments
        Row {
            spacing: 2

            Repeater {
                id: segments
                model: Math.max(0, Math.floor((track.width + 2) / 6))

                Rectangle {
                    required property int index
                    readonly property bool lit: (index + 0.5) / segments.count < root.value / root.limit
                    width: 4
                    height: track.height
                    opacity: lit && root.muted ? 0.4 : 1
                    color: !lit ? Theme.line : root.muted ? Theme.mutedColor : root.value > 1.005 ? Viseur.alert : Theme.ivory
                }
            }
        }

        // Repère des 100 %
        Rectangle {
            visible: root.limit > 1
            x: parent.width / root.limit
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 12
            color: Theme.mutedColor
        }
    }

    Rectangle {
        anchors.top: track.bottom
        anchors.topMargin: 4
        visible: root.peak >= 0
        width: Math.max(0, Math.min(1, root.peak)) * parent.width
        height: 2
        color: root.peak > 0.98 ? Viseur.alert : Theme.vermilion

        Behavior on width {
            NumberAnimation {
                duration: 90
            }
        }
    }

    Rectangle {
        x: Math.max(0, Math.min(1, root.value / root.limit)) * (parent.width - width)
        anchors.verticalCenter: parent.verticalCenter
        width: 4
        height: 18
        scale: mouse.pressed ? 1.25 : mouse.containsMouse ? 1.1 : 1
        color: root.muted ? Theme.mutedColor : Theme.vermilion

        Behavior on scale {
            NumberAnimation {
                duration: 120
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function follow(x) {
            root.moved(Math.round(Math.max(0, Math.min(1, (x - 7) / (width - 14))) * root.limit * 100) / 100)
        }
        onPressed: event => follow(event.x)
        onPositionChanged: event => {
            if (pressed)
                follow(event.x)
        }
        onWheel: event => root.stepped(event.angleDelta.y / 120 * 0.04)
    }
}
