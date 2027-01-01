import QtQuick
import QtQuick.Shapes
import qs.config

// Texte en matrice de carrés, 5 sur 7. Table de caractères du projet NoesiphOS (MIT, © 2026 noesiph)
Item {
    id: root
    property string text: ""
    property color color: Theme.ivory
    property real dot: 2                // côté d'un carré
    property real gap: 1                // vide entre deux carrés
    property real ghost: 0              // opacité des carrés éteints, 0 : invisibles

    readonly property string clean: text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/’/g, "'").toUpperCase()
    readonly property var paths: {
        const u = dot + gap
        let on = "", off = ""
        for (let n = 0; n < clean.length; n++) {
            const rows = Viseur.glyphs[clean[n]] || Viseur.glyphs[" "]
            for (let y = 0; y < 7; y++) {
                const bits = parseInt(rows.substr(y * 2, 2), 16)
                for (let x = 0; x < 5; x++) {
                    const square = `M${n * 6 * u + x * u},${y * u} h${dot} v${dot} h${-dot} z `
                    if (bits >> (4 - x) & 1)
                        on += square
                    else if (ghost > 0)
                        off += square
                }
            }
        }
        return [on || "M0,0", off || "M0,0"]
    }

    implicitWidth: Math.max(0, clean.length * 6 * (dot + gap) - dot - 2 * gap)
    implicitHeight: 7 * (dot + gap) - gap

    Shape {
        ShapePath {
            fillColor: Qt.alpha(root.color, root.ghost)
            strokeColor: "transparent"
            PathSvg { path: root.paths[1] }
        }
        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"
            PathSvg { path: root.paths[0] }
        }
    }
}
