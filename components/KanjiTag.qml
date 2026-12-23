import QtQuick
import qs.config

// Petit kanji d'étiquette, à la manière des glyphes du dock Ryoku
Text {
    color: Theme.mutedColor
    font.family: Theme.kanjiFont
    font.pixelSize: Theme.kanjiTagSize
    font.weight: Font.Light
    verticalAlignment: Text.AlignVCenter
}
