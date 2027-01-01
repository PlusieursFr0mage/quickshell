import QtQuick
import qs.config

// Schéma d'une disposition de fenêtres : "scrolling", "dwindle", "master" ou "stacking".
// Les fenêtres glissent d'une disposition à l'autre
Item {
    id: root
    property string mode: ""
    property bool animated: true
    // Fenêtres : [x, y, largeur, hauteur], de 0 à 1 ; la première est la principale.
    // En défilement, les colonnes voisines dépassent de l'écran
    readonly property var tiles: ({
        scrolling: [[0.24, 0, 0.52, 1], [-0.31, 0, 0.52, 1], [0.79, 0, 0.52, 1], [1.34, 0, 0.52, 1]],
        dwindle: [[0, 0, 0.49, 1], [0.51, 0, 0.49, 0.485], [0.51, 0.515, 0.235, 0.485], [0.765, 0.515, 0.235, 0.485]],
        master: [[0, 0, 0.6, 1], [0.62, 0, 0.38, 0.313], [0.62, 0.343, 0.38, 0.313], [0.62, 0.687, 0.38, 0.313]],
        stacking: [[0.4, 0.36, 0.55, 0.6], [0.28, 0.24, 0.55, 0.6], [0.16, 0.12, 0.55, 0.6], [0.04, 0, 0.55, 0.6]]
    })[mode] || []

    clip: true

    component Glide: NumberAnimation {
        duration: 260
        easing.type: Easing.OutCubic
    }

    Repeater {
        model: 4

        Rectangle {
            id: tile
            required property int index
            readonly property var place: root.tiles[index] || [0, 0, 0, 0]
            x: Math.round(place[0] * root.width)
            y: Math.round(place[1] * root.height)
            z: -index
            width: Math.round(place[2] * root.width)
            height: Math.round(place[3] * root.height)
            color: index === 0 ? Qt.tint(Theme.ink, Qt.alpha(Theme.ivory, 0.2)) : Theme.lacquer
            border.width: index === 0 ? 2 : 1
            border.color: index === 0 ? Theme.ivory : Theme.mutedColor

            Behavior on x { enabled: root.animated; Glide {} }
            Behavior on y { enabled: root.animated; Glide {} }
            Behavior on width { enabled: root.animated; Glide {} }
            Behavior on height { enabled: root.animated; Glide {} }

            // Barre de titre
            Rectangle {
                x: 12
                y: 12
                width: Math.max(0, Math.min(56, parent.width - 24))
                height: 4
                color: tile.index === 0 ? Theme.vermilion : Theme.mutedColor
            }
        }
    }
}
