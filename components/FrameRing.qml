import QtQuick
import QtQuick.Shapes
import qs.config
import qs.services

// Cadre Ryoku : noir plein (extérieur moins intérieur arrondi) et filet ivoire le long du bord intérieur
Shape {
    id: root
    preferredRendererType: Shape.CurveRenderer

    readonly property real l: DockState.width
    readonly property real t: BarState.height
    readonly property real r: width - Theme.rightSize
    readonly property real b: height - Theme.bottomSize
    readonly property real rad: Theme.radius

    readonly property string outer: `M0,0 H${width} V${height} H0 Z`
    readonly property string inner:
        `M${l + rad},${t} H${r - rad} A${rad},${rad} 0 0 1 ${r},${t + rad} `
        + `V${b - rad} A${rad},${rad} 0 0 1 ${r - rad},${b} `
        + `H${l + rad} A${rad},${rad} 0 0 1 ${l},${b - rad} `
        + `V${t + rad} A${rad},${rad} 0 0 1 ${l + rad},${t} Z`

    ShapePath {
        fillColor: Theme.tint
        strokeColor: "transparent"
        fillRule: ShapePath.OddEvenFill

        PathSvg {
            path: root.outer + " " + root.inner
        }
    }

    // Filet du bord intérieur
    ShapePath {
        fillColor: "transparent"
        strokeColor: Theme.frameEdge
        strokeWidth: 1

        PathSvg {
            path: root.inner
        }
    }
}
