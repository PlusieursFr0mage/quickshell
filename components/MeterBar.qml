import QtQuick
import qs.config

// Jauge d'une ligne : étiquette, barre en deux parts, valeur
Item {
    id: root
    property string label: ""
    property string value: ""
    property real first: 0              // part pleine, de 0 à 1
    property real second: 0             // part ajoutée à la suite
    property color secondColor: Theme.vermilion
    property real labelWidth: 24
    property real valueWidth: 44

    implicitHeight: 16

    Text {
        id: name
        anchors.verticalCenter: parent.verticalCenter
        width: root.labelWidth
        text: root.label
        color: Theme.mutedColor
        font.family: Viseur.labelFont
        font.pixelSize: 12
    }
    Rectangle {
        id: track
        anchors.left: name.right
        anchors.right: amount.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        height: 8
        color: Viseur.rest

        Rectangle {
            id: solid
            width: Math.round(track.width * Math.max(0, Math.min(1, root.first)))
            height: parent.height
            color: Theme.ivory
        }
        Rectangle {
            x: solid.width
            width: Math.min(track.width - x, Math.round(track.width * Math.max(0, root.second)))
            height: parent.height
            color: root.secondColor
        }
    }
    Text {
        id: amount
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: root.valueWidth
        horizontalAlignment: Text.AlignRight
        text: root.value
        color: Theme.textColor
        font.family: Viseur.labelFont
        font.pixelSize: 12
    }
}
