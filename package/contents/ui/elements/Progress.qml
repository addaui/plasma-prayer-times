import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string variant: props.variant || "line"
    readonly property var thickness: props.thickness || "m"
    readonly property real thick: (typeof thickness === "number" ? thickness : thickness === "s" ? 3 : thickness === "l" ? 7 : 5) * (tokens ? tokens.scale : 1)
    readonly property real lineMinWidth: tokens ? Math.round(tokens.gap("xl") * 6) : 108
    readonly property real ringSize: tokens ? (typeof props.size === "number" ? tokens.iconPx(props.size) : Math.max(tokens.iconPx(props.size || "l"), Math.round(tokens.gap("xl") * 2.6))) : 64
    readonly property real progress: prayerState && prayerState.isValid ? Math.max(0, Math.min(1, prayerState.progress || 0)) : 0

    // Explicit bindings so the Canvas repaints when the theme or progress changes.
    readonly property color ringTrackColor: tokens ? tokens.trackColor : "#22000000"
    readonly property color ringAccentColor: tokens ? tokens.inkOf(element, "accent") : "#0F6B4F"
    onThickChanged: ringCanvas.requestPaint()
    readonly property real ringFontPx: tokens ? tokens.fontPx("s") : 13
    readonly property string percentText: prayerState && prayerState.isValid && l10n ? l10n.percent(progress) : ""

    implicitWidth: variant === "ring" ? ringSize : variant === "arc" ? arcLoader.implicitWidth : lineMinWidth
    implicitHeight: variant === "ring" ? ringSize : variant === "arc" ? arcLoader.implicitHeight : thick

    onProgressChanged: ringCanvas.requestPaint()
    onRingTrackColorChanged: ringCanvas.requestPaint()
    onRingAccentColorChanged: ringCanvas.requestPaint()
    onRingSizeChanged: ringCanvas.requestPaint()
    onVariantChanged: ringCanvas.requestPaint()

    // Sun path variant
    Loader {
        id: arcLoader
        active: root.variant === "arc"
        anchors.fill: parent
        sourceComponent: SunArc {
            prayerState: root.prayerState
            tokens: root.tokens
            l10n: root.l10n
            lineWidth: typeof root.thickness === "number" ? root.thickness / 2 : root.thickness === "s" ? 1.5 : root.thickness === "l" ? 3.5 : 2.5
        }
    }

    // Linear variant
    Rectangle {
        id: track
        visible: root.variant === "line"
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.thick
        radius: height / 2
        color: root.ringTrackColor

        Rectangle {
            anchors.left: parent.left
            width: Math.max(height, track.width * root.progress)
            height: parent.height
            radius: height / 2
            color: root.ringAccentColor
            Behavior on width {
                NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic }
            }
        }
    }

    // Ring variant
    Canvas {
        id: ringCanvas
        visible: root.variant === "ring"
        width: root.ringSize
        height: root.ringSize
        anchors.centerIn: parent
        antialiasing: true
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var lw = Math.max(3, root.thick);
            var cx = width / 2;
            var cy = height / 2;
            var r = Math.max(1, (Math.min(width, height) - lw) / 2 - 1);
            ctx.lineWidth = lw;
            ctx.lineCap = "round";
            ctx.strokeStyle = root.ringTrackColor;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.stroke();
            if (root.progress > 0) {
                ctx.strokeStyle = root.ringAccentColor;
                ctx.beginPath();
                ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * root.progress);
                ctx.stroke();
            }
        }
    }

    Text {
        visible: root.variant === "ring" && root.props.showPercent === true
        anchors.centerIn: parent
        text: root.percentText
        font.family: root.tokens ? root.tokens.fontFamily : ""
        font.pixelSize: root.ringFontPx
        font.weight: Font.Medium
        font.features: ({ "tnum": 1 })
        color: root.tokens ? root.tokens.textColor : "black"
    }
}
