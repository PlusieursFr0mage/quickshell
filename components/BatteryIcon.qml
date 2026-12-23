import QtQuick
import QtQuick.Shapes
import qs.config

// Batterie pleine façon Apple : corps et borne d'un seul tracé, jauge de même rayon
Item {
    id: root
    property real level: 0           // 0 à 1
    property int percent: 0
    property bool charging: false
    property color color: "white"
    property color textOnFill: "#1e1e2e"   // chiffres sombres sur la jauge

    // Géométrie : valeurs entières pour des bords nets et réguliers
    readonly property int bodyWidth: 24
    readonly property int bodyHeight: 12
    readonly property int cornerRadius: 3
    readonly property int terminalRadius: 2

    readonly property int fillWidth: level <= 0 ? 0
        : Math.max(cornerRadius * 2, Math.round(bodyWidth * Math.min(1, level)))
    readonly property color trackColor: Qt.rgba(color.r, color.g, color.b, 0.3)
    readonly property int labelX: Math.round((bodyWidth - probe.width) / 2)
    readonly property int labelY: Math.round((bodyHeight - probe.height) / 2)

    // Contour : coins arrondis et borne en demi-cercle
    readonly property string outline:
        `M${cornerRadius},0 H${bodyWidth - cornerRadius} `
        + `A${cornerRadius},${cornerRadius} 0 0 1 ${bodyWidth},${cornerRadius} `
        + `V${bodyHeight / 2 - terminalRadius} `
        + `A${terminalRadius},${terminalRadius} 0 0 1 ${bodyWidth},${bodyHeight / 2 + terminalRadius} `
        + `V${bodyHeight - cornerRadius} `
        + `A${cornerRadius},${cornerRadius} 0 0 1 ${bodyWidth - cornerRadius},${bodyHeight} `
        + `H${cornerRadius} `
        + `A${cornerRadius},${cornerRadius} 0 0 1 0,${bodyHeight - cornerRadius} `
        + `V${cornerRadius} `
        + `A${cornerRadius},${cornerRadius} 0 0 1 ${cornerRadius},0 Z`

    implicitWidth: bodyWidth + terminalRadius
    implicitHeight: bodyHeight

    // Corps + borne : fond translucide uniforme
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.trackColor
            strokeColor: "transparent"

            PathSvg {
                path: root.outline
            }
        }
    }

    // Jauge pleine : même rayon que le corps
    Rectangle {
        id: fill
        width: root.fillWidth
        height: root.bodyHeight
        radius: root.cornerRadius
        antialiasing: true
        color: root.color

        Behavior on width {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }
    }

    // Sert uniquement à mesurer la taille du pourcentage
    BatteryLabel {
        id: probe
        visible: false
        charging: root.charging
        percent: root.percent
    }

    // Pourcentage sombre sur la jauge
    Item {
        width: fill.width
        height: root.bodyHeight
        clip: true

        BatteryLabel {
            x: root.labelX
            y: root.labelY
            tint: root.textOnFill
            charging: root.charging
            percent: root.percent
        }
    }

    // Pourcentage clair sur la partie vide
    Item {
        x: fill.width
        width: root.bodyWidth - fill.width
        height: root.bodyHeight
        clip: true

        BatteryLabel {
            x: root.labelX - fill.width
            y: root.labelY
            tint: "white"
            charging: root.charging
            percent: root.percent
        }
    }
}
