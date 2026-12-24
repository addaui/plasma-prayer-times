import QtQuick
import QtQuick.Window
import QtTest

// Chooses from every drop-down with real clicks, in the desktop style. A list
// that is rebuilt during its own click crashes Plasma, so a crash is the failure.
TestCase {
    id: testCase
    name: "DropDowns"
    when: windowShown
    width: 900
    height: 900
    visible: true

    property var page: null

    function combos(item, out) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i];
            if (child.visible && child.popup !== undefined && child.currentIndex !== undefined && child.indexOfValue !== undefined) {
                out.push(child);
            }
            combos(child, out);
        }
        return out;
    }
    function open(name, props) {
        var component = Qt.createComponent("../../package/contents/ui/config/" + name + ".qml");
        verify(component.status === Component.Ready, component.errorString());
        page = createTemporaryObject(component, testCase, Object.assign({ width: 900, height: 900 }, props));
        verify(page !== null);
        wait(150);
    }
    function choose(combo, index) {
        mouseClick(combo, combo.width / 2, combo.height / 2);
        tryVerify(function () { return combo.popup.opened; });
        var list = combo.popup.contentItem;
        list.positionViewAtIndex(index, ListView.Contain);
        tryVerify(function () { return list.itemAtIndex(index) !== null; });
        wait(30);
        var row = list.itemAtIndex(index);
        mouseMove(row, row.width / 2, row.height / 2);
        mouseClick(row, row.width / 2, row.height / 2);
        wait(60);
        tryVerify(function () { return !combo.popup || !combo.popup.visible; });
    }
    function test_widgetLanguage_data() {
        return ["zh", "en", "tr", "ur"].map(function (l) { return { tag: l + " to ar", from: l, to: "ar" }; })
            .concat([{ tag: "ar to zh", from: "ar", to: "zh" }, { tag: "en to fr", from: "en", to: "fr" }, { tag: "zh to system", from: "zh", to: "system" }]);
    }
    function test_widgetLanguage(data) {
        open("configGeneral", { cfg_languageMode: data.from });
        var combo = combos(page, [])[0];
        choose(combo, combo.indexOfValue(data.to));
        tryCompare(page, "cfg_languageMode", data.to);
        tryCompare(combo, "currentValue", data.to);
    }
    function test_settingsLanguage() {
        open("configGeneral", { cfg_languageMode: "zh" });
        var combo = combos(page, [])[1];
        choose(combo, combo.indexOfValue("ar"));
        tryCompare(page, "cfg_settingsLanguage", "ar");
        tryCompare(combo, "currentValue", "ar");
    }
    // Every other drop-down: the last entry, then the first.
    function chooseAll(from) {
        var count = combos(page, []).length;
        for (var i = from; i < count; i++) {
            var combo = combos(page, [])[i];
            if (!combo) {
                break;
            }
            choose(combo, combo.count - 1);
            combo = combos(page, [])[i];
            if (combo) {
                choose(combo, 0);
            }
        }
        return count;
    }
    function test_generalPage() {
        open("configGeneral", { cfg_languageMode: "ar" });
        verify(chooseAll(0) >= 5);
    }
    function test_appearancePage() {
        open("configAppearance", { cfg_languageMode: "ar" });
        verify(chooseAll(0) >= 1);
    }
    function test_layoutPage() {
        var seen = 0;
        open("configLayout", { cfg_languageMode: "ar" });
        ["nextPrayer", "sideBySide"].forEach(function (preset) {
            page.setSurface("full");
            page.applyPreset(preset);
            for (var row = 0; row < page.currentSections.length; row++) {
                for (var item = 0; item < page.currentSections[row].items.length; item++) {
                    page.selectItem(row, item);
                    wait(40);
                    seen += chooseAll(0);
                }
            }
        });
        verify(seen >= 5, seen + " drop-downs");
    }
}
