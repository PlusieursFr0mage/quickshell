import QtQuick
import qs.config

// Explication sous un réglage
Text {
    visible: text !== ""
    wrapMode: Text.WordWrap
    color: Theme.mutedColor
    font.family: Theme.fontFamily
    font.pixelSize: Theme.smallFontSize
}
