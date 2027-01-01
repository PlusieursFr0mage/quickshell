import Quickshell.Services.Pipewire
import QtQuick
import qs.components
import qs.config
import qs.services

// Volume, en bas de l'écran, un instant quand il change
Item {
    id: root
    readonly property var audio: Pipewire.defaultAudioSink?.ready ? Pipewire.defaultAudioSink.audio : null
    readonly property real volume: audio?.volume ?? 0
    readonly property bool muted: audio?.muted ?? false

    visible: BarState.shown
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }
    onVolumeChanged: flash.restart()
    onMutedChanged: flash.restart()

    component Line: Rectangle {
        id: line
        property real level: 0
        property bool upright: true
        property color tone: Theme.ivory
        color: Viseur.rest

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: line.upright ? parent.width : parent.width * Math.min(1, line.level)
            height: line.upright ? parent.height * Math.min(1, line.level) : parent.height
            color: line.tone
        }
    }

    Line {
        id: sound
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        x: parent.width / 4
        width: parent.width / 2
        height: 2
        upright: false
        level: root.volume
        tone: root.muted ? Theme.vermilion : Theme.ivory
        opacity: flash.running && ready.done ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }
        Label {
            anchors.right: parent.right
            anchors.bottom: parent.top
            anchors.bottomMargin: 6
            text: root.muted ? "MUET" : "VOL " + Math.round(root.volume * 100)
        }
    }
    Timer {
        id: flash
        interval: 1500
    }
    // Pas d'annonce du volume au démarrage
    Timer {
        id: ready
        property bool done: false
        running: true
        interval: 3000
        onTriggered: done = true
    }
}
