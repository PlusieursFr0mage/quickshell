import QtQuick
import QtQuick.Shapes

// Temps qu'il fait, au trait : clear, partly, cloud, fog, rain, snow, storm
Item {
    id: root
    property string kind: "cloud"
    property bool day: true
    property color color: "white"       // nuage
    property color accent: "white"      // astre, pluie, neige, éclair
    property real size: 24

    readonly property string sun: "M12 7.5 a4.5 4.5 0 1 0 0 9 a4.5 4.5 0 1 0 0 -9 Z M12 2 v2 M12 20 v2 M2 12 h2 M20 12 h2 M4.9 4.9 l1.4 1.4 M17.7 17.7 l1.4 1.4 M4.9 19.1 l1.4 -1.4 M17.7 6.3 l1.4 -1.4"
    readonly property string moon: "M19.5 14.5 A8 8 0 1 1 9.5 4.5 A6.5 6.5 0 0 0 19.5 14.5 Z"
    readonly property string cloud: "M7 18 h10 a3.75 3.75 0 0 0 0.6 -7.45 a5.5 5.5 0 0 0 -10.6 -1 A4.25 4.25 0 0 0 7 18 Z"
    // Nuage remonté, pour laisser la place en dessous
    readonly property string high: "M7 14.5 h10 a3.75 3.75 0 0 0 0.6 -7.45 a5.5 5.5 0 0 0 -10.6 -1 A4.25 4.25 0 0 0 7 14.5 Z"

    readonly property string cloudPath: ({
            partly: "M8.5 19.5 h8.5 a3.25 3.25 0 0 0 0.5 -6.45 a4.75 4.75 0 0 0 -9.1 -0.8 A3.65 3.65 0 0 0 8.5 19.5 Z",
            cloud: cloud, fog: high, rain: high, snow: high, storm: high
        })[kind] || ""
    readonly property string accentPath: ({
            clear: day ? sun : moon,
            partly: day ? "M5.1 12.2 A4 4 0 0 1 11.6 7.7 M8.3 2.5 v1.6 M2 8.8 h1.6 M3.9 4.4 l1.1 1.1 M12.7 4.4 l-1.1 1.1"
                : "M4.9 12 A4.6 4.6 0 0 1 7.6 3.6 A3.8 3.8 0 0 0 12.3 7.6",
            fog: "M5 18 h14 M8 21 h8",
            rain: "M8.5 17.5 l-1.2 3.5 M12.6 17.5 l-1.2 3.5 M16.7 17.5 l-1.2 3.5",
            snow: "M8 18.2 v0.01 M12 18.2 v0.01 M16 18.2 v0.01 M10 21.2 v0.01 M14 21.2 v0.01",
            storm: "M12.8 14.5 l-2.8 4 h4 l-2.6 4"
        })[kind] || ""

    width: size
    height: size

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.cloudPath === "" ? "transparent" : root.color
            strokeWidth: 1.6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.cloudPath
            }
        }
        ShapePath {
            strokeColor: root.accent
            strokeWidth: root.kind === "snow" ? 2.4 : 1.6
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.accentPath
            }
        }
    }
}
