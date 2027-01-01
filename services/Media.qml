pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    // Lecteur affiché : celui qui joue, sinon le premier disponible
    readonly property var active: pick(Mpris.players.values)

    readonly property string title: active ? active.trackTitle : ""
    readonly property string artist: active ? active.trackArtist : ""
    readonly property string source: active ? active.identity : ""
    readonly property bool playing: active ? active.isPlaying : false

    readonly property real length: active && active.lengthSupported ? active.length : 0
    property real position: 0           // en secondes, relue chaque seconde pendant la lecture

    onActiveChanged: refresh()
    onTitleChanged: refresh()
    function refresh() {
        position = active && active.positionSupported ? active.position : 0
    }
    function next() {
        if (active && active.canGoNext)
            active.next()
    }
    function previous() {
        if (active && active.canGoPrevious)
            active.previous()
    }
    function seek(to) {
        if (active && active.canSeek && length > 0) {
            active.position = to
            position = to
        }
    }
    Timer {
        interval: 1000
        running: playing
        repeat: true
        onTriggered: refresh()
    }

    function pick(list) {
        for (let i = 0; i < list.length; i++) {
            if (list[i].isPlaying)
                return list[i]
        }
        return list.length > 0 ? list[0] : null
    }

    function togglePlaying() {
        if (active && active.canTogglePlaying)
            active.togglePlaying()
    }
}
