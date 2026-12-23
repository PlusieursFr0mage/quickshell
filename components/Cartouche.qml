import QtQuick
import qs.config

// Cartouche Ryoku : fond laqué, filet ivoire au survol seulement, filet vermillon quand il est actif
Rectangle {
    id: root
    default property alias content: inner.data
    property bool lit: false
    property int padding: 10
    property bool hoverFrame: true          // false : jamais de filet au survol
    readonly property bool hovered: hover.hovered

    implicitWidth: inner.childrenRect.width + padding * 2
    implicitHeight: Theme.backgroundSize
    radius: Theme.backgroundRadius
    color: Theme.background
    border.width: 1
    border.color: lit ? Theme.vermilion
        : hovered && hoverFrame ? Theme.glassBorder
        : "transparent"

    Behavior on border.color {
        ColorAnimation {
            duration: 150
        }
    }

    HoverHandler {
        id: hover
    }

    Item {
        id: inner
        x: root.padding
        width: root.width - root.padding * 2
        height: root.height
    }
}
