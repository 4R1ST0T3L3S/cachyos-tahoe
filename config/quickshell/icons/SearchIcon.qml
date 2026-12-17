// macOS magnifying glass.
import QtQuick

Canvas {
    implicitWidth: 14
    implicitHeight: 14
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.strokeStyle = "white";
        ctx.lineCap = "round";
        ctx.lineWidth = 1.7;
        ctx.beginPath();
        ctx.arc(5.8, 5.8, 4.7, 0, Math.PI * 2);
        ctx.stroke();
        ctx.lineWidth = 2.1;
        ctx.beginPath();
        ctx.moveTo(9.4, 9.4);
        ctx.lineTo(12.8, 12.8);
        ctx.stroke();
    }
}
