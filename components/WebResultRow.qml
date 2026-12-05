import QtQuick
import qs.config

// Ligne « Rechercher sur le web » : proposée quand aucune application ne correspond
Rectangle {
    id: root
    required property string query

    signal activated()

    height: Theme.launcherRowHeight
    radius: 12
    color: Theme.launcherSelection

    Rectangle {
        id: badge
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        radius: 8
        color: "#33ffffff"

        MagnifierIcon {
            anchors.centerIn: parent
            size: 16
            color: "white"
        }
    }

    Text {
        anchors.left: badge.right
        anchors.leftMargin: 12
        anchors.right: kind.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        text: "Rechercher « " + root.query + " » sur " + Theme.searchEngineName
        color: "white"
        font.family: Theme.fontFamily
        font.pixelSize: 15
        font.weight: Font.Medium
    }

    Text {
        id: kind
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "Web"
        color: "#ccffffff"
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.activated()
    }
}
