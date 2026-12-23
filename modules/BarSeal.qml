import QtQuick
import qs.config

// Sceau 力 de Ryoku, au-dessus du dock
Item {
    width: Theme.leftSize
    height: Theme.topSize

    Text {
        anchors.centerIn: parent
        text: "力"
        color: Theme.workspaceColor
        font.family: Theme.kanjiFont
        font.pixelSize: Theme.sealSize
        font.weight: Font.Black
    }
}
