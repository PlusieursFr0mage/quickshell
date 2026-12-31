import QtQuick
import QtQuick.Shapes
import qs.config

// Rectangle aux angles coupés, en haut à gauche et en bas à droite. S'emploie comme un Rectangle
// (color, radius, border) ; avec « cut: false » dans Irezumi.qml, il redevient arrondi
Item {
    id: root

    component Pen: QtObject {
        property real width: 0
        property color color: "transparent"
    }
    property color color: "transparent"
    property real radius: 0
    readonly property Pen border: Pen {}

    readonly property real inset: border.width / 2
    readonly property real corner: Math.max(0, Math.min(radius, width / 2, height / 2) - inset)
    readonly property string outline: {
        const a = inset, r = width - inset, b = height - inset, c = corner
        if (Irezumi.cut)
            return `M${a + c},${a} L${r},${a} L${r},${b - c} L${r - c},${b} L${a},${b} L${a},${a + c} Z`
        const arc = `A${c},${c} 0 0 1 `
        return `M${a + c},${a} L${r - c},${a} ${arc}${r},${a + c} L${r},${b - c} ${arc}${r - c},${b} L${a + c},${b} ${arc}${a},${b - c} L${a},${a + c} ${arc}${a + c},${a} Z`
    }

    Shape {
        anchors.fill: parent
        visible: root.width > 0 && root.height > 0 && (root.color.a > 0 || root.border.width > 0 && root.border.color.a > 0)
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: root.border.width > 0 ? root.border.color : "transparent"
            strokeWidth: root.border.width > 0 ? root.border.width : -1
            joinStyle: ShapePath.MiterJoin

            PathSvg {
                path: root.outline
            }
        }
    }
}
