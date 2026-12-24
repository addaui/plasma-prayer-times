import QtQuick
import "code/SunCurve.js" as SunCurve
import "code/Sky.js" as Sky

// The small picture at the start of the panel card. It has its own place, so
// nothing is ever drawn behind the text.
Item {
    id: root
    property string art: ""
    property var prayerState: ({})
    property double ms: 0
    property bool isRtl: false
    property color ink: "white"
    readonly property bool valid: !!prayerState && prayerState.isValid === true

    Loader {
        anchors.fill: parent
        active: root.valid && root.art === "wall"
        sourceComponent: WallCanvas {
            prayerState: root.prayerState
            ms: root.ms
            shownId: root.prayerState.next.id
            isRtl: root.isRtl
            bare: true
            radius: 6
        }
    }
    Loader {
        anchors.fill: parent
        anchors.margins: Math.round(parent.height * 0.08)
        active: root.valid && root.art === "rosette"
        sourceComponent: Rosette {
            ink: root.ink
            isRtl: root.isRtl
            progress: root.valid ? Math.round(root.prayerState.progress * 40) / 40 : 0
        }
    }
    Loader {
        anchors.fill: parent
        anchors.margins: Math.round(parent.height * 0.08)
        active: root.valid && root.art === "weave"
        sourceComponent: WeaveCanvas {
            bare: true
            isRtl: root.isRtl
            shownId: root.valid ? root.prayerState.next.id : ""
            progress: root.valid ? root.prayerState.progress : 0
        }
    }
    Loader {
        anchors.fill: parent
        active: root.valid && (root.art === "moon" || root.art === "horizon")
        sourceComponent: Canvas {
            id: canvas
            readonly property bool land: root.art === "horizon"
            readonly property string dayKey: root.valid ? root.prayerState.dateKey : ""
            readonly property string key: [dayKey, root.ms, width, height, root.isRtl].join()
            onKeyChanged: requestPaint()
            antialiasing: true
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                var curve = root.valid ? SunCurve.make(root.prayerState.today) : null;
                if (!curve || width <= 0) {
                    return;
                }
                var hijri = root.prayerState.hijri ? root.prayerState.hijri.day : 1;
                var v = Sky.at(curve, root.prayerState.today, root.ms, hijri);
                var w = width, h = height;
                if (!land) {
                    ctx.fillStyle = "#DDE3FF";
                    [[0.14, 0.2, 1], [0.86, 0.14, 0.8], [0.92, 0.66, 1], [0.1, 0.78, 0.8], [0.78, 0.9, 0.6]].forEach(function (s) {
                        ctx.beginPath();
                        ctx.arc(s[0] * w, s[1] * h, s[2], 0, Math.PI * 2);
                        ctx.fill();
                    });
                    Sky.drawMoon(ctx, w / 2, h / 2, h * 0.3, v.moon.phase);
                    return;
                }
                var r = h * 0.24;
                ctx.beginPath();
                ctx.moveTo(r, 0);
                ctx.arcTo(w, 0, w, h, r);
                ctx.arcTo(w, h, 0, h, r);
                ctx.arcTo(0, h, 0, 0, r);
                ctx.arcTo(0, 0, w, 0, r);
                ctx.closePath();
                ctx.clip();
                var g = ctx.createLinearGradient(0, 0, 0, h * 0.8);
                v.sky.forEach(function (c, i) { g.addColorStop(i / 3, c); });
                ctx.fillStyle = g;
                ctx.fillRect(0, 0, w, h);
                var night = !(v.sun.y > -0.1);
                var body = night ? v.moon : v.sun;
                var x = Math.max(0.16, Math.min(0.84, body.x));
                var bx = (root.isRtl ? 1 - x : x) * w;
                var by = h * (0.66 - 0.4 * Math.max(0, Math.min(1, body.y)));
                if (night) {
                    if (v.moon.visible) {
                        Sky.drawMoon(ctx, bx, by, h * 0.13, v.moon.phase);
                    }
                } else {
                    ctx.fillStyle = "#FFF0D2";
                    ctx.beginPath();
                    ctx.arc(bx, by, h * 0.15, 0, Math.PI * 2);
                    ctx.fill();
                }
                [[v.far, [0.72, 0.5, 0.74, 0.54, 0.7]], [v.mid, [0.84, 0.76, 0.68, 0.84, 0.76]]].forEach(function (ridge) {
                    ctx.fillStyle = ridge[0];
                    ctx.beginPath();
                    ctx.moveTo(0, h);
                    ridge[1].forEach(function (y, i) { ctx.lineTo(i / 4 * w, y * h); });
                    ctx.lineTo(w, h);
                    ctx.closePath();
                    ctx.fill();
                });
            }
        }
    }
}
