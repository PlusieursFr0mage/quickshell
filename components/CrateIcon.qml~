import QtQuick
import QtQuick.Shapes

// Caisses empilées sur un quai : trois conteneurs
Item {
    id: root
    property color color: "white"       // caisses du bas
    property color accent: "white"      // caisse du haut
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
                path: "M3 12.2 H11 V19 H3 Z M13 12.2 H21 V19 H13 Z M2 21.7 H22"
            }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.accent

            PathSvg {
                path: "M7.6 3 H9.8 V10 H7.6 Z M10.8 3 H13.2 V10 H10.8 Z M14.2 3 H16.4 V10 H14.2 Z"
            }
        }
    }
}
