import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Shapes
import qs.config
import qs.services

// Graduations des bords fins. En bas, la journée : un trait par quart d'heure, l'heure actuelle en couleur.
// À droite, le volume : un trait par 2 %
Shape {
    id: root
    readonly property var audio: Pipewire.defaultAudioSink?.ready ? Pipewire.defaultAudioSink.audio : null
    readonly property int quarter: Time.now.getHours() * 4 + Math.floor(Time.now.getMinutes() / 15)
    readonly property int level: !audio || audio.muted ? -1 : Math.round(Math.min(1, audio.volume) * 50)

    visible: Irezumi.rules

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // state : 0 à venir, 1 passé, 2 maintenant
    function ticks(state) {
        const kind = (i, now) => i === now ? 2 : i < now ? 1 : 0
        const x0 = 84, x1 = width - 34, y0 = height - 34, y1 = 70
        let d = "M-9,-9"
        for (let i = 0; i <= 96; i++)
            if (kind(i, quarter) === state)
                d += ` M${Math.round(x0 + (x1 - x0) * i / 96) + 0.5},${height} v${-(state === 2 ? 6 : i % 24 === 0 ? 5 : i % 4 === 0 ? 3 : 2)}`
        for (let i = 0; i <= 50; i++)
            if (kind(i, level) === state)
                d += ` M${width},${Math.round(y0 + (y1 - y0) * i / 50) + 0.5} h${-(state === 2 ? 6 : i % 25 === 0 ? 5 : i % 5 === 0 ? 3 : 2)}`
        return d
    }

    ShapePath {
        fillColor: "transparent"
        strokeColor: Qt.lighter(Theme.line, 1.6)
        strokeWidth: 1
        PathSvg { path: root.ticks(0) }
    }
    ShapePath {
        fillColor: "transparent"
        strokeColor: Irezumi.indigo
        strokeWidth: 1
        PathSvg { path: root.ticks(1) }
    }
    ShapePath {
        fillColor: "transparent"
        strokeColor: Theme.vermilion
        strokeWidth: 2
        PathSvg { path: root.ticks(2) }
    }
}
