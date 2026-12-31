import QtQuick
import QtQuick.Shapes

// Rune Bluetooth au trait
Item {
    id: root
    property color color: "white"

    implicitWidth: 10
    implicitHeight: 16

    Shape {
        anchors.centerIn: parent
        width: 8
        height: 14
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathPolyline {
                path: [Qt.point(0.5, 3.75), Qt.point(7.5, 10.25), Qt.point(4, 13.5), Qt.point(4, 0.5), Qt.point(7.5, 3.75), Qt.point(0.5, 10.25)]
            }
        }
    }
}
