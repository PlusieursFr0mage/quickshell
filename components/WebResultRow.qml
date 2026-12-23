import QtQuick
import qs.config

// Ligne « Chercher sur le web », style Ryoku : fond vermillon, kanji 網 (le glyphe du navigateur)
Rectangle {
    id: root
    required property string query

    signal activated()

    height: Theme.launcherRowHeight
    radius: Theme.menuItemRadius
    color: Theme.launcherSelection

    Text {
        id: glyph
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: "網"
        color: Theme.accentText
        font.family: Theme.kanjiFont
        font.pixelSize: 15
    }

    Text {
        anchors.left: glyph.right
        anchors.leftMargin: 10
        anchors.right: kind.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: "Chercher « " + root.query + " » sur " + Theme.searchEngineName
        color: Theme.accentText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Text {
        id: kind
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: "↵"
        color: "#ccffffff"
        font.family: Theme.monoFont
        font.pixelSize: Theme.fontSize
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.activated()
    }
}
