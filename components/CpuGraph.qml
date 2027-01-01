import QtQuick
import qs.config

// Processeur sur la dernière minute, en carrés ; le dernier de chaque colonne en orange
Canvas {
    id: root
    property var values: []
    readonly property real ceiling: Math.max(10, ...values)
    readonly property int rows: 6
    readonly property color bar: Theme.ivory
    readonly property color head: Theme.vermilion
    readonly property color rest: Viseur.rest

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
            const blocks = Math.round(rows * value / ceiling)
            for (let y = 0; y < rows; y++) {
                ctx.fillStyle = y === blocks - 1 ? head : y < blocks ? bar : rest
                ctx.fillRect(i * step, height - (y + 1) * height / rows, step - 1, height / rows - 1)
            }
        }
    }
}
