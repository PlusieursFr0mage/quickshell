import QtQuick
import qs.config

// Cartouche de la barre : fond laqué, bordure discrète (la nuance du thème juste au-dessus du fond),
// vermillon quand il est actif
CutRect {
    id: root
    default property alias content: inner.data
    property bool lit: false
    property bool pressable: false          // s'éclaircit au survol
    property int padding: 10
    readonly property bool hovered: hover.hovered

    implicitWidth: inner.childrenRect.width + padding * 2
    implicitHeight: Theme.backgroundSize
    radius: Theme.backgroundRadius
    color: pressable && hovered ? Theme.hover : Theme.background
    border.width: 1
    border.color: lit ? Theme.vermilion : Theme.line

    Behavior on border.color {
        ColorAnimation {
            duration: 150
        }
    }

    HoverHandler {
        id: hover
        cursorShape: root.pressable ? Qt.PointingHandCursor : Qt.ArrowCursor
    }

    Item {
        id: inner
        x: root.padding
        width: root.width - root.padding * 2
        height: root.height
    }
}
