pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Nombre de conteneurs actifs, pour le bouton du dock ; -1 si Docker est arrêté.
// On n'interroge Docker que s'il tourne déjà : sinon, la question suffirait à le démarrer
Singleton {
    id: root
    property int running: -1

    Process {
        id: reader
        command: ["sh", "-c", "pgrep -x dockerd >/dev/null && ids=$(timeout 5 docker ps -q 2>/dev/null) && printf '%s' \"$ids\" | grep -c . || true"]
        stdout: StdioCollector {
            onStreamFinished: root.running = text.trim() === "" ? -1 : Number(text)
        }
    }
    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: reader.running = true
    }
}
