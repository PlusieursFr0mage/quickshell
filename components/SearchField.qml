import QtQuick
import qs.config

// Champ de recherche compact en forme de pilule (pour la barre)
Item {
    id: root
    property string text: ""
    property string placeholder: "Search"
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
        width: parent.width
        height: Theme.backgroundSize
        anchors.verticalCenter: parent.verticalCenter
        radius: Theme.backgroundRadius
        color: root.active ? "#00000000" : Theme.background
    }

    MagnifierIcon {
        id: loupe
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        size: 13
        color: Theme.mutedColor
    }

    TextInput {
        id: input
        anchors.left: loupe.right
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        text: root.text
        color: Theme.textColor
        selectionColor: Theme.launcherSelection
        font.family: Theme.fontFamily
        font.pixelSize: 13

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
            font.pixelSize: 13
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
