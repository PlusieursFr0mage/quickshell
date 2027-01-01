import QtQuick
import qs.config
import qs.services

// Bureaux : une barre par emplacement, d'autant plus haute que le bureau est occupé, puis affiché.
// Clic : y aller, ou ouvrir le panneau si on y est déjà ; clic droit : aperçu
Row {
    id: root
    required property string screenName
    readonly property var list: Umbriel.forOutput(screenName)

    height: 30

    Repeater {
        model: Viseur.workspaces

        Item {
            id: slot
            required property int index
            readonly property var workspace: root.list.find(w => w.idx === index + 1) || null
            readonly property bool current: workspace !== null && workspace.is_active
            readonly property bool busy: Umbriel.windowsOf(workspace).length > 0
            width: 24
            height: 30

            Rectangle {
                x: 4
                width: 16
                height: slot.current ? 16 : mouse.containsMouse ? 12 : slot.busy ? 7 : 3
                color: slot.current ? (Obs.recording ? Viseur.alert : Theme.ivory) : slot.busy ? Qt.alpha(Theme.ivory, 0.5) : Qt.alpha(Theme.ivory, 0.24)

                Behavior on height {
                    NumberAnimation {
                        duration: 240
                        easing.type: Easing.OutBack
                    }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: event => {
                    if (event.button === Qt.RightButton)
                        Hub.toggle("overview", root.screenName)
                    else if (slot.current)
                        Hub.toggle("hub", root.screenName)
                    else {
                        Umbriel.focusWorkspace(root.screenName, slot.index + 1)
                        Hub.clear()
                    }
                }
            }
        }
    }
}
