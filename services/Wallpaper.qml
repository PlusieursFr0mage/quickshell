pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Image de fond de chaque écran, telle que choisie avec Kabegami ou Irogami (awww la retient).
// Ils préviennent à chaque changement : qs ipc call wallpaper display
Singleton {
    id: root
    readonly property bool shown: Look.wallpaper
    property int tries: 0

    // Image d'un écran ; à défaut, celle d'un autre
    function of(screenName) {
        return Look.images[screenName] || Object.values(Look.images)[0] || ""
    }
    function refresh() {
        tries = 0
        if (!query.running)
            query.running = true
    }

    // Une image vient d'être choisie : l'afficher
    function display() {
        Look.wallpaper = true
        refresh()
        // awww peut mettre un instant à l'enregistrer
        again.restart()
    }

    Component.onCompleted: refresh()
    onShownChanged: if (shown) refresh()

    Process {
        id: query
        command: ["sh", "-c", "awww query --json 2>/dev/null"]
        stdout: StdioCollector {
            // { "espace de noms": [{ name: "eDP-1", displaying: { image: "/chemin" } }] }
            onStreamFinished: {
                const next = {}
                try {
                    for (const list of Object.values(JSON.parse(text)))
                        for (const o of list)
                            if (o.displaying && o.displaying.image)
                                next[o.name] = o.displaying.image
                } catch (e) {
                    // awww n'est pas encore lancé : la dernière image connue reste affichée
                }
                if (Object.keys(next).length > 0) {
                    if (JSON.stringify(next) !== JSON.stringify(Look.images))
                        Look.images = next
                } else if (root.tries++ < 5) {
                    again.restart()
                }
            }
        }
    }
    Timer {
        id: again
        interval: 2000
        onTriggered: query.running = true
    }

    IpcHandler {
        target: "wallpaper"

        function display(): void {
            root.display()
        }
        function toggle(): void {
            Look.toggleWallpaper()
        }
    }
}
