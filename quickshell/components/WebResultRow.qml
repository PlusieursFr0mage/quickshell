import QtQuick
import qs.config

// Ligne « Chercher sur Google » : proposée quand aucune application ne correspond
Rectangle {
    id: root
    required property string query

    signal activated()

    height: Theme.launcherRowHeight
    radius: Theme.menuItemRadius
    color: Theme.vermilion

    MagnifierIcon {
        id: loupe
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        size: 13
        color: "white"
    }

    Text {
        anchors.left: loupe.right
        anchors.leftMargin: 13
        anchors.right: kind.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: "Chercher « " + root.query + " » sur " + Theme.searchEngineName
        color: "white"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    Text {
        id: kind
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: "Web"
        color: "#ccffffff"
        font.family: Theme.monoFont
        font.pixelSize: Theme.smallFontSize
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.activated()
    }
}
