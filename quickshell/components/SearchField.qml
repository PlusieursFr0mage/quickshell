import QtQuick
import qs.config

// Champ de recherche de la barre : trait ivoire, vermillon quand il a le clavier
Item {
    id: root
    property string text: ""
    property string placeholder: "Rechercher (Mod+Espace)"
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

    Rectangle {
        anchors.fill: parent
        radius: Theme.barSearchRadius
        color: "transparent"
        border.width: 1
        border.color: root.active ? Theme.vermilion : Theme.line
    }

    MagnifierIcon {
        id: loupe
        anchors.left: parent.left
        anchors.leftMargin: 11
        anchors.verticalCenter: parent.verticalCenter
        size: 12
        color: Theme.muted
    }

    TextInput {
        id: input
        anchors.left: loupe.right
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        text: root.text
        color: Theme.ivory
        selectionColor: Theme.vermilion
        selectedTextColor: "white"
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
            color: Theme.muted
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
