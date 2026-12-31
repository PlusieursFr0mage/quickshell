import QtQuick
import qs.config

// Pivoine du haut du dock, dessinée aux couleurs du thème : elle change avec lui, sans redémarrage
Canvas {
    id: root
    property color petal: Theme.vermilion
    property color outline: Theme.tint
    property color heart: Theme.ivory

    Behavior on petal { ColorAnimation { duration: 300 } }
    Behavior on heart { ColorAnimation { duration: 300 } }

    width: 34
    height: 34
    onPetalChanged: requestPaint()
    onOutlineChanged: requestPaint()
    onHeartChanged: requestPaint()

    // Couronne de n pétales festonnés ; turn décale d'une fraction de pétale
    function ring(ctx, size, n, turn) {
        for (let i = 0; i < n; i++) {
            const angle = (i + turn) / n * 2 * Math.PI, half = 3.6 / n
            ctx.beginPath()
            ctx.moveTo(50, 50)
            for (let j = -12; j <= 12; j++) {
                const u = j / 12
                const r = size * (1 - 0.3 * Math.pow(Math.abs(u), 3.2) - 0.07 * (1 - Math.abs(Math.cos(u * 4.7))) - 0.09 * Math.exp(-u * u * 90))
                ctx.lineTo(50 + Math.cos(angle + u * half) * r, 50 + Math.sin(angle + u * half) * r)
            }
            ctx.closePath()
            ctx.fill()
            ctx.stroke()
        }
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.scale(width / 100, height / 100)
        ctx.lineWidth = 3.4
        ctx.lineJoin = "round"
        ctx.fillStyle = petal
        ctx.strokeStyle = outline
        ring(ctx, 46, 6, 0)
        ring(ctx, 27.6, 5, 0.5)
        ctx.fillStyle = heart
        for (const p of [[50, 50], [48.2, 51.6], [50.3, 46.6]]) {
            ctx.beginPath()
            ctx.arc(p[0], p[1], 4.6, 0, 2 * Math.PI)
            ctx.fill()
        }
    }
}
