import QtQuick
import "code/SunCurve.js" as SunCurve

// Sahar's wall: Najdi clay with six triangular openings, one for each time of
// the day. An opening shines once its time has come. The depth of the openings
// and the color of the clay follow the sun at `ms`.
Canvas {
    id: root
    property var prayerState: ({})
    property double ms: 0
    property string shownId: ""
    property bool isRtl: false
    property real unit: 1
    property real radius: 0
    property color ground: "#F4E6D2"
    property real reveal: 1 // 0..1, lights the openings one after another
    property bool bare: false // only the openings, for the small picture

    readonly property bool valid: !!prayerState && prayerState.isValid === true
    readonly property string dayKey: valid ? prayerState.dateKey + JSON.stringify(prayerState.today) : ""
    readonly property var curve: dayKey.length > 0 ? SunCurve.make(prayerState.today) : null
    readonly property var look: {
        if (!curve) {
            return null;
        }
        var f = SunCurve.fraction(curve, ms);
        var height = SunCurve.altitude(curve, f) / curve.top; // 1 at noon, 0 at the horizon
        var day = Math.max(0, Math.min(1, (height + 0.18) / 0.4));
        var low = Math.max(0, 1 - Math.abs(height) / 0.35);
        return { side: Math.max(-1, Math.min(1, (f - 0.5) * 4)), height: Math.max(0, height), day: day, low: low };
    }
    readonly property color clay: look ? mix(mix("#CDBBAA", "#EBCFAA", look.day), "#EDB68C", look.low * 0.6) : "#EBCFAA"

    function mix(a, b, t) {
        var x = Qt.color(a), y = Qt.color(b);
        return Qt.rgba(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1);
    }

    antialiasing: true
    onLookChanged: requestPaint()
    onShownIdChanged: requestPaint()
    onRevealChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onIsRtlChanged: requestPaint()
    onUnitChanged: requestPaint()

    function triangle(ctx, x, y, s) {
        ctx.beginPath();
        ctx.moveTo(x, y - s * 0.56);
        ctx.lineTo(x + s * 0.56, y + s * 0.44);
        ctx.lineTo(x - s * 0.56, y + s * 0.44);
        ctx.closePath();
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        if (!look || width <= 0 || height <= 0) {
            return;
        }
        var w = width / unit, h = height / unit;
        ctx.scale(unit, unit);
        var r = radius / unit;
        ctx.beginPath();
        ctx.moveTo(0, h);
        ctx.lineTo(0, r);
        ctx.arc(r, r, r, Math.PI, Math.PI * 1.5);
        ctx.lineTo(w - r, 0);
        ctx.arc(w - r, r, r, Math.PI * 1.5, Math.PI * 2);
        ctx.lineTo(w, h);
        ctx.closePath();
        ctx.clip();
        ctx.fillStyle = clay;
        ctx.fillRect(0, 0, w, h);

        // Openings stacked 1, 2, 3 at the end of the wall; the text has the rest.
        var s = bare ? h * 0.27 : 36;
        var stepX = s * 1.3, stepY = s * 1.2;
        var cx = bare ? w / 2 : isRtl ? 80 : w - 80;
        var top = bare ? h / 2 - stepY : (h - 18) / 2 - stepY + 2;
        var places = [[0, 0], [-0.5, 1], [0.5, 1], [-1, 2], [0, 2], [1, 2]];
        var dir = isRtl ? -1 : 1;
        var now = prayerState.now;
        var times = prayerState.timeline;
        for (var i = 0; i < 6; i++) {
            var x = cx + places[i][0] * stepX * dir;
            var y = top + places[i][1] * stepY;
            var entry = times[i];
            var passed = entry.time <= now;
            var shown = entry.id === shownId;
            var light = Math.max(0, Math.min(1, reveal * 6 - i)) * (passed || shown ? 1 : 0);

            // Light that spills on the clay around an open window.
            if (light > 0) {
                var g = ctx.createRadialGradient(x, y, s * 0.2, x, y, s * 0.95);
                g.addColorStop(0, "rgba(255,246,222," + 0.75 * light + ")");
                g.addColorStop(1, "rgba(255,246,222,0)");
                ctx.fillStyle = g;
                ctx.fillRect(x - s, y - s, s * 2, s * 2);
            }
            ctx.save();
            triangle(ctx, x, y, s);
            ctx.clip();
            ctx.fillStyle = mix(clay, "#6E4327", 0.62); // the thickness of the wall
            ctx.fillRect(x - s, y - s, s * 2, s * 2);
            // The far side of the opening shifts against the sun.
            triangle(ctx, x - look.side * s * 0.11, y + s * (0.05 + 0.12 * look.height), s * 0.94);
            ctx.fillStyle = mix(mix(clay, "#4F2D18", 0.72), shown ? "#0E7A69" : "#FFF6DC", light);
            ctx.fill();
            ctx.restore();
        }

        // A gypsum zigzag ends the wall.
        if (!bare) {
            ctx.fillStyle = root.ground;
            var teeth = Math.round(w / 15);
            var tw = w / teeth;
            ctx.beginPath();
            ctx.moveTo(0, h + 1);
            for (var k = 0; k < teeth; k++) {
                ctx.lineTo(k * tw, h - 2);
                ctx.lineTo((k + 0.5) * tw, h - 12);
            }
            ctx.lineTo(w, h - 2);
            ctx.lineTo(w, h + 1);
            ctx.closePath();
            ctx.fill();
        }
    }
}
