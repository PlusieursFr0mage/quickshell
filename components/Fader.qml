import QtQuick
import qs.config

// Curseur vertical en vingt-deux blocs : glisser, cliquer ou molette. Les blocs clairs suivent le son
Item {
    id: root
    property real value: 0              // 0 à 1
    property real peak: 0               // niveau sonore
    property string label: ""
    property bool muted: false
    property bool lit: false
    readonly property int rows: 22
    readonly property int head: Math.max(1, Math.round(Math.min(1, value) * rows))
    readonly property bool aim: true
    signal moved(real value)
    signal touched()
    signal toggled()                    // clic sur le pourcentage : muet

    width: 68
    height: 292

    Column {
        id: blocks
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 3

        Repeater {
            model: root.rows

            Rectangle {
                required property int index
                readonly property int level: root.rows - index
                anchors.horizontalCenter: parent.horizontalCenter
                width: level === root.head ? 46 : 30
                height: 8
                color: level === root.head ? (root.lit ? Theme.vermilion : root.muted ? Viseur.half : Theme.ivory)
                    : level < root.head ? Qt.alpha(Theme.ivory, root.muted ? 0.2 : level <= root.peak * root.rows ? 0.88 : 0.42) : Viseur.rest
            }
        }
    }
    MouseArea {
        anchors.fill: blocks
        anchors.leftMargin: -11
        anchors.rightMargin: -11
        preventStealing: true
        cursorShape: Qt.SizeVerCursor
        function follow(y) {
            root.moved(Math.max(0, Math.min(1, Math.round((1 - y / height) * 50) / 50)))
        }
        onPressed: event => {
            root.touched()
            follow(event.y)
        }
        onPositionChanged: event => follow(event.y)
        onWheel: event => {
            root.touched()
            root.moved(Math.max(0, Math.min(1, root.value + event.angleDelta.y / 120 * 0.04)))
        }
    }
    Label {
        id: percent
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: blocks.bottom
        anchors.topMargin: 7
        text: root.muted ? "MUET" : Math.round(root.value * 100)
        color: root.lit ? Theme.vermilion : Theme.textColor

        MouseArea {
            anchors.fill: parent
            anchors.margins: -5
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: percent.bottom
        anchors.topMargin: 2
        width: Math.min(implicitWidth, 72)
        elide: Text.ElideRight
        text: root.label
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }
}
