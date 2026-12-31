import QtQuick
import qs.config

// Processeur sur la dernière minute, en barres ; segmentées avec la touche sci-fi
Canvas {
    id: root
    property var values: []
    readonly property real ceiling: Math.max(10, ...values)
    readonly property color bar: Irezumi.indigo
    readonly property color rest: Theme.line

    height: 40
    onValuesChanged: requestPaint()
    onWidthChanged: requestPaint()
    onBarChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        const step = (width + 1) / 60
        for (let i = 0; i < 60; i++) {
            const value = values[i - 60 + values.length] || 0
            const tall = Math.max(1, height * value / ceiling)
            ctx.fillStyle = value > 0 ? bar : rest
            if (!Irezumi.cut || tall < 3)
                ctx.fillRect(i * step, height - tall, step - 1, tall)
            else
                for (let y = 0; y < tall - 1; y += 4)
                    ctx.fillRect(i * step, height - y - Math.min(3, tall - y), step - 1, Math.min(3, tall - y))
        }
    }
}
