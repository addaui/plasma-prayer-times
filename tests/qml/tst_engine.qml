import QtQuick
import QtTest
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel

TestCase {
    name: "QmlEngineSmoke"

    function test_engineInQml() {
        var now = new Date(2026, 11, 23, 16, 0, 0).getTime();
        var state = PrayerEngine.computeState(now, {
            latitude: 21.4225,
            longitude: 39.8262,
            method: "UmmAlQura",
            madhab: "shafi",
            adjustments: {},
            hijriOffset: 0
        });
        verify(state.isValid, "state valid");
        compare(state.next.id, "maghrib");
        compare(state.remainingMin, 105);
        compare(state.hijri.year, 1448);
        compare(state.hijri.month, 7);
        compare(state.hijri.day, 14);

        var ar = L10n.make("ar", "auto", false);
        compare(ar.time(state.next.time), "٥:٤٥ م");
        compare(ar.prayer("asr"), "العصر");
        compare(ar.countdown(state, "short", true), "بعد ١\u00a0س ٤٥\u00a0د");

        var en = L10n.make("en", "auto", false);
        compare(en.time(state.next.time), "5:45 PM");
        compare(en.countdown(state, "short", true), "in 1h 45m");

        var doc = LayoutModel.load("");
        compare(doc.version, 1);
        compare(Object.keys(doc.surfaces).length, 3);
        compare(LayoutModel.presetForSurface(doc, "full"), "nextPrayer");
    }

    function test_methodList() {
        compare(PrayerEngine.METHODS.length, 12);
        verify(PrayerEngine.METHODS.indexOf("UmmAlQura") >= 0);
    }
}
