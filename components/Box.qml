import QtQuick
import qs.config

// Boîte à angles droits, base de tout le style. S'emploie comme un Rectangle (color, border) ;
// « radius » est accepté sans effet
Item {
    id: root
    property alias color: sheet.color
    property alias border: sheet.border
    property real radius: 0

    Rectangle {
        id: sheet
        anchors.fill: parent
        color: "transparent"
        border.width: 0
    }
}
