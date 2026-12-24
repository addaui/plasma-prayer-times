import QtQuick
import "code/SunCurve.js" as SunCurve
import "code/Sky.js" as Sky

// The Ufuq landscape: sky, sun or moon, two ridges, and a small town whose
// windows light up at dusk. `ms` is any moment of the day and can be animated.
Canvas {
    id: root
    property var prayerState: ({})
    property double ms: 0
    property bool isRtl: false
    property real unit: 1
    property real radius: 0
    property color ground: "#12131C"
    // Room kept clear above the sun for the text, in units.
    property real clearTop: 142

    readonly property bool valid: !!prayerState && prayerState.isValid === true
    readonly property string dayKey: valid ? prayerState.dateKey + JSON.stringify(prayerState.today) : ""
    readonly property var curve: dayKey.length > 0 ? SunCurve.make(prayerState.today) : null
    readonly property int hijriDay: valid && prayerState.hijri ? prayerState.hijri.day : 1
    readonly property bool ramadan: valid && !!prayerState.hijri && prayerState.hijri.month === 9
    readonly property var view: curve ? Sky.at(curve, prayerState.today, ms, hijriDay) : null
    readonly property color accent: view ? view.accent : "#F6A85C"

    antialiasing: true
    onViewChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onIsRtlChanged: requestPaint()
    onUnitChanged: requestPaint()
    onGroundChanged: requestPaint()

    // Heights are measured up from the bottom edge, widths out of 327.
    readonly property var farRidge: [[0, 58], [30, 66], [58, 64], [104, 92], [139, 67], [176, 82], [221, 60], [258, 86], [284, 64], [302, 70], [327, 62]]
    readonly property var midRidge: [[0, 40], [48, 57], [88, 42], [132, 54], [190, 37], [240, 55], [286, 40], [327, 52]]

    function ridge(ctx, w, points, color) {
        ctx.beginPath();
        ctx.moveTo(0, 0);
        for (var i = 0; i < points.length; i++) {
            ctx.lineTo(points[i][0] / 327 * w, -points[i][1]);
        }
        ctx.lineTo(w, 0);
        ctx.closePath();
        ctx.fillStyle = color;
        ctx.fill();
    }

    function disc(ctx, x, y, r) {
        ctx.beginPath();
        ctx.arc(x, y, r, 0, Math.PI * 2);
        ctx.fill();
    }

    function glow(ctx, x, y, r, color, alpha) {
        var c = Sky.rgb(color).join(",");
        var g = ctx.createRadialGradient(x, y, 0, x, y, r);
        g.addColorStop(0, "rgba(" + c + "," + alpha + ")");
        g.addColorStop(1, "rgba(" + c + ",0)");
        ctx.fillStyle = g;
        disc(ctx, x, y, r);
    }

    // The lit part of the moon, from new (0) through full (0.5) and back.
    function moon(ctx, x, y, r, phase) {
        ctx.fillStyle = "rgba(180,196,245,0.16)";
        disc(ctx, x, y, r);
        var side = phase <= 0.5 ? 1 : -1;
        var terminator = Math.cos(phase * 2 * Math.PI) * r * side;
        ctx.beginPath();
        for (var i = 0; i <= 48; i++) {
            var a = i <= 24 ? -Math.PI / 2 + Math.PI * i / 24 : Math.PI / 2 - Math.PI * (i - 24) / 24;
            var px = Math.cos(a) * (i <= 24 ? r * side : terminator);
            if (i === 0) {
                ctx.moveTo(x + px, y + Math.sin(a) * r);
            } else {
                ctx.lineTo(x + px, y + Math.sin(a) * r);
            }
        }
        ctx.closePath();
        ctx.fillStyle = "#EEF1FF";
        ctx.fill();
    }

    function minaret(ctx, x, h) {
        ctx.fillRect(x - 2, -h, 4, h);
        ctx.fillRect(x - 3.5, -h * 0.72, 7, 2);
        ctx.fillRect(x - 3, -h, 6, 1.6);
        ctx.beginPath();
        ctx.moveTo(x - 2.4, -h);
        ctx.lineTo(x, -h - 9);
        ctx.lineTo(x + 2.4, -h);
        ctx.closePath();
        ctx.fill();
    }

    function town(ctx, w, lamps) {
        ctx.save();
        ctx.translate(w * 0.68, -20);
        ctx.fillStyle = root.ground;
        minaret(ctx, -24, 46);
        minaret(ctx, 24, 46);
        ctx.fillRect(-15, -17, 30, 17);
        ctx.beginPath();
        ctx.arc(0, -17, 11, Math.PI, 0);
        ctx.closePath();
        ctx.fill();
        ctx.fillRect(-0.6, -34, 1.2, 7);
        var houses = [[-62, 14, 13], [-47, 12, 19], [34, 13, 15], [48, 15, 21], [64, 12, 12]];
        for (var i = 0; i < houses.length; i++) {
            ctx.fillRect(houses[i][0], -houses[i][2], houses[i][1], houses[i][2] + 6);
        }
        if (lamps > 0.02) {
            var windows = [[-59, 9], [-44, 15], [-39, 9], [-9, 11], [-1, 11], [7, 11], [37, 10], [52, 16], [58, 10], [68, 8]];
            ctx.globalAlpha = lamps;
            for (var k = 0; k < windows.length; k++) {
                glow(ctx, windows[k][0] + 1, -windows[k][1] + 1.5, 6, "#FFC46B", 0.4);
                ctx.fillStyle = "#FFD58A";
                ctx.fillRect(windows[k][0], -windows[k][1], 2.2, 3.2);
            }
            // The gallery lights of the minarets.
            glow(ctx, -24, -36, 9, "#8FF0B8", 0.55);
            glow(ctx, 24, -36, 9, "#8FF0B8", 0.55);
            ctx.globalAlpha = 1;
        }
        // Lanterns between the minarets in Ramadan.
        if (root.ramadan) {
            var colors = ["#FFD58A", "#FF9E8A", "#9BE3C0", "#FFD58A", "#A9B8FF", "#FF9E8A", "#FFD58A"];
            for (var j = 0; j < colors.length; j++) {
                var t = (j + 1) / (colors.length + 1);
                var lx = -24 + 48 * t;
                var ly = -45 + 9 * (1 - Math.pow(2 * t - 1, 2));
                if (lamps > 0.02) {
                    glow(ctx, lx, ly, 5, colors[j], 0.5 * lamps);
                }
                ctx.fillStyle = colors[j];
                disc(ctx, lx, ly, 1.3);
            }
        }
        ctx.restore();
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        if (!root.view || width <= 0 || height <= 0) {
            return;
        }
        var v = root.view;
        var w = width / unit;
        var h = height / unit;
        ctx.scale(unit, unit);

        // Follow the card's top corners.
        var r = root.radius / unit;
        ctx.beginPath();
        ctx.moveTo(0, h);
        ctx.lineTo(0, r);
        ctx.arc(r, r, r, Math.PI, Math.PI * 1.5);
        ctx.lineTo(w - r, 0);
        ctx.arc(w - r, r, r, Math.PI * 1.5, Math.PI * 2);
        ctx.lineTo(w, h);
        ctx.closePath();
        ctx.clip();

        var g = ctx.createLinearGradient(0, 0, 0, h);
        [0, 0.42, 0.72, 0.9].forEach(function (stop, i) { g.addColorStop(stop, v.sky[i]); });
        ctx.fillStyle = g;
        ctx.fillRect(0, 0, w, h);

        // Stars stay below the text.
        var top = Math.min(h * 0.45, root.clearTop - 28);
        if (v.stars > 0) {
            var seed = 7;
            var random = function () {
                seed = (seed * 16807) % 2147483647;
                return seed / 2147483647;
            };
            for (var i = 0; i < 60; i++) {
                var sx = random() * w;
                var sy = top + random() * (h - 60 - top);
                var sr = 0.35 + random() * 0.75;
                ctx.fillStyle = "rgba(255,255,255," + (v.stars * (0.25 + random() * 0.6)) + ")";
                disc(ctx, sx, sy, sr);
            }
        }

        ctx.translate(0, h);
        var horizon = 70;
        var climb = Math.max(24, h - horizon - root.clearTop);
        var margin = 42;
        var place = function (body) {
            var x = margin + body.x * (w - margin * 2);
            return { x: root.isRtl ? w - x : x, y: -horizon - body.y * climb };
        };
        if (v.moon.visible) {
            var m = place(v.moon);
            var full = (1 - Math.cos(v.moon.phase * 2 * Math.PI)) / 2;
            glow(ctx, m.x, m.y, 62, "#9FB4F0", 0.12 + 0.2 * full);
            moon(ctx, m.x, m.y, 12, v.moon.phase);
        }
        if (v.stars < 1) {
            var s = place(v.sun);
            glow(ctx, s.x, s.y, 60, "#FFDCA8", 0.55 * (1 - v.stars));
            ctx.fillStyle = "#FFEFD2";
            disc(ctx, s.x, s.y, 16);
        }

        // Thin clouds catch the light of the horizon, in front of the sun.
        var c = Sky.rgb(v.sky[3]).join(",");
        [[0.16, 98, 46, 0.34], [0.27, 92, 30, 0.26], [0.62, 112, 40, 0.24], [0.88, 100, 38, 0.32]].forEach(function (cloud) {
            ctx.save();
            ctx.translate(cloud[0] * w, -cloud[1]);
            ctx.scale(1, 0.07);
            ctx.fillStyle = "rgba(" + c + "," + cloud[3] * (1 - v.stars) + ")";
            disc(ctx, 0, 0, cloud[2]);
            ctx.restore();
        });

        ridge(ctx, w, farRidge, v.far);
        ridge(ctx, w, midRidge, v.mid);
        ctx.fillStyle = root.ground;
        ctx.beginPath();
        ctx.moveTo(0, 1);
        ctx.lineTo(0, -18);
        ctx.quadraticCurveTo(w * 0.18, -38, w * 0.4, -23);
        ctx.quadraticCurveTo(w * 0.62, -14, w * 0.78, -26);
        ctx.quadraticCurveTo(w * 0.92, -33, w, -21);
        ctx.lineTo(w, 1);
        ctx.closePath();
        ctx.fill();
        town(ctx, w, v.lamps);
    }
}
