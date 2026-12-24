import QtQuick
import QtTest
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../package/contents/ui/code/PreviewState.js" as PreviewState

TestCase {
    id: root
    name: "Scenes"
    when: windowShown
    width: 500
    height: 700
    visible: true

    function stateAt(h, m) {
        return PrayerEngine.computeState(new Date(2026, 11, 23, h, m).getTime(), {
            latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0
        });
    }
    Component { id: skyComponent; Ui.SkyCanvas { width: 327; height: 268 } }
    Component { id: tokensComponent; Ui.ThemeTokens {} }
    Component { id: fullComponent; Ui.FullRepresentation { preview: true } }

    function make(theme, lang, state, extra) {
        var appearance = { fontFamily: "", fontScale: 1, colorSource: "custom", customTheme: theme, backgroundMode: "theme" };
        for (var key in extra || {}) {
            appearance[key] = extra[key];
        }
        var tokens = createTemporaryObject(tokensComponent, root, { appearance: appearance, language: lang });
        return createTemporaryObject(fullComponent, root, {
            tokens: tokens, prayerState: state, l10n: L10n.make(lang, "auto", false),
            layout: { sections: [] }
        });
    }
    function scene(card) {
        for (var i = 0; i < card.children.length; i++) {
            if (card.children[i].item && card.children[i].item.shownId !== undefined) {
                return card.children[i].item;
            }
        }
        return null;
    }
    function channel(v) {
        v /= 255;
        return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    }

    // Reads the drawn pixels, so the sun's glow and the stars count too.
    function test_white_text_is_readable_on_the_drawn_sky() {
        var sky = createTemporaryObject(skyComponent, root, { prayerState: stateAt(12, 0) });
        var worst = 99;
        var where = "";
        for (var min = 0; min < 1440; min += 30) {
            sky.ms = new Date(2026, 11, 23, 0, min).getTime();
            sky.requestPaint();
            waitForRendering(sky, 1000);
            var ctx = sky.getContext("2d");
            var data = ctx.getImageData(0, 0, 327, 112).data;
            for (var y = 16; y < 112; y += 6) {
                for (var x = 22; x < 305; x += 6) {
                    var k = (y * 327 + x) * 4;
                    var lum = 0.2126 * channel(data[k]) + 0.7152 * channel(data[k + 1]) + 0.0722 * channel(data[k + 2]);
                    var ratio = 1.05 / (lum + 0.05);
                    if (ratio < worst) {
                        worst = ratio;
                        where = min + " min at " + x + "," + y + " rgb " + [data[k], data[k + 1], data[k + 2]];
                    }
                }
            }
        }
        verify(worst >= 4.5, worst.toFixed(2) + " " + where);
        verify(worst < 21, "pixels were read");
    }

    function test_scenes_load_and_preview_data() {
        return [{ tag: "sahar" }, { tag: "fajr" }, { tag: "layl" }, { tag: "ufuq" }, { tag: "khatt" }, { tag: "zellij" }, { tag: "sadu" }];
    }
    function test_scenes_load_and_preview(row) {
        var card = make(row.tag, "ar", stateAt(16, 50));
        verify(card.sceneMode);
        verify(!card.statusMode, "a scene ignores an empty layout");
        var s = scene(card);
        verify(s !== null);
        verify(card.naturalHeight > 300);
        compare(s.shownId, "maghrib");
        compare(s.shownWait, "بعد ٥٥ دقيقة");
        s.point("fajr", true);
        compare(s.shownId, "fajr");
        compare(s.elapsed, 1);
        verify(s.shownWait.indexOf("قبل") === 0, s.shownWait);
        s.point("isha", true);
        s.point("fajr", false); // leaving the previous row must not undo this
        wait(200);
        compare(s.shownId, "isha");
        s.point("isha", false);
        tryCompare(s, "shownId", "maghrib");
    }

    function test_after_isha_shows_tomorrow() {
        var s = scene(make("khatt", "en", stateAt(21, 30)));
        compare(s.shownId, "fajr");
        verify(s.shownTomorrow);
        s.point("fajr", true);
        verify(!s.shownTomorrow, "pointing at the list means today's Fajr");
    }

    function find(item, property) {
        for (var i = 0; i < item.children.length; i++) {
            var found = item.children[i][property] !== undefined ? item.children[i] : find(item.children[i], property);
            if (found) {
                return found;
            }
        }
        return null;
    }
    function test_dial_crosses_midnight_smoothly() {
        var card = make("layl", "en", stateAt(23, 59));
        tryVerify(function () { return scene(card) !== null; });
        var dial = find(scene(card), "toAngle");
        verify(dial);
        wait(scene(card).motion * 4);
        var before = dial.toAngle - dial.nowAngle;
        verify(before > 0 && before < Math.PI, "from midnight to Fajr: " + before);
        card.prayerState = stateAt(24, 0);
        for (var i = 0; i < 10; i++) {
            fuzzyCompare(dial.toAngle - dial.nowAngle, before, 0.02, "the arc keeps its length");
            wait(60);
        }
    }

    function test_a_new_wait_starts_empty_data() {
        return [{ tag: "zellij" }, { tag: "khatt" }, { tag: "sadu" }];
    }
    function test_a_new_wait_starts_empty(row) {
        // Asr is at 15:24 that day.
        var card = make(row.tag, "en", stateAt(15, 23));
        tryVerify(function () { return scene(card) !== null; });
        var s = scene(card);
        verify(s.filled > 0.95);
        card.prayerState = stateAt(15, 26);
        compare(s.prayerState.next.id, "maghrib");
        verify(s.filled < 0.05, "starts over at once: " + s.filled);
        // Pointing at a prayer that has passed still glides to full and back.
        s.hoveredId = "dhuhr";
        verify(s.filled < 0.5);
        tryCompare(s, "filled", 1);
        s.hoveredId = "";
        verify(s.filled > 0.5);
        tryVerify(function () { return s.filled < 0.05; });
        // The clock's own ticks keep it up to date.
        card.prayerState = stateAt(16, 30);
        tryCompare(s, "filled", s.elapsed);
        verify(s.filled > 0.4);
    }

    function test_extra_height_does_not_change_natural_height_data() {
        return test_scenes_load_and_preview_data();
    }
    function test_extra_height_does_not_change_natural_height(row) {
        var card = make(row.tag, "ar", stateAt(10, 0));
        var natural = card.naturalHeight;
        card.height = natural + 200;
        wait(50);
        compare(card.naturalHeight, natural);
    }

    function test_scene_can_be_turned_off() {
        compare(make("ufuq", "ar", stateAt(10, 0), { themeLayout: false }).sceneMode, false);
        compare(make("ufuq", "ar", stateAt(10, 0), { backgroundMode: "plain" }).sceneMode, false);
    }

    // ---- The panel card and columns ----
    Component {
        id: stripComponent
        Ui.PanelStrip {
            height: 38
            width: implicitWidth
            prayerState: PreviewState.make()
            l10n: L10n.make("ar", "auto", false)
            tokens: Ui.ThemeTokens { appearance: ({ colorSource: "custom", customTheme: "zellij" }); language: "ar" }
        }
    }
    function findView(item, test) {
        for (var i = 0; i < item.children.length; i++) {
            var hit = test(item.children[i]) ? item.children[i] : findView(item.children[i], test);
            if (hit) {
                return hit;
            }
        }
        return null;
    }
    function test_panelCard() {
        var layout = LayoutModel.applyPreset(LayoutModel.defaults(), "panelHorizontal", "sideBySide").surfaces.panelHorizontal;
        var strip = createTemporaryObject(stripComponent, root, { layout: layout });
        waitForRendering(strip);
        var plain = strip.implicitWidth;
        compare(strip.look, null);
        strip.card = true;
        wait(50);
        verify(strip.look !== null);
        verify(strip.implicitWidth > plain, "the card needs room for its edges and picture");
        var name = findView(strip, function (c) { return c.element && c.element.type === "next.name" && c.color !== undefined; });
        verify(Qt.colorEqual(name.color, strip.look.text), "text takes the card's ink");
        var icon = findView(strip, function (c) { return c.element && c.element.type === "next.icon" && c.placement !== undefined; });
        var at = icon.mapToItem(strip, 0, icon.height / 2);
        verify(at.x < name.mapToItem(strip, 0, 0).x, "the second column is on the left in Arabic");
        verify(Math.abs(at.y - 19) < 3, "and in the middle of both lines: " + at.y);
        strip.card = false;
        wait(50);
        compare(strip.implicitWidth, plain);
    }

    function test_panelCardPadding() {
        var layout = LayoutModel.defaults().surfaces.panelHorizontal;
        var strip = createTemporaryObject(stripComponent, root, { layout: layout, card: true, art: false, padding: 10 });
        waitForRendering(strip);
        var narrow = strip.implicitWidth;
        strip.padding = 30;
        compare(strip.implicitWidth, narrow + 40, "20px more at both ends");
        var icon = findView(strip, function (c) { return c.element && c.element.type === "next.icon" && c.placement !== undefined; });
        compare(Math.round(strip.width - icon.mapToItem(strip, icon.width, 0).x), 33, "edge of the card to the first block");
    }

    Component {
        id: surfaceComponent
        Ui.SurfaceView {
            width: 320
            prayerState: PreviewState.make()
            l10n: L10n.make("en", "auto", false)
            tokens: Ui.ThemeTokens { language: "en" }
        }
    }
    function duaBox(props, style, align, surfaceWidth) {
        var item = { type: "dua", props: props, style: style };
        var layout = LayoutModel.load(JSON.stringify({ surfaces: { full: { sections: [{ align: align, items: [item] }] } } })).surfaces.full;
        var view = createTemporaryObject(surfaceComponent, root, { layout: layout, width: surfaceWidth });
        waitForRendering(view);
        var box = findView(view, function (c) { return c.hugging !== undefined; });
        return { x: Math.round(box.mapToItem(view, 0, 0).x), width: box.width };
    }
    function test_duaIsAsWideAsItsText() {
        var hugged = duaBox({}, undefined, "start", 320);
        verify(hugged.width > 60 && hugged.width <= 281, "fits its text: " + hugged.width);
        compare(duaBox({ width: "full" }, undefined, "start", 320).width, 320);
        // Layouts saved before had the dua in a row that fills the width.
        compare(duaBox({}, undefined, "stretch", 320).width, hugged.width);
        var middle = duaBox({}, { align: "center" }, "stretch", 320);
        verify(Math.abs(middle.x - (320 - middle.width) / 2) <= 1, "stands in the middle: " + middle.x);
        verify(duaBox({}, undefined, "start", 150).width <= 150, "never wider than the popup");
    }
}
