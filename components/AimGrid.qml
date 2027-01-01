import QtQuick
import qs.config

// Grille de repérage : petites croix, et deux axes au centre
Canvas {
    id: root
    readonly property color ink: Theme.ivory
    onInkChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d"), cx = Math.round(width / 2), cy = Math.round(height / 2), step = 72
        ctx.clearRect(0, 0, width, height)
        ctx.fillStyle = Qt.alpha(ink, 0.24)
        for (let x = cx % step; x < width; x += step)
            for (let y = cy % step; y < height; y += step) {
                ctx.fillRect(x - 3, y, 7, 1)
                ctx.fillRect(x, y - 3, 1, 3)
                ctx.fillRect(x, y + 1, 1, 3)
            }
        ctx.fillStyle = Qt.alpha(ink, 0.09)
        ctx.fillRect(0, cy, width, 1)
        ctx.fillRect(cx, 0, 1, height)
    }
}
