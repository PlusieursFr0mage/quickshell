import QtQuick
import QtQuick.Shapes
import qs.config
import qs.services

// Cadre : noir plein et bordure en double filet le long du bord intérieur.
// Le panneau du dock est une avancée du cadre, dans l'angle bas gauche : même tracé, donc aucun raccord visible
Shape {
    id: root
    preferredRendererType: Shape.CurveRenderer

    readonly property real l: DockState.width
    readonly property real t: BarState.height
    readonly property real r: width - Theme.rightSize
    readonly property real b: height - Theme.bottomSize
    readonly property real rad: Theme.radius

    // Avancée dans l'angle bas gauche (0 : aucune)
    property real bayWidth: 0
    property real bayHeight: 0
    readonly property real bay: Math.max(0, bayWidth)
    // Les angles grandissent avec elle, pour naître du bord sans saut
    readonly property real soft: Math.min(rad, bay / 2)

    // Un angle : coupe droite ou arrondi (turn : 1 vers la droite, 0 vers la gauche)
    function corner(size, turn, x, y) {
        return (Irezumi.cut ? "L" : `A${size},${size} 0 0 ${turn} `) + `${x},${y} `
    }
    // Contour du bord intérieur, décalé de d pixels dans le noir.
    // barsOnly : sans les bords fins de droite et du bas
    function contour(d, barsOnly) {
        const grow = Irezumi.cut ? d * 0.586 : d
        const R = rad + grow, S = soft + grow, s = Math.max(0, soft - grow)
        const L = l - d, T = t - d, E = r + d, B = b + d, X = l + bay - d, Y = b - bayHeight + d
        const step = bay < 1 ? "" : `V${Y + s} ` + corner(s, 0, X - s, Y) + `H${L + S} ` + corner(S, 1, L, Y - S)
        const start = barsOnly ? `M${r - rad},${T} H${L + R} ` + corner(R, 0, L, T + R)
            : `M${L + R},${T} H${E - R} ` + corner(R, 1, E, T + R) + `V${B - R} ` + corner(R, 1, E - R, B)
                + `H${X + R} ` + corner(R, 1, X, B - R)
        if (!barsOnly)
            return start + step + `V${T + R} ` + corner(R, 1, L + R, T) + "Z"
        // Même chemin, parcouru dans l'autre sens
        return start + (bay < 1 ? "" : `V${Y - S} ` + corner(S, 0, L + S, Y) + `H${X - s} ` + corner(s, 1, X, Y + s)) + `V${b - rad}`
    }

    readonly property string inner: contour(0, false)

    ShapePath {
        fillColor: Theme.tint
        strokeColor: "transparent"
        fillRule: ShapePath.OddEvenFill

        PathSvg {
            path: `M0,0 H${root.width} V${root.height} H0 Z ` + root.inner
        }
    }

    // Trait net, sur le bord
    ShapePath {
        fillColor: "transparent"
        strokeColor: Irezumi.border ? Irezumi.borderColor : Theme.frameEdge
        strokeWidth: Irezumi.border ? 2 : 1

        PathSvg {
            path: root.contour(Irezumi.border ? 1 : 0, false)
        }
    }

    // Filet fin, dans le noir de la barre, du dock et du panneau
    ShapePath {
        fillColor: "transparent"
        strokeColor: Irezumi.border ? Irezumi.borderFine : "transparent"
        strokeWidth: 1

        PathSvg {
            path: root.contour(4.5, true)
        }
    }
}
