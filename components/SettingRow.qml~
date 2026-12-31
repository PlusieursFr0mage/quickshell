import QtQuick
import qs.config

// Ligne de réglage : kanji, titre, explication, interrupteur
Item {
    id: root
    property string kanji: ""
    property string title: ""
    property string detail: ""
    property bool on: false
    property bool available: true
    property bool line: true
    property bool hasToggle: true
    signal toggled()

    height: 62

    Text {
        id: glyph
        anchors.verticalCenter: parent.verticalCenter
        width: root.kanji === "" ? 0 : 40
        text: root.kanji
        color: root.on ? Theme.vermilion : Theme.mutedColor
        font.family: Theme.kanjiFont
        font.pixelSize: 20
        font.weight: Font.Light
    }

    Column {
        anchors.left: glyph.right
        anchors.right: toggle.left
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.title
            color: root.available ? Theme.textColor : Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            font.weight: Font.Medium
        }
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.detail
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.smallFontSize
        }
    }

    Toggle {
        id: toggle
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: root.hasToggle
        on: root.on
        enabled: root.available
        onClicked: root.toggled()
    }

    Rectangle {
        visible: root.line
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.line
    }
}
