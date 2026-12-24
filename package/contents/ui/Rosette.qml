import QtQuick
import "code/Khatam.js" as Khatam

// A zellij rosette: eight petals around a star. Petals fill in turn.
Canvas {
    id: root
    property real progress: 0
    property color ink: "#2B0F1E"
    property bool isRtl: false

    antialiasing: true
    onProgressChanged: requestPaint()
    onInkChanged: requestPaint()
    onIsRtlChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var r = Math.min(width, height) / 2;
        if (r <= 0) {
            return;
        }
        ctx.translate(width / 2, height / 2);
        var direction = root.isRtl ? -1 : 1;
        var petal = function (i) {
            var a = -Math.PI / 2 + direction * i * Math.PI / 4;
            var point = function (radius, turn) {
                return [radius * r * Math.cos(a + turn), radius * r * Math.sin(a + turn)];
            };
            var pts = [point(0.46, 0), point(0.74, 0.3), point(0.99, 0), point(0.74, -0.3)];
            ctx.beginPath();
            ctx.moveTo(pts[0][0], pts[0][1]);
            for (var k = 1; k < 4; k++) {
                ctx.lineTo(pts[k][0], pts[k][1]);
            }
            ctx.closePath();
        };
        for (var i = 0; i < 8; i++) {
            petal(i);
            ctx.fillStyle = "rgba(255,255,255,0.34)";
            ctx.fill();
            var part = Math.max(0, Math.min(1, root.progress * 8 - i));
            if (part > 0) {
                ctx.globalAlpha = part;
                ctx.fillStyle = root.ink;
                ctx.fill();
                ctx.globalAlpha = 1;
            }
        }
        Khatam.trace(ctx, 0, 0, r * 0.4);
        ctx.fillStyle = "rgba(255,255,255,0.5)";
        ctx.fill();
    }
}
