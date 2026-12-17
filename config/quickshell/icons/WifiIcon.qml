// macOS Wi-Fi fan: filled wedge + two arcs; unlit bars at low alpha.
import QtQuick

Canvas {
    id: c
    property int bars: 3            // 0..3 lit, -1 = off
    property color color: "white"
    implicitWidth: 17
    implicitHeight: 13
    onBarsChanged: requestPaint()
    onColorChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const cx = width / 2, cy = height - 0.6;
        const a0 = -Math.PI * 0.75, a1 = -Math.PI * 0.25;
        const lit = i => c.bars < 0 ? 0.28 : (i < c.bars ? 1 : 0.28);
        // wedge
        ctx.globalAlpha = lit(0);
        ctx.fillStyle = c.color;
        ctx.beginPath();
        ctx.moveTo(cx, cy);
        ctx.arc(cx, cy, 4.6, a0, a1, false);
        ctx.closePath();
        ctx.fill();
        // arcs
        ctx.lineCap = "round";
        ctx.lineWidth = 2.1;
        ctx.strokeStyle = c.color;
        [8.0, 11.4].forEach((r, i) => {
            ctx.globalAlpha = lit(i + 1);
            ctx.beginPath();
            ctx.arc(cx, cy, r, a0 + 0.06, a1 - 0.06, false);
            ctx.stroke();
        });
    }
}
