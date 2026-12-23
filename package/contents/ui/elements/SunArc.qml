import QtQuick
import "../code/SunCurve.js" as SunCurve

// The day as the sun's path: a dot for each prayer, the sun at its real
// position, and the stretch since the last prayer drawn in the accent color.
Item {
    id: root
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property real lineWidth: 2.5

    readonly property bool valid: !!prayerState && prayerState.isValid === true && !!prayerState.today
    readonly property bool isRtl: l10n ? l10n.isRtl : false
    readonly property real uiScale: tokens ? tokens.scale : 1
    // Minute resolution: the state ticks every second, the picture need not.
    readonly property double nowMinute: valid ? Math.floor(prayerState.now / 60000) * 60000 : 0
    readonly property string dayKey: valid ? prayerState.dateKey + JSON.stringify(prayerState.today) : ""
    readonly property var curve: {
        var key = dayKey;
        return key.length > 0 ? SunCurve.make(prayerState.today) : null;
    }
    readonly property string nextId: valid && prayerState.next ? prayerState.next.id : ""

    readonly property color trackColor: tokens ? tokens.curveColor : "#66000000"
    readonly property color horizonColor: tokens ? tokens.trackColor : "#22000000"
    readonly property color accentColor: tokens ? tokens.accentColor : "#0F6B4F"

    readonly property real sunRadius: 7 * uiScale
    readonly property real insetY: sunRadius * 1.9
    readonly property real drawHeight: height - insetY * 2
    readonly property real horizonY: curve ? insetY + drawHeight * curve.top / 2 : height / 2

    implicitWidth: Math.round(240 * uiScale)
    implicitHeight: Math.round(104 * uiScale)

    function xAt(f) {
        var x = sunRadius + f * (width - sunRadius * 2);
        return isRtl ? width - x : x;
    }
    function yAt(f) {
        return insetY + drawHeight * (curve.top - SunCurve.altitude(curve, f)) / 2;
    }

    onNowMinuteChanged: canvas.requestPaint()
    onCurveChanged: canvas.requestPaint()
    onNextIdChanged: canvas.requestPaint()
    onIsRtlChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onHorizonColorChanged: canvas.requestPaint()
    onAccentColorChanged: canvas.requestPaint()
    onUiScaleChanged: canvas.requestPaint()
    onLineWidthChanged: canvas.requestPaint()

    Accessible.role: Accessible.Graphic
    Accessible.name: valid && l10n
        ? l10n.t("nextPrayer") + ": " + l10n.prayer(nextId, {}) + ", " + l10n.countdown(prayerState, "long", true)
        : ""

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        function trace(ctx, from, to) {
            var steps = Math.max(2, Math.ceil((to - from) * 96));
            ctx.beginPath();
            for (var i = 0; i <= steps; i++) {
                var f = from + (to - from) * i / steps;
                if (i === 0) {
                    ctx.moveTo(root.xAt(f), root.yAt(f));
                } else {
                    ctx.lineTo(root.xAt(f), root.yAt(f));
                }
            }
        }
        function disc(ctx, x, y, r) {
            ctx.beginPath();
            ctx.arc(x, y, r, 0, Math.PI * 2);
        }
        // Clears a gap in the lines so marks read cleanly on any background.
        function punch(ctx, x, y, r) {
            ctx.globalCompositeOperation = "destination-out";
            ctx.fillStyle = "#000000";
            disc(ctx, x, y, r);
            ctx.fill();
            ctx.globalCompositeOperation = "source-over";
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (!root.curve || width <= 0 || height <= 0) {
                return;
            }
            var lw = root.lineWidth * root.uiScale;
            var state = root.prayerState;
            var now = SunCurve.fraction(root.curve, root.nowMinute);
            var since = SunCurve.fraction(root.curve, state.current.time);
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            ctx.strokeStyle = root.horizonColor;
            ctx.lineWidth = Math.max(1, root.uiScale);
            ctx.beginPath();
            ctx.moveTo(0, root.horizonY);
            ctx.lineTo(width, root.horizonY);
            ctx.stroke();

            ctx.strokeStyle = root.trackColor;
            ctx.lineWidth = lw;
            trace(ctx, 0, 1);
            ctx.stroke();

            ctx.strokeStyle = root.accentColor;
            ctx.lineWidth = lw * 1.4;
            if (since <= now) {
                trace(ctx, since, now);
                ctx.stroke();
            } else {
                trace(ctx, since, 1);
                ctx.stroke();
                trace(ctx, 0, now);
                ctx.stroke();
            }

            var dot = 3 * root.uiScale;
            for (var i = 0; i < state.timeline.length; i++) {
                var entry = state.timeline[i];
                if (entry.isSunrise) {
                    continue;
                }
                var f = SunCurve.fraction(root.curve, entry.time);
                var isNext = entry.id === root.nextId;
                punch(ctx, root.xAt(f), root.yAt(f), (isNext ? dot * 1.5 : dot) + 2 * root.uiScale);
                disc(ctx, root.xAt(f), root.yAt(f), isNext ? dot * 1.5 : dot);
                ctx.fillStyle = isNext || entry.id === state.current.id ? root.accentColor : root.trackColor;
                ctx.fill();
            }

            // The sun: solid by day, an outline once it is below the horizon.
            var sx = root.xAt(now);
            var sy = root.yAt(now);
            var r = root.sunRadius;
            punch(ctx, sx, sy, r + 3 * root.uiScale);
            if (SunCurve.altitude(root.curve, now) >= 0) {
                disc(ctx, sx, sy, r);
                ctx.fillStyle = root.accentColor;
                ctx.fill();
            } else {
                disc(ctx, sx, sy, r - lw / 2);
                ctx.strokeStyle = root.accentColor;
                ctx.lineWidth = lw;
                ctx.stroke();
            }
        }
    }
}
