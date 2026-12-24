import QtQuick
import QtTest
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/Duas.js" as Duas
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine
import "../../package/contents/ui/code/PreviewState.js" as PreviewState

// A dua in the taskbar stays on one line, whole, and the settings preview shows
// the same one as the panel.
TestCase {
    id: testCase
    name: "PanelDua"
    when: windowShown
    width: 900
    height: 200
    visible: true

    property string lang: "ar"
    property var state: at(new Date())

    function at(date) {
        return PrayerEngine.computeState(date.getTime(), { latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0 });
    }
    function layoutFor(box) {
        return { sections: [
            { direction: "row", align: "start", gap: "s", items: [{ type: "next.name", props: { size: "s", showTomorrowHint: false } }, { type: "next.time", props: { size: "s" } }] },
            { direction: "row", align: "center", gap: "s", items: [{ type: "dua", props: { showSource: false, width: "content", size: "s" }, style: box > 0 ? { width: box, align: "center" } : {} }] }
        ] };
    }
    Ui.FontBundle { id: fonts }
    component Strip: Ui.PanelStrip {
        height: 38
        width: implicitWidth
        card: true
        l10n: L10n.make(testCase.lang, "auto", false)
        tokens: Ui.ThemeTokens {
            appearance: ({ colorSource: "custom", customTheme: "layl" })
            bundledFamily: fonts.family
            bundledArabicFamily: fonts.arabicFamily
            bundledDisplayFamily: fonts.displayFamily
            language: testCase.lang
        }
    }
    Strip { id: panel; layout: testCase.layoutFor(279); prayerState: testCase.state }
    Strip { id: preview; y: 60; layout: panel.layout; prayerState: PreviewState.make() }

    function duaText(item) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i];
            if (child.visible && child.text !== undefined && child.lineCount !== undefined
                    && Duas.LIST.some(function (d) { return d.ar === child.text || d.en === child.text; })) {
                return child;
            }
            var found = duaText(child);
            if (found) {
                return found;
            }
        }
        return null;
    }
    function test_oneWholeLine_data() {
        return [{ tag: "ar 279", lang: "ar", box: 279 }, { tag: "ar", lang: "ar", box: 0 }, { tag: "ar 120", lang: "ar", box: 120, least: 1 },
            { tag: "en 279", lang: "en", box: 279, least: 1 }, { tag: "en", lang: "en", box: 0 }, { tag: "zh 200", lang: "zh", box: 200 }];
    }
    function test_oneWholeLine(data) {
        lang = data.lang;
        panel.layout = layoutFor(data.box);
        var shown = {};
        for (var hour = 0; hour < 24; hour++) {
            state = at(new Date(2026, 11, 24, hour, 30));
            wait(10);
            var text = duaText(panel);
            verify(text !== null, "a dua at " + hour);
            compare(text.lineCount, 1, text.text);
            verify(text.contentWidth <= text.width + 1, text.text + " is " + text.contentWidth + " in " + text.width);
            verify(text.fontInfo.pixelSize >= 8, text.fontInfo.pixelSize + "px");
            shown[text.text] = true;
        }
        // Only one or two are short enough for a narrow block.
        verify(Object.keys(shown).length >= (data.least || 3), Object.keys(shown).length + " different duas");
    }
    function test_previewShowsTheSameDua() {
        lang = "ar";
        panel.layout = layoutFor(279);
        state = at(new Date());
        wait(50);
        compare(duaText(preview).text, duaText(panel).text);
    }
}
