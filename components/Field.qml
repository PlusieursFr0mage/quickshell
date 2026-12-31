import QtQuick
import qs.config

// Champ de texte à filet
CutRect {
    id: root
    property alias text: input.text
    property alias input: input
    property string placeholder: ""
    property bool wrong: false       // valeur invalide
    signal accepted()

    implicitHeight: 36
    radius: 9
    color: "transparent"
    border.width: 1
    border.color: wrong ? Theme.vermilion : input.activeFocus ? Theme.vermilion : Theme.line

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        selectByMouse: true
        activeFocusOnTab: true
        color: Theme.textColor
        selectionColor: Theme.vermilion
        selectedTextColor: Theme.accentText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        // Entrée s'arrête ici : elle ne doit pas aussi agir sur l'appareil sélectionné
        Keys.onReturnPressed: root.accepted()
        Keys.onEnterPressed: root.accepted()
    }

    Text {
        anchors.fill: input
        verticalAlignment: input.verticalAlignment
        horizontalAlignment: input.horizontalAlignment
        visible: input.text === "" && !input.activeFocus
        text: root.placeholder
        color: Theme.mutedColor
        font: input.font
    }
}
