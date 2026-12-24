import QtQuick
import "code/Sadu.js" as Sadu

// Sadu cloth on the loom: woven up to `progress`, bare threads after it.
Canvas {
    id: root
    property string shownId: "fajr"
    property real progress: 1
    property bool isRtl: false
    // Only the middle figures, for small places.
    property bool bare: false
    readonly property int rows: bare ? Sadu.MIDDLE + 2 : Sadu.ROWS
    readonly property int first: (Sadu.ROWS - rows) / 2
    readonly property real stitch: height / rows
    readonly property int columns: stitch > 0 ? Math.ceil(width / stitch) : 0
    // Whole stitches, so the cloth is redrawn only when it has grown.
    readonly property int woven: Math.round(Math.max(0, Math.min(1, progress)) * columns)

    antialiasing: false
    onWovenChanged: requestPaint()
    onShownIdChanged: requestPaint()
    onIsRtlChanged: requestPaint()
    onStitchChanged: requestPaint()
    onColumnsChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        if (columns <= 0) {
            return;
        }
        if (isRtl) {
            ctx.translate(width, 0);
            ctx.scale(-1, 1);
        }
        var s = stitch, end = Math.min(width, woven * s);
        // Figures stand evenly around the middle of the strip.
        var shift = Sadu.REPEAT / 2 - Math.floor(columns / 2);
        ctx.fillStyle = "#4A1216";
        ctx.fillRect(0, 0, width, height);
        for (var r = 0; r < rows; r++) {
            var row = r + first;
            if (end < width) {
                ctx.globalAlpha = 0.75;
                ctx.fillStyle = Sadu.COLORS[Sadu.thread(row)];
                ctx.fillRect(end, (r + 0.32) * s, width - end, s * 0.36);
                ctx.globalAlpha = 1;
            }
            // Neighbours of one color are drawn together.
            for (var c = 0; c < woven;) {
                var key = Sadu.stitch(shownId, row, c + shift);
                var from = c;
                while (c < woven && Sadu.stitch(shownId, row, c + shift) === key) {
                    c++;
                }
                ctx.fillStyle = Sadu.COLORS[key];
                ctx.fillRect(from * s, r * s, (c - from) * s + 0.5, s + 0.5);
            }
        }
        // The ribs of the weave.
        ctx.fillStyle = "rgba(0,0,0,0.16)";
        for (var k = 1; k < rows; k++) {
            ctx.fillRect(0, k * s - s * 0.1, end, s * 0.2);
        }
        // The wooden beater that packs the last line.
        if (woven > 0 && end < width - s) {
            ctx.fillStyle = "rgba(0,0,0,0.35)";
            ctx.fillRect(end, 0, s * 1.9, height);
            ctx.fillStyle = "#C98F55";
            ctx.fillRect(end, 0, s * 1.3, height);
            ctx.fillStyle = "#E5B57E";
            ctx.fillRect(end, 0, s * 0.4, height);
        }
    }
}
