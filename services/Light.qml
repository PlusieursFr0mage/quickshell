pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Luminosité de l'écran, avec brightnessctl ; available : false s'il manque.
// Panneau ouvert, la valeur est relue en continu : touches du clavier et autres programmes compris
Singleton {
    id: root
    property bool available: false
    property real level: 0          // 0 à 1
    property string device: ""
    property int maximum: 1
    property int wanted: -1         // dernier réglage demandé, en %, pas encore envoyé

    function refresh() {
        if (!read.running)
            read.running = true
    }
    // Jamais tout à fait noir
    function set(value) {
        level = Math.max(0.01, Math.min(1, value))
        wanted = Math.round(level * 100)
        settle.restart()
        send()
    }
    // Un seul réglage à la fois : le dernier demandé est toujours le dernier appliqué
    function send() {
        if (write.running || wanted < 0)
            return
        write.command = ["brightnessctl", "-q", "-d", device, "set", wanted + "%"]
        wanted = -1
        write.running = true
    }

    Process {
        id: write
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") console.warn("brightnessctl : " + text.trim())
        }
        onExited: Qt.callLater(root.send)
    }
    Process {
        id: read
        running: true
        command: ["sh", "-c", "command -v brightnessctl >/dev/null || exit; brightnessctl -m -c backlight 2>/dev/null | grep -m1 , && exit; "
            // brightnessctl ne répond pas : valeur lue directement
            + "for d in /sys/class/backlight/*; do [ -r \"$d/brightness\" ] && echo \"${d##*/},backlight,$(cat \"$d/brightness\"),0%,$(cat \"$d/max_brightness\")\" && break; done"]
        stdout: StdioCollector {
            // appareil,classe,valeur,pourcentage%,maximum
            onStreamFinished: {
                const part = text.trim().split("\n")[0].split(",")
                root.available = part.length >= 5
                if (!root.available)
                    return
                root.maximum = Number(part[4])
                root.device = part[0]
                if (!settle.running && !write.running)
                    root.level = Number(part[2]) / root.maximum
            }
        }
    }

    // Pendant un glissement, la valeur relue serait en retard sur le curseur
    Timer {
        id: settle
        interval: 500
    }
    Timer {
        interval: 200
        repeat: true
        running: root.available && Hub.mode === "hub"
        onTriggered: file.reload()
    }
    FileView {
        id: file
        path: root.device !== "" ? "/sys/class/backlight/" + root.device + "/brightness" : ""
        printErrors: false
        onLoaded: {
            const value = parseInt(text())
            if (!isNaN(value) && !settle.running && !write.running)
                root.level = value / root.maximum
        }
    }
}
