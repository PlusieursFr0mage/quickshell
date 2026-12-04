import QtQuick
import QtQuick.Shapes

// Icône lecture (triangle) ou pause (deux barres)
Item {
    id: root
    property bool playing: false
    property color color: "white"

    implicitWidth: 12
    implicitHeight: 12

    Shape {
        anchors.fill: parent
        visible: !root.playing
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"
            startX: 1
            startY: 0
            PathLine {
                x: root.width
                y: root.height / 2
            }
            PathLine {
                x: 1
                y: root.height
            }
            PathLine {
                x: 1
                y: 0
            }
        }
    }

    Row {
        anchors.centerIn: parent
        visible: root.playing
        spacing: 3

        Rectangle {
            width: 3.5
            height: root.height
            radius: 1
            color: root.color
        }
        Rectangle {
            width: 3.5
            height: root.height
            radius: 1
            color: root.color
        }
    }
}
