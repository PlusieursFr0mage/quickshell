import QtQuick
import QtQuick.Shapes

// Un écran dans un écran : machine virtuelle
Item {
    id: root
    property color color: "white"       // ordinateur
    property color accent: "white"      // machine
    property real size: 24

    width: size
    height: size

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.5
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: "M4 3.5 H20 A1.5 1.5 0 0 1 21.5 5 V16 A1.5 1.5 0 0 1 20 17.5 H4 A1.5 1.5 0 0 1 2.5 16 V5 A1.5 1.5 0 0 1 4 3.5 Z M8 21 H16"
            }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.accent

            PathSvg {
                path: "M10 7.5 H17 A1 1 0 0 1 18 8.5 V13 A1 1 0 0 1 17 14 H10 A1 1 0 0 1 9 13 V8.5 A1 1 0 0 1 10 7.5 Z"
            }
        }
    }
}
