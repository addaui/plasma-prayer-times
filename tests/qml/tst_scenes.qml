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
        return [{ tag: "sahar" }, { tag: "fajr" }, { tag: "layl" }, { tag: "ufuq" }, { tag: "khatt" }, { tag: "zellij" }];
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
}
