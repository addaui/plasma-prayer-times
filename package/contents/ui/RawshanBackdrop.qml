import QtQuick
import "code/Khatam.js" as Khatam
import "code/SkyLight.js" as SkyLight
import "code/SunCurve.js" as SunCurve

// A carved wooden window screen (rawshan) lit from behind. The light stands
// where the sun is on the sun path, or where the moon is once night has fallen.
Item {
    id: root
    property var prayerState: ({})
    property Item sunArc: null
    property bool isRtl: false
    property real tile: 34
    property real radius: 14
    property bool framed: true
    property color wood: "#160A1E"
    property color edge: "#FFB27A"

    readonly property bool valid: !!prayerState && prayerState.isValid === true
    readonly property double nowMinute: valid ? Math.floor(prayerState.now / 60000) * 60000 : 0

    // Layout settles over a few passes; repaint once after the last change.
    function refresh() {
        settle.restart();
    }
    onNowMinuteChanged: refresh()
    onSunArcChanged: refresh()
    onIsRtlChanged: refresh()
    onWidthChanged: refresh()
    onHeightChanged: refresh()
    onTileChanged: refresh()
    onVisibleChanged: refresh()
    Connections {
        target: root.sunArc
        function onCurveChanged() { root.refresh(); }
        function onWidthChanged() { root.refresh(); }
        function onHeightChanged() { root.refresh(); }
    }
    Timer {
        id: settle
        interval: 30
        onTriggered: canvas.requestPaint()
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        function rgba(c, a) {
            return "rgba(" + c[0] + "," + c[1] + "," + c[2] + "," + Math.max(0, Math.min(1, a)).toFixed(3) + ")";
        }
        function roundedPath(ctx, inset, r) {
            ctx.beginPath();
            ctx.roundedRect(inset, inset, width - inset * 2, height - inset * 2, r, r);
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (!root.visible || width <= 0 || height <= 0) {
                return;
            }
            var curve = root.valid ? SunCurve.make(root.prayerState.today) : null;
            var light = curve
                ? SkyLight.at(curve, root.prayerState.today, root.nowMinute, root.prayerState.hijri ? root.prayerState.hijri.day : 1)
                : { source: "none", f: 0.5, color: SkyLight.MOON, strength: 0.18 };
            var lx = width * (root.isRtl ? 1 - light.f : light.f);
            var ly = height * 0.3;
            if (root.sunArc && root.sunArc.curve) {
                var p = root.sunArc.mapToItem(root, root.sunArc.xAt(light.f), root.sunArc.yAt(light.f));
                lx = p.x;
                ly = p.y;
            }
            // Before dawn and with no moon there is no single source, only a faint sky.
            var reach = light.source === "none" ? Math.max(width, height) * 1.2 : Math.max(width * 0.62, root.tile * 4);

            ctx.save();
            roundedPath(ctx, 0, root.radius);
            ctx.clip();

            // Light spilling through the whole screen.
            var glow = ctx.createRadialGradient(lx, ly, 0, lx, ly, reach);
            glow.addColorStop(0, rgba(light.color, 0.36 * light.strength));
            glow.addColorStop(0.3, rgba(light.color, 0.07 * light.strength));
            glow.addColorStop(1, rgba(light.color, 0));
            ctx.fillStyle = glow;
            ctx.fillRect(0, 0, width, height);

            // Star openings, each as bright as its distance from the light allows.
            var s = root.tile;
            var columns = Math.ceil(width / s / 2) + 1;
            var rows = Math.ceil(height / s) + 1;
            var cx = width / 2;
            var pass, row, col, x, y;
            for (row = 0; row <= rows; row++) {
                for (col = -columns; col <= columns; col++) {
                    x = cx + col * s;
                    y = row * s;
                    var d = Math.sqrt((x - lx) * (x - lx) + (y - ly) * (y - ly)) / reach;
                    var lit = Math.pow(Math.max(0, 1 - d), 3) * light.strength;
                    Khatam.trace(ctx, x, y, s / 2);
                    ctx.fillStyle = rgba(light.color, 0.025 + 0.34 * lit);
                    ctx.fill();
                }
            }
            // The carving: a dark rib, then a fine edge that catches the light.
            for (pass = 0; pass < 2; pass++) {
                for (row = 0; row <= rows; row++) {
                    for (col = -columns; col <= columns; col++) {
                        x = cx + col * s;
                        y = row * s;
                        var e = Math.sqrt((x - lx) * (x - lx) + (y - ly) * (y - ly)) / reach;
                        var near = Math.pow(Math.max(0, 1 - e), 2) * light.strength;
                        if (pass === 0) {
                            Khatam.trace(ctx, x, y, s / 2);
                            ctx.strokeStyle = Qt.rgba(root.wood.r, root.wood.g, root.wood.b, 0.62);
                            ctx.lineWidth = Math.max(1, s * 0.085);
                        } else {
                            Khatam.trace(ctx, x, y, s * 0.42);
                            ctx.strokeStyle = rgba(light.color, 0.035 + 0.3 * near);
                            ctx.lineWidth = Math.max(0.5, s * 0.02);
                        }
                        ctx.stroke();
                    }
                }
            }
            ctx.restore();

            if (root.framed) {
                // Window frame: two fillets joined by a star at each corner.
                var line = Qt.rgba(root.edge.r, root.edge.g, root.edge.b, 0.34);
                ctx.strokeStyle = line;
                ctx.lineWidth = 1;
                roundedPath(ctx, 3.5, Math.max(2, root.radius - 3));
                ctx.stroke();
                ctx.strokeStyle = Qt.rgba(root.edge.r, root.edge.g, root.edge.b, 0.14);
                roundedPath(ctx, 6.5, Math.max(2, root.radius - 6));
                ctx.stroke();
                var c = 8;
                var corners = [[c, c], [width - c, c], [c, height - c], [width - c, height - c]];
                for (var i = 0; i < 4; i++) {
                    Khatam.trace(ctx, corners[i][0], corners[i][1], 6);
                    ctx.fillStyle = root.wood;
                    ctx.fill();
                    ctx.strokeStyle = Qt.rgba(root.edge.r, root.edge.g, root.edge.b, 0.75);
                    ctx.stroke();
                }
            }
        }
    }
}
