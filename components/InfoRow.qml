import QtQuick
import qs.config

// Renseignement technique : intitulé à gauche, valeur à droite. Masqué s'il est vide
Item {
    id: root
    property string title: ""
    property string value: ""

    visible: value !== ""
    height: 20

    Text {
        id: label
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.smallFontSize
    }
    Text {
        anchors.left: label.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: root.value
        color: Theme.textColor
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
    }
}
