import QtQuick
import org.kde.kirigami as Kirigami

// Shared logic for themes that bring their own popup design. Pointing at a
// prayer shows it in place of the next one; leaving returns to the next one.
Item {
    id: base

    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property real cardRadius: 14
    property string hoveredId: ""

    readonly property bool valid: !!prayerState && prayerState.isValid === true && !!l10n
    readonly property bool isRtl: l10n ? l10n.isRtl : false
    readonly property var entries: valid ? prayerState.timeline : []
    readonly property bool dayDone: valid && prayerState.next.isTomorrow === true
    readonly property var hovered: {
        for (var i = 0; i < entries.length; i++) {
            if (entries[i].id === hoveredId) {
                return entries[i];
            }
        }
        return null;
    }
    readonly property var shown: hovered ? hovered : (valid ? prayerState.next : null)
    readonly property string shownId: shown ? shown.id : ""
    readonly property string shownName: shown ? nameOf(shown.id) : ""
    readonly property bool shownTomorrow: !hovered && dayDone
    readonly property string shownTime: shown ? l10n.time(shown.time) : ""
    // How much of the wait from the current prayer to the shown one has passed.
    readonly property real elapsed: {
        if (!shown) {
            return 0;
        }
        var from = prayerState.current.time;
        return shown.time <= prayerState.now ? 1 : Math.max(0, Math.min(1, (prayerState.now - from) / (shown.time - from)));
    }
    // The same for drawings: it glides when someone points at a prayer, and
    // starts over at once, not backwards, when the wait for a new one begins.
    property real filled: 0
    property string filledFor: ""
    onElapsedChanged: {
        var next = valid ? prayerState.next.id : "";
        var fresh = next !== filledFor;
        filledFor = next;
        fill.stop();
        if (ready && !fresh && motion > 0 && Math.abs(elapsed - filled) > 0.02) {
            fill.from = filled;
            fill.to = elapsed;
            fill.start();
        } else {
            filled = elapsed;
        }
    }
    NumberAnimation {
        id: fill
        target: base
        property: "filled"
        duration: base.motion * 2
        easing.type: Easing.OutCubic
    }
    readonly property string shownWait: waitText("long")
    function waitText(format) {
        if (!shown) {
            return "";
        }
        if (!hovered) {
            return l10n.countdown(prayerState, format, true);
        }
        var minutes = (shown.time - prayerState.now) / 60000;
        if (Math.abs(minutes) < 1) {
            return l10n.t("now");
        }
        var fake = { remainingMin: Math.ceil(Math.abs(minutes)), justEntered: false, next: shown };
        return minutes > 0 ? l10n.countdown(fake, format, true)
            : l10n.template("ago", { duration: l10n.countdown(fake, format, false) });
    }

    readonly property double targetMs: hovered ? hovered.time : valid ? Math.floor(prayerState.now / 60000) * 60000 : 0
    // Pointing at a prayer sends the sun there; the clock's own ticks just jump.
    property double viewMs: 0
    property bool ready: false
    Component.onCompleted: {
        viewMs = targetMs;
        ready = true;
    }
    onTargetMsChanged: {
        if (!ready) {
            return;
        }
        travel.stop();
        if (motion > 0 && Math.abs(targetMs - viewMs) > 120000) {
            travel.from = viewMs;
            travel.to = targetMs;
            travel.start();
        } else {
            viewMs = targetMs;
        }
    }
    NumberAnimation {
        id: travel
        target: base
        property: "viewMs"
        duration: base.motion * 4
        easing.type: Easing.InOutCubic
    }

    // Endless motion runs only while someone can see it.
    readonly property bool live: motion > 0 && visible && Window.window !== null && Window.window.visible

    // Height beyond what the design needs, for scenes to hand out.
    readonly property real extra: Math.max(0, height - implicitHeight)
    // Design units: 1 at the default grid unit and text size.
    readonly property real unit: tokens ? tokens.scale * tokens.gridUnit / 18 : 1
    readonly property int motion: Kirigami.Units.longDuration // 0 when animations are off
    function px(size) {
        return Math.round(size * unit * (tokens ? tokens.textScale / 1.14 : 1));
    }
    function nameOf(id) {
        return l10n ? l10n.prayer(id, { isJumuah: prayerState.isFriday && id === "dhuhr" }) : "";
    }
    function isPast(entry) {
        return !dayDone && entry.time <= prayerState.now;
    }
    function point(id, inside) {
        if (inside) {
            leave.stop();
            hoveredId = id;
        } else if (hoveredId === id) {
            leave.restart();
        }
    }
    // Bridges the gaps between rows and tiles.
    Timer {
        id: leave
        interval: 140
        onTriggered: base.hoveredId = ""
    }

    LayoutMirroring.enabled: isRtl
    LayoutMirroring.childrenInherit: true
}
