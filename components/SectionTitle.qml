import QtQuick
import qs.config

// Titre de section : dessin et nom
Row {
    id: root
    property string sign: ""
    property string text: ""
    property string detail: ""

    spacing: 10

    Sign {
        anchors.verticalCenter: parent.verticalCenter
        text: root.sign
        color: Theme.vermilion
        font.pixelSize: 17
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: Theme.textColor
        font.family: Theme.fontFamily
        font.pixelSize: 14
        font.weight: Font.DemiBold
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.detail
        color: Theme.mutedColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.smallFontSize
    }
}
