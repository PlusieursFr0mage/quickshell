pragma Singleton
import Quickshell
import Quickshell.Services.Mpris

// Lecteur multimédia (MPRIS, les mêmes lecteurs que playerctl)
Singleton {
    // Lecteur affiché : celui qui joue, sinon le premier disponible
    readonly property var active: pick(Mpris.players.values)

    readonly property string title: active ? (active.trackTitle || "") : ""
    readonly property string artist: active ? (active.trackArtist || "") : ""
    readonly property string source: active ? (active.identity || "") : ""
    readonly property bool playing: active ? active.isPlaying : false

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
