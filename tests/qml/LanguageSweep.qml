import QtQuick
import QtQuick.Window
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine
import "../../package/contents/ui/code/Presets.js" as Presets

// Lays out one language in every theme, ready-made layout and size, and prints
// each text that is cut off, leaves its card, or runs into another text.
//   QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 qml tests/qml/LanguageSweep.qml -- fr
Window {
    id: win
    visible: true
    width: 700
    height: 900

    readonly property string lang: Qt.application.arguments[Qt.application.arguments.length - 1]
    readonly property var l10n: L10n.make(lang, "auto", false)
    property var cases: []
    property var live: []
    property int at: 0
    property var found: ({})

    Ui.FontBundle { id: fonts }
    Component { id: tokensComponent; Ui.ThemeTokens { bundledFamily: fonts.family; bundledArabicFamily: fonts.arabicFamily; bundledDisplayFamily: fonts.displayFamily; language: win.lang } }
    Component { id: popupComponent; Ui.FullRepresentation { preview: true; height: Math.max(minHeight, naturalHeight) } }
    Component { id: panelComponent; Ui.PanelStrip { } }

    function state(day, h, m) {
        return PrayerEngine.computeState(new Date(2026, 11, day, h, m).getTime(), {
            latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0
        });
    }
    function row(direction, align, items, band, col) {
        var out = { direction: direction, align: align, gap: "s", items: items.map(function (i) { return { type: i[0], props: i[1] || {}, style: i[2] }; }) };
        if (band) {
            out.band = band;
            out.col = col;
        }
        return out;
    }
    readonly property var custom: ({
        full: {
            words: [
                row("row", "stretch", [["label", { variant: "status", size: "s" }], ["location", { size: "s" }]]),
                row("row", "stretch", [["next.name", { size: "xxl" }], ["next.time", { size: "xl" }]]),
                row("row", "center", [["countdown", { format: "until", size: "m" }]]),
                row("row", "stretch", [["gregorian.date", { style: "full", size: "m" }]]),
                row("row", "stretch", [["dua", { size: "m" }, { align: "center" }]]),
                row("row", "stretch", [["dua", { size: "s", width: "full" }]]),
                row("row", "stretch", [["prayer.list", { orientation: "horizontal", content: "nameTime", size: "s" }]])
            ],
            columns: [
                row("row", "start", [["next.name", { size: "l" }], ["next.time", { size: "l" }]], 1, 0),
                row("row", "start", [["countdown", { format: "long", size: "s" }]], 1, 0),
                row("row", "center", [["next.icon", { size: "xl" }]], 1, 1),
                row("row", "start", [["hijri.date", { style: "long", size: "s" }]], 2, 0),
                row("row", "end", [["gregorian.date", { style: "weekday", size: "s" }]], 2, 1),
                row("row", "stretch", [["dua", { size: "s" }]], 3, 0),
                row("row", "center", [["progress", { variant: "ring", size: "l", showPercent: true }]], 3, 1)
            ]
        },
        panelHorizontal: {
            lines: [
                row("row", "center", [["next.name", { size: "s" }], ["countdown", { format: "short", prefix: false, size: "s" }]]),
                row("row", "center", [["hijri.date", { style: "numeric", size: "s" }]])
            ],
            busy: [row("row", "center", [["label", { variant: "remaining", size: "s" }], ["countdown", { format: "long", size: "m" }], ["gregorian.date", { style: "full", size: "s" }]])]
        },
        panelVertical: {
            tall: [row("column", "center", [["next.name", { size: "s" }], ["next.time", { size: "s" }], ["countdown", { format: "short", size: "xs" }], ["hijri.date", { style: "numeric", size: "xs" }]])]
        }
    })
    function layoutsFor(surface) {
        var out = {};
        Presets.list().forEach(function (name) { out[name] = LayoutModel.applyPreset(LayoutModel.defaults(), surface, name).surfaces[surface]; });
        for (var name in custom[surface]) {
            var doc = { surfaces: {} };
            doc.surfaces[surface] = { sections: custom[surface][name] };
            out[name] = LayoutModel.load(JSON.stringify(doc)).surfaces[surface];
        }
        return out;
    }
    function build() {
        var states = { asr: state(24, 13, 1), friday: state(25, 7, 30), night: state(24, 19, 20) };
        var out = [];
        var full = layoutsFor("full"), across = layoutsFor("panelHorizontal"), down = layoutsFor("panelVertical");
        // The narrowest popup at every time of day, then the other sizes once.
        [["asr", 1, 280, 38, 64], ["friday", 1, 280, 30, 48], ["night", 1, 280, 38, 64], ["night", 1.35, 280, 52, 90],
            ["night", 0.8, 327, 30, 48], ["friday", 1, 327, 52, 90], ["night", 1, 430, 38, 64]].forEach(function (size) {
            var when = size[0], scale = size[1];
            var add = function (kind, name, theme, thick, props) {
                out.push({ name: name, size: thick + "x" + scale, when: when, kind: kind, theme: theme, scale: scale, state: states[when], props: props });
            };
            ["sahar", "fajr", "layl", "ufuq", "khatt", "zellij", "sadu"].forEach(function (theme) {
                add(popupComponent, "popup " + theme, theme, size[2], { width: size[2] * scale, layout: full.nextPrayer });
            });
            for (var name in full) {
                add(popupComponent, "popup " + name, "", size[2], { width: size[2] * scale, layout: full[name] });
            }
            ["ufuq", ""].forEach(function (theme) {
                for (var name in across) {
                    add(panelComponent, "panel " + name, theme, size[3], { height: size[3], card: theme !== "", layout: across[name] });
                }
                for (name in down) {
                    add(panelComponent, "side " + name, theme, size[4], { width: size[4], surface: "panelVertical", card: theme !== "", layout: down[name] });
                }
            });
        });
        return out;
    }

    function texts(item, out) {
        if (!item.visible || item.opacity === 0) {
            return out;
        }
        if (item.truncated !== undefined && item.contentWidth !== undefined && item.text !== undefined && String(item.text).length > 0) {
            out.push(item);
        }
        for (var i = 0; i < item.children.length; i++) {
            texts(item.children[i], out);
        }
        return out;
    }
    // Where the letters are; the line box has free space above and below them.
    function ink(text, root) {
        var align = text.effectiveHorizontalAlignment;
        var x = align === Text.AlignRight ? text.width - text.contentWidth : align === Text.AlignHCenter ? (text.width - text.contentWidth) / 2 : 0;
        var y = text.verticalAlignment === Text.AlignVCenter ? (text.height - text.contentHeight) / 2 : 0;
        var trim = text.contentHeight / Math.max(1, text.lineCount) * 0.24;
        return text.mapToItem(root, x, y + trim, text.contentWidth, text.contentHeight - trim * 2);
    }
    function report(c, problem, text) {
        var key = c.name + ": " + problem + " «" + String(text).slice(0, 44) + "»";
        if (!found[key]) {
            found[key] = [];
        }
        found[key].push(c.size + (c.theme && c.kind === panelComponent ? " card" : "") + " " + c.when);
    }
    function inspect(c, item) {
        var list = texts(item, []), boxes = list.map(function (t) { return ink(t, item); });
        for (var i = 0; i < list.length; i++) {
            var a = boxes[i];
            if (list[i].truncated) {
                report(c, "cut off", list[i].text);
            }
            var px = list[i].fontInfo.pixelSize * a.width / Math.max(1, list[i].contentWidth);
            if (px < (c.kind === popupComponent ? 8.5 : 7)) {
                report(c, "too small (" + px.toFixed(1) + "px)", list[i].text);
            }
            if (a.x < -1 || a.x + a.width > item.width + 1 || a.y < -1 || a.y + a.height > item.height + 1) {
                report(c, "leaves the card", list[i].text);
            }
            for (var j = i + 1; j < list.length; j++) {
                var b = boxes[j];
                var over = Math.min(a.x + a.width, b.x + b.width) - Math.max(a.x, b.x), high = Math.min(a.y + a.height, b.y + b.height) - Math.max(a.y, b.y);
                if (over > 1 && high > 1 && list[i].text !== list[j].text) {
                    report(c, "runs into «" + String(list[i].text).slice(0, 30) + "»", list[j].text);
                }
            }
        }
        return list.length;
    }

    property int seen: 0
    property int frames: 0
    onFrameSwapped: frames++
    Rectangle { // keeps the frames coming
        width: 2
        height: 2
        RotationAnimation on rotation { from: 0; to: 360; duration: 1000; loops: Animation.Infinite }
    }
    Timer {
        interval: 5
        running: true
        repeat: true
        onTriggered: {
            if (win.frames < 3) { // layouts settle while frames are drawn
                return;
            }
            win.frames = 0;
            if (win.cases.length === 0) {
                win.cases = win.build();
            }
            win.live.forEach(function (l) {
                win.seen += win.inspect(l.c, l.item);
                l.item.destroy();
                l.tokens.destroy();
            });
            win.live = [];
            for (var i = 0; i < 20 && win.at < win.cases.length; i++, win.at++) {
                var c = win.cases[win.at];
                var tokens = tokensComponent.createObject(win, { appearance: { fontFamily: "", fontScale: c.scale, colorSource: c.theme ? "custom" : "system", customTheme: c.theme || "sahar", backgroundMode: "theme" } });
                var props = Object.assign({ tokens: tokens, l10n: win.l10n, prayerState: c.state }, c.props);
                var item = c.kind.createObject(win.contentItem, props);
                if (c.kind === panelComponent) {
                    if (c.props.width) {
                        item.height = Qt.binding(function () { return this.implicitHeight; });
                    } else {
                        item.width = Qt.binding(function () { return this.implicitWidth; });
                    }
                }
                win.live.push({ c: c, item: item, tokens: tokens });
            }
            if (win.live.length === 0) {
                for (var key in win.found) {
                    console.warn(win.lang + " | " + key + " | " + win.found[key].length + "x: " + win.found[key].slice(0, 4).join(", "));
                }
                console.warn(win.lang + " done: " + win.cases.length + " layouts, " + win.seen + " texts, " + Object.keys(win.found).length + " kinds of problem");
                running = false;
                Qt.quit();
            }
        }
    }
}
