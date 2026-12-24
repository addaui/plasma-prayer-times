import QtQuick
import "code/Sky.js" as Sky

// Layl's ring: 24 hours with noon on top. The daylight part is gold, the night
// blue. A bright arc runs from now to the shown prayer.
Canvas {
    id: root
    property var prayerState: ({})
    property real nowAngle: 0 // radians, 0 = noon
    property real toAngle: 0
    property real thickness: 3
    property color day: "#F2C879"
    property color night: "#3D4A8C"
    readonly property real ringRadius: Math.min(width, height) / 2 - thickness * 5
    readonly property string dayKey: prayerState && prayerState.isValid ? prayerState.dateKey + JSON.stringify(prayerState.today) : ""

    function angleOf(ms) {
        var d = new Date(ms);
        return ((d.getHours() * 60 + d.getMinutes()) / 1440 - 0.5) * 2 * Math.PI;
    }
    antialiasing: true
    onDayKeyChanged: requestPaint()
    onNowAngleChanged: requestPaint()
    onToAngleChanged: requestPaint()
    onWidthChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        if (dayKey.length === 0 || ringRadius <= 0) {
            return;
        }
        ctx.translate(width / 2, height / 2);
        ctx.rotate(-Math.PI / 2);
        var r = ringRadius;
        var rise = angleOf(prayerState.today.sunrise), set = angleOf(prayerState.today.maghrib);
        ctx.lineCap = "round";
        ctx.lineWidth = thickness;
        ctx.strokeStyle = night;
        ctx.beginPath();
        ctx.arc(0, 0, r, 0, Math.PI * 2);
        ctx.stroke();
        ctx.strokeStyle = Qt.rgba(day.r, day.g, day.b, 0.42);
        ctx.beginPath();
        ctx.arc(0, 0, r, rise, set);
        ctx.stroke();

        // Hour marks inside the ring.
        for (var i = 0; i < 24; i++) {
            var a = i / 24 * Math.PI * 2;
            var long = i % 6 === 0;
            ctx.strokeStyle = "rgba(200,208,255," + (long ? 0.6 : 0.25) + ")";
            ctx.lineWidth = Math.max(1, thickness * 0.4);
            ctx.beginPath();
            ctx.moveTo(Math.cos(a) * (r - thickness * 5), Math.sin(a) * (r - thickness * 5));
            ctx.lineTo(Math.cos(a) * (r - thickness * (long ? 7 : 6)), Math.sin(a) * (r - thickness * (long ? 7 : 6)));
            ctx.stroke();
        }

        // From now to the shown prayer, the short way for one that has passed.
        var from = nowAngle, to = toAngle;
        ctx.strokeStyle = day;
        ctx.lineWidth = thickness * 1.7;
        ctx.beginPath();
        ctx.arc(0, 0, r, Math.min(from, to), Math.max(from, to));
        ctx.stroke();
        var nx = Math.cos(from) * r, ny = Math.sin(from) * r;
        var g = ctx.createRadialGradient(nx, ny, 0, nx, ny, thickness * 5);
        g.addColorStop(0, "rgba(255,240,205,0.9)");
        g.addColorStop(1, "rgba(255,240,205,0)");
        ctx.fillStyle = g;
        ctx.beginPath();
        ctx.arc(nx, ny, thickness * 5, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "#FFF6E0";
        ctx.beginPath();
        ctx.arc(nx, ny, thickness * 1.5, 0, Math.PI * 2);
        ctx.fill();
    }
}
