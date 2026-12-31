import QtQuick
import qs.config

// Champ de texte avec son intitulé au-dessus
Item {
    id: root
    property string title: ""
    property alias text: field.text
    property alias placeholder: field.placeholder
    property alias wrong: field.wrong
    signal accepted()

    height: 56

    Text {
        text: root.title
        color: field.wrong ? Theme.vermilion : Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.smallFontSize
    }
    Field {
        id: field
        anchors.bottom: parent.bottom
        width: parent.width
        height: 34
        input.font.family: Theme.monoFont
        input.font.pixelSize: 12
        onAccepted: root.accepted()
    }
}
