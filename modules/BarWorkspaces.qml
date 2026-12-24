import QtQuick
import qs.config
import qs.services

// Espaces Umbriel, style Ryoku : 8 emplacements fixes en kanji, l'actif sur fond vermillon
Row {
    id: root
    required property string screenName

    readonly property var list: Umbriel.forOutput(screenName)

    spacing: 2

    Repeater {
        model: Theme.barWorkspaceCount

        Rectangle {
            id: slot
            required property int index

            // Bureau n° (index + 1) de cet écran, s'il existe
            readonly property var workspace: root.list.find(w => w.idx === index + 1) || null
            readonly property bool current: workspace !== null && workspace.is_active

            width: Theme.workspaceSize
            height: Theme.workspaceSize
            radius: Theme.workspaceRadius
            color: current ? Theme.workspaceColor : mouse.containsMouse ? Theme.hover : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }

            Text {
                anchors.centerIn: parent
                text: Theme.workspaceGlyphs[slot.index] || String(slot.index + 1)
                color: slot.current ? Theme.accentText : Theme.mutedColor
                opacity: slot.workspace !== null ? 1 : 0.4
                font.family: Theme.kanjiFont
                font.pixelSize: 14
                font.weight: Font.Light
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                enabled: slot.workspace !== null
                cursorShape: Qt.PointingHandCursor
                onClicked: Umbriel.focusWorkspace(root.screenName, slot.index + 1)
            }
        }
    }
}
