pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

Singleton {
    id: root

    // Valeurs actuelles, en %
    property real cpu: 0
    property real ram: 0

    // Historiques, du plus ancien au plus récent
    property var cpuHistory: []
    property var ramHistory: []

    property real prevTotal: 0
    property real prevIdle: 0

    function push(history, value) {
        const next = history.concat([value])
        return next.length > Theme.statsSamples
            ? next.slice(next.length - Theme.statsSamples)
            : next
    }

    function update() {
        // CPU : part de temps non inactif entre deux mesures de /proc/stat
        statFile.reload()
        const f = statFile.text().split("\n", 1)[0].trim().split(/\s+/).slice(1).map(Number)
        const idle = f[3] + f[4]
        const total = f.slice(0, 8).reduce((a, b) => a + b, 0)
        if (prevTotal > 0 && total > prevTotal)
            cpu = 100 * (1 - (idle - prevIdle) / (total - prevTotal))
        prevTotal = total
        prevIdle = idle

        // RAM : mémoire utilisée = total - disponible
        memFile.reload()
        const m = memFile.text()
        const memTotal = Number(/MemTotal:\s+(\d+)/.exec(m)[1])
        const memAvailable = Number(/MemAvailable:\s+(\d+)/.exec(m)[1])
        ram = 100 * (1 - memAvailable / memTotal)

        cpuHistory = push(cpuHistory, cpu)
        ramHistory = push(ramHistory, ram)
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        blockLoading: true
    }
    FileView {
        id: memFile
        path: "/proc/meminfo"
        blockLoading: true
    }

    Timer {
        interval: Theme.statsInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.update()
    }
}
