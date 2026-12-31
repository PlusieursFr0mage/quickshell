import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.components
import qs.config

// Volume de la sortie par défaut. Molette : volume ; clic : ouvre (ou ferme) Neiro ; clic droit : coupe le son
Cartouche {
    id: root
    readonly property var audio: Pipewire.defaultAudioSink?.ready ? Pipewire.defaultAudioSink.audio : null
    readonly property bool muted: audio?.muted ?? false

    visible: audio !== null
    pressable: true

    // PipeWire ne donne le volume que des éléments suivis
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        VolumeIcon {
            anchors.verticalCenter: parent.verticalCenter
            level: root.audio?.volume ?? 0
            muted: root.muted
            color: root.muted ? Theme.vermilion : Theme.mutedColor
        }
        // Largeur fixe, celle de « 100 % » : le widget ne bouge pas quand le volume change
        TextMetrics {
            id: widest
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
            text: "100 %"
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.ceil(widest.advanceWidth)
            horizontalAlignment: Text.AlignRight
            text: root.muted ? "muet" : Math.round((root.audio?.volume ?? 0) * 100) + " %"
            color: Theme.mutedColor
            font.family: Theme.monoFont
            font.pixelSize: Theme.smallFontSize
        }
    }

    TapHandler {
        margin: root.padding
        onTapped: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/neiro"])
    }
    TapHandler {
        margin: root.padding
        acceptedButtons: Qt.RightButton
        onTapped: root.audio.muted = !root.audio.muted
    }
    WheelHandler {
        margin: root.padding
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            // 4 % par cran de molette ; proportionnel au geste sur un pavé tactile
            const volume = root.audio.volume
            root.audio.volume = Math.max(0, Math.min(Math.max(1, volume), volume + event.angleDelta.y / 120 * 0.04))
        }
    }
}
