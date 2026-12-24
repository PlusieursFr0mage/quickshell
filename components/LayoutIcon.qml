import QtQuick
import qs.config

// Logo du mode de disposition d'Umbriel : un mini-écran, la fenêtre principale en vermillon
Item {
    id: root
    property string layout: ""     // "scrolling" | "dwindle" | "master" | "stacking"

    // Tuiles de chaque mode : [x, y, largeur, hauteur], la dernière est la principale
    readonly property var shapes: ({
        // Colonnes qui défilent, celles des côtés dépassent de l'écran
        scrolling: [[0, 2, 3, 10], [15, 2, 3, 10], [5, 0, 8, 14]],
        // Chaque fenêtre coupe en deux l'espace restant
        dwindle: [[10, 0, 8, 6], [10, 8, 3, 6], [15, 8, 3, 6], [0, 0, 8, 14]],
        // Une grande fenêtre, les autres empilées à droite
        master: [[12, 0, 6, 4], [12, 5, 6, 4], [12, 10, 6, 4], [0, 0, 10, 14]],
        // Fenêtres libres qui se chevauchent
        stacking: [[0, 0, 12, 9], [5, 4, 13, 10]]
    })
    readonly property var tiles: shapes[layout] || []

    implicitWidth: 18
    implicitHeight: 14

    Repeater {
        model: root.tiles

        Rectangle {
            required property var modelData
            required property int index
            readonly property bool main: index === root.tiles.length - 1
            // Liseré noir pour détacher la fenêtre de devant en mode stacking
            readonly property int edge: main && root.layout === "stacking" ? 1 : 0

            x: modelData[0] - edge
            y: modelData[1] - edge
            width: modelData[2] + edge * 2
            height: modelData[3] + edge * 2
            radius: 1 + edge
            color: main ? Theme.layoutMain : Theme.layoutOther
            border.width: edge
            border.color: Theme.tint
        }
    }
}
