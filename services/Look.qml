pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Réglages gardés d'une session à l'autre, et passage du sombre au clair
Singleton {
    id: root
    property alias wallpaper: saved.wallpaper       // image de Kabegami au lieu du gris uni
    property alias quiet: saved.quiet               // pas d'avis à l'écran
    property alias images: saved.images             // dernière image connue de chaque écran
    property alias battery: saved.battery           // trait de batterie : "reglette" ou "cadre"
    property bool awake: false                      // empêche la mise en veille
    readonly property bool light: Theme.ivory.hslLightness < 0.5

    // Les repères des bureaux se placent sous le trait de batterie
    readonly property int marksTop: !Battery.available ? 0 : battery === "cadre" ? Viseur.batteryLine + 3 : 13

    // Couleurs tirées de l'image affichée ; sur le gris uni, ou si Irogami ne suit pas le fond
    // d'écran, celles du style
    function colors(image, wantLight) {
        Quickshell.execDetached(["sh", "-c",
            'i=$HOME/.local/bin/irogami; if [ -n "$1" ] && ! grep -qs \'"follow": *false\' "${XDG_CONFIG_HOME:-$HOME/.config}/irogami/settings.json"; '
            + 'then IROGAMI_MODE=$2 exec "$i" follow "$1"; else exec "$i" apply "$3"; fi',
            "sh", image, wantLight ? "light" : "dark", wantLight ? "Viseur clair" : "Viseur"])
    }
    function toggleLight() {
        colors(wallpaper ? Object.values(images)[0] || "" : "", !light)
    }
    // De l'image au gris uni, et retour ; les couleurs suivent
    function toggleWallpaper() {
        wallpaper = !wallpaper
        colors(wallpaper ? Object.values(images)[0] || "" : "", light)
    }

    // qs ipc call batterie toggle : passe d'un style à l'autre
    IpcHandler {
        target: "batterie"

        function toggle(): void {
            root.battery = root.battery === "cadre" ? "reglette" : "cadre"
        }
    }

    FileView {
        path: Quickshell.statePath("viseur.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: saved
            property bool wallpaper: false
            property bool quiet: false
            property string battery: "reglette"
            property var images: ({})
        }
    }
}
