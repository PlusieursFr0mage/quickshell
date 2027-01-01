import QtQuick
import qs.config

// Dix-sept petites barres : les dernières mesures, de la plus ancienne à la plus récente
Row {
    id: root
    property var values: []
    property bool down: false
    readonly property real ceiling: Math.max(20, ...values.slice(-17))
    height: 11
    spacing: 4

    Repeater {
        model: 17

        // Chaque place garde sa largeur, même vide : le groupe reste centré
        Item {
            id: slot
            required property int index
            readonly property real value: root.values[root.values.length - 17 + index] || 0
            width: 20
            height: 11

            Rectangle {
                y: root.down ? 0 : 11 - height
                width: parent.width
                height: Math.max(1, Math.round(11 * slot.value / root.ceiling))
                visible: slot.index !== 8       // au milieu passe la liaison
                color: Qt.alpha(Theme.ivory, 0.62)
            }
        }
    }
}
