import QtQuick
import QtQuick.Shapes

// Réseau maillé : trois appareils reliés ; traits pleins quand il est actif
Item {
    id: root
    property bool active: false
    property color color: "white"       // liens
    property color accent: "white"      // appareils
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
            strokeStyle: root.active ? ShapePath.SolidLine : ShapePath.DashLine
            dashPattern: [1.2, 2]
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: "M12 5.5 L5 18 M12 5.5 L19 18 M5 18 L19 18"
            }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.accent

            PathSvg {
                path: "M12 2.4 a3.1 3.1 0 1 0 0 6.2 a3.1 3.1 0 1 0 0 -6.2 Z M5 14.9 a3.1 3.1 0 1 0 0 6.2 a3.1 3.1 0 1 0 0 -6.2 Z M19 14.9 a3.1 3.1 0 1 0 0 6.2 a3.1 3.1 0 1 0 0 -6.2 Z"
            }
        }
    }
}
