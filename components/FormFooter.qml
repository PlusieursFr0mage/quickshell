import QtQuick
import qs.config

// Bas de formulaire : message à gauche, Annuler et action principale à droite
Item {
    id: root
    property string text: ""
    property color tone: Theme.mutedColor
    property string action: ""
    property string cancel: "Annuler"
    property bool ready: true
    signal cancelled()
    signal submitted()

    height: 34

    Text {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: buttons.left
        anchors.rightMargin: 16
        wrapMode: Text.WordWrap
        maximumLineCount: 3
        elide: Text.ElideRight
        text: root.text
        color: root.tone
        font.family: Theme.fontFamily
        font.pixelSize: 12
    }
    Row {
        id: buttons
        anchors.right: parent.right
        spacing: 8

        ActionButton {
            text: root.cancel
            onClicked: root.cancelled()
        }
        ActionButton {
            text: root.action
            primary: true
            enabled: root.ready
            onClicked: root.submitted()
        }
    }
}
