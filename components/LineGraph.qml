import QtQuick
import qs.config

// Graphique en courbes multi-séries à échelle partagée : le temps s'écoule vers la droite
Canvas {
    id: root

    // [{ values: [...], color: couleur }, ...]
    property var series: []
    property real maxValue: 100
    property var ticks: [0, 50, 100]
    property string unit: "%"
    property int samples: Theme.statsSamples
    property int duration: Theme.statsDuration

    // Mode compact : showAxes: false retire la grille et les échelles
    property bool showAxes: true
    property real lineWidth: 2
    property int marks: 0             // graduations verticales, tous les n pixels (0 : aucune)
    property bool area: true          // false : courbes seules, sans aire dégradée

    readonly property int labelWidth: showAxes ? 40 : 0
    readonly property int labelHeight: showAxes ? 18 : 2
    readonly property int topPadding: showAxes ? 6 : 2

    onSeriesChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);

        const left = labelWidth;
        const top = topPadding;
        const plotW = width - labelWidth;
        const plotH = height - labelHeight - topPadding;
        const step = plotW / (samples - 1);

        const py = val => top + plotH - Math.max(0, Math.min(val, maxValue)) / maxValue * plotH;

        if (showAxes) {
            ctx.font = "11px \"" + Theme.fontFamily + "\"";
            ctx.textBaseline = "middle";
            ctx.lineWidth = 1;

            // Grille et échelle verticale
            ctx.textAlign = "right";
            for (const t of ticks) {
                const y = py(t);
                ctx.strokeStyle = Theme.gridColor;
                ctx.beginPath();
                ctx.moveTo(left, y);
                ctx.lineTo(width, y);
                ctx.stroke();
                ctx.fillStyle = Theme.mutedColor;
                ctx.fillText(t + unit, left - 6, y);
            }

            // Échelle horizontale (temps)
            const labelY = top + plotH + labelHeight / 2 + 2;
            ctx.fillStyle = Theme.mutedColor;
            ctx.textAlign = "left";
            ctx.fillText("-" + duration + " s", left, labelY);
            ctx.textAlign = "center";
            ctx.fillText("-" + (duration / 2) + " s", left + plotW / 2, labelY);
            ctx.textAlign = "right";
            ctx.fillText("0", width, labelY);
        }

        if (marks > 0) {
            ctx.fillStyle = Theme.gridColor;
            for (let x = 0; x < width; x += marks)
                ctx.fillRect(x, 0, 1, height);
        }

        // Séries
        for (const s of series) {
            const v = s.values;
            const n = v.length;
            if (n < 2)
                continue;
            const c = s.color;
            const x0 = left + (samples - n) * step;
            const baseline = top + plotH;

            // Aire sous la courbe
            if (area) {
                const gradient = ctx.createLinearGradient(0, top, 0, baseline);
                gradient.addColorStop(0, Qt.rgba(c.r, c.g, c.b, 0.35));
                gradient.addColorStop(1, Qt.rgba(c.r, c.g, c.b, 0));
                ctx.beginPath();
                ctx.moveTo(x0, baseline);
                for (let i = 0; i < n; i++)
                    ctx.lineTo(x0 + i * step, py(v[i]));
                ctx.lineTo(x0 + (n - 1) * step, baseline);
                ctx.closePath();
                ctx.fillStyle = gradient;
                ctx.fill();
            }

            // Courbe
            ctx.beginPath();
            ctx.moveTo(x0, py(v[0]));
            for (let i = 1; i < n; i++)
                ctx.lineTo(x0 + i * step, py(v[i]));
            ctx.strokeStyle = c;
            ctx.lineWidth = lineWidth;
            ctx.lineJoin = "round";
            ctx.stroke();
        }
    }
}
