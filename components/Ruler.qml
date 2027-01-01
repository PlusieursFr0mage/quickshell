import QtQuick
import qs.config

// Règle graduée : un trait par élément tant qu'il y a la place, l'élément choisi en couleur
Item {
    id: root
    property int count: 0
    property int current: 0
    readonly property int marks: Math.max(0, Math.min(count, Math.floor(width / 6)))

    height: 8

    Repeater {
        model: root.marks

        Rectangle {
            required property int index
            x: Math.round((root.width - 1) * index / Math.max(1, root.marks - 1))
            anchors.bottom: parent.bottom
            width: 1
            height: index % 5 === 0 ? 7 : 4
            color: Theme.ash
            opacity: 0.7
        }
    }
    Rectangle {
        x: Math.round((root.width - width) * root.current / Math.max(1, root.count - 1))
        anchors.bottom: parent.bottom
        width: 2
        height: 8
        color: Theme.vermilion

        Behavior on x {
            NumberAnimation {
                duration: 320
                easing.type: Easing.OutCubic
            }
        }
    }
}
