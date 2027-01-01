import QtQuick
import qs.components
import qs.config
import qs.services

// Panneau central : l'horloge au milieu, ses modules autour. Flèches du clavier : choisir un module ;
// une lettre : ouvrir le lanceur
FocusScope {
    id: root
    required property string screenName
    property real tiltX: 0
    property real tiltY: 0
    readonly property bool launching: Hub.mode === "launcher"

    width: 1312
    height: 850

    readonly property var sides: ({ [Qt.Key_Left]: ["mixer", "notices"], [Qt.Key_Right]: ["notices", "mixer"], [Qt.Key_Up]: ["music", "system"], [Qt.Key_Down]: ["system", "music"] })
    Keys.onPressed: event => {
        const side = sides[event.key]
        if (side) {
            // Revenir sur ses pas ramène à l'horloge
            if (Hub.chosen === side[1])
                Hub.chosen = ""
            else {
                if (!Hub.open.includes(side[0]))
                    Hub.open = Hub.open.concat([side[0]])
                Hub.chosen = side[0]
            }
        } else if (event.text !== "" && event.text >= " " && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            Launcher.focusSearch(root.screenName)
            Launcher.query = event.text.trim()
        } else
            return
        event.accepted = true
    }

    // Liaisons entre l'horloge et les modules, puis de « Système » à « Machine » et « Processus »
    Repeater {
        model: [["mixer", 420, 313, 26, 2], ["notices", 866, 313, 26, 2], ["music", 655, 188, 2, 26], ["system", 655, 414, 2, 26],
            ["machine", 420, 682, 26, 2], ["processes", 866, 682, 26, 2]]

        Rectangle {
            required property var modelData
            readonly property bool low: ["system", "machine", "processes"].includes(modelData[0])
            x: modelData[1]
            y: modelData[2]
            width: modelData[3]
            height: modelData[4]
            visible: Hub.open.includes(low ? "system" : modelData[0]) && !(root.launching && low)
            color: Hub.chosen === modelData[0] ? Theme.vermilion : Qt.alpha(Theme.ivory, 0.6)
        }
    }

    HubMixer {
        name: "mixer"
        y: 104
        height: 420
        fromX: 446
    }
    HubNotices {
        name: "notices"
        x: 892
        y: 104
        height: 420
        fromX: -446
    }
    HubMusic {
        name: "music"
        x: 446
        height: 188
        fromY: 214
    }
    HubSystem {
        name: "system"
        x: 446
        y: 440
        height: 376
        fromY: -176
        shown: Hub.open.includes(name) && !root.launching
        screenName: root.screenName
    }
    HubMachine {
        name: "machine"
        y: 550
        height: 266
        fromX: 446
        fromY: -176
    }
    HubProcesses {
        name: "processes"
        x: 892
        y: 550
        height: 266
        fromX: -446
        fromY: -176
    }
    HubClock {
        x: 446
        y: 214
        z: 5
        screenName: root.screenName
        launching: root.launching
        transform: [
            Rotation {
                origin.x: 210
                origin.y: 100
                axis { x: 1; y: 0; z: 0 }
                angle: root.launching ? 0 : -root.tiltY * 7
            },
            Rotation {
                origin.x: 210
                origin.y: 100
                axis { x: 0; y: 1; z: 0 }
                angle: root.launching ? 0 : root.tiltX * 7
            }
        ]
    }
}
