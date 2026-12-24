import QtQuick
import org.kde.kirigami as Kirigami

// Fajr's drifting colors. Painted very small and stretched, which is what makes
// it soft and cheap; ShadowedTexture gives it the card's round corners.
Item {
    id: root
    property var tints: ["#C9D4FF", "#E9D3F7", "#FFD9CF", "#BFE3F5"]
    property real radius: 0
    property int fade: 0 // ms for a change of tints
    property bool drifting: false

    property color a: tints[0]
    property color b: tints[1]
    property color c: tints[2]
    property color d: tints[3]
    Behavior on a { enabled: root.fade > 0; ColorAnimation { duration: root.fade } }
    Behavior on b { enabled: root.fade > 0; ColorAnimation { duration: root.fade } }
    Behavior on c { enabled: root.fade > 0; ColorAnimation { duration: root.fade } }
    Behavior on d { enabled: root.fade > 0; ColorAnimation { duration: root.fade } }
    onAChanged: canvas.requestPaint()
    onDChanged: canvas.requestPaint()

    Timer {
        interval: 90
        repeat: true
        running: root.drifting
        onTriggered: {
            canvas.t += 0.022;
            canvas.requestPaint();
        }
    }
    Canvas {
        id: canvas
        property real t: 0.6
        width: 48
        height: 48
        visible: false
        layer.enabled: true
        layer.smooth: true
        onPaint: {
            var ctx = getContext("2d");
            ctx.globalCompositeOperation = "source-over";
            ctx.fillStyle = root.a;
            ctx.fillRect(0, 0, 48, 48);
            var blobs = [
                [root.b, 10 + 9 * Math.sin(t), 12 + 8 * Math.cos(t * 0.8), 30],
                [root.c, 38 + 8 * Math.cos(t * 0.9 + 1), 20 + 10 * Math.sin(t * 0.7), 28],
                [root.d, 20 + 12 * Math.sin(t * 0.6 + 2), 42 + 6 * Math.cos(t), 30]
            ];
            for (var i = 0; i < blobs.length; i++) {
                var color = blobs[i][0];
                var g = ctx.createRadialGradient(blobs[i][1], blobs[i][2], 0, blobs[i][1], blobs[i][2], blobs[i][3]);
                g.addColorStop(0, Qt.rgba(color.r, color.g, color.b, 1));
                g.addColorStop(0.45, Qt.rgba(color.r, color.g, color.b, 0.6));
                g.addColorStop(1, Qt.rgba(color.r, color.g, color.b, 0));
                ctx.fillStyle = g;
                ctx.fillRect(0, 0, 48, 48);
            }
        }
    }
    Kirigami.ShadowedTexture {
        anchors.fill: parent
        radius: root.radius
        color: root.a
        source: canvas
    }
}
