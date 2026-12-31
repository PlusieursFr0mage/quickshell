import QtQuick
import qs.config

// Champ de recherche Ryoku : cartouche laqué, kanji 検, filet vermillon quand il a le clavier
Item {
    id: root
    property string text: ""
    property string placeholder: "Rechercher"
    property bool active: false

    signal edited(string value)
    signal moveUp()
    signal moveDown()
    signal submit()
    signal cancel()
    signal pressed()

    onActiveChanged: {
        if (active)
            input.forceActiveFocus()
        else
            input.focus = false
    }

    Cartouche {
        anchors.fill: parent
        padding: 0
        lit: root.active
        hoverFrame: false
    }

    KanjiTag {
        id: tag
        anchors.left: parent.left
        anchors.leftMargin: 11
        anchors.verticalCenter: parent.verticalCenter
        text: "検"
        color: root.active ? Theme.vermilion : Theme.mutedColor
    }

    TextInput {
        id: input
        anchors.left: tag.right
        anchors.leftMargin: 9
        anchors.right: parent.right
        anchors.rightMargin: 11
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        text: root.text
        color: Theme.textColor
        selectionColor: Theme.launcherSelection
        selectedTextColor: Theme.accentText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize

        onTextEdited: root.edited(text)
        onAccepted: root.submit()

        Keys.onPressed: event => {
            const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab
                    || (ctrl && (event.key === Qt.Key_N || event.key === Qt.Key_J))) {
                root.moveDown()
                event.accepted = true
            } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab
                    || (ctrl && (event.key === Qt.Key_P || event.key === Qt.Key_K))) {
                root.moveUp()
                event.accepted = true
            } else if (event.key === Qt.Key_Escape) {
                root.cancel()
                event.accepted = true
            }
        }

        Text {
            visible: input.text === "" && input.preeditText === ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.placeholder
            color: Theme.mutedColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }

    // Un clic sur le champ inactif place le clavier dedans
    MouseArea {
        anchors.fill: parent
        enabled: !root.active
        cursorShape: Qt.IBeamCursor
        onClicked: root.pressed()
    }
}
