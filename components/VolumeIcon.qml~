import QtQuick
import QtQuick.Shapes

// Haut-parleur au trait : ondes selon le volume, croix quand le son est coupé
Shape {
    id: root
    property real level: 0
    property bool muted: false
    property color color: "white"

    // Taille imposée : sinon elle suivrait le dessin, plus étroit sans ses ondes
    width: 16
    height: 16
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: 1.5
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin

        PathSvg {
            path: "M1.5 6 h2.5 l3.5 -3.5 v11 l-3.5 -3.5 h-2.5 Z"
                + (root.muted ? " M10.5 6 L14.5 10 M14.5 6 L10.5 10"
                    : (root.level > 0 ? " M10.5 5.5 a3.5 3.5 0 0 1 0 5" : "") + (root.level > 0.5 ? " M12.5 3.5 a6.4 6.4 0 0 1 0 9" : ""))
        }
    }
}
