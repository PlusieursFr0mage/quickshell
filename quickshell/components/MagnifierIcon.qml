import QtQuick

// Loupe dessinée, à n'importe quelle taille
Item {
    id: root
    property real size: 20
    property color color: "white"

    readonly property real diameter: size * 0.7
    readonly property real stroke: Math.max(1.5, size * 0.11)
    readonly property real handleLength: size * 0.42
    readonly property real handleCenter: diameter / 2 * 1.7071 + handleLength * 0.35355

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        width: root.diameter
        height: root.diameter
        radius: root.diameter / 2
        color: "transparent"
        border.width: root.stroke
        border.color: root.color
    }
    Rectangle {
        x: root.handleCenter - width / 2
        y: root.handleCenter - height / 2
        width: root.handleLength
        height: root.stroke
        radius: root.stroke / 2
        rotation: 45
        color: root.color
    }
}
