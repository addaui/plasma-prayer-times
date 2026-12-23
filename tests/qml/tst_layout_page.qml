import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "LayoutPageLogic"
    when: windowShown

    property var page: null

    function initTestCase() {
        var comp = Qt.createComponent("../../package/contents/ui/config/configLayout.qml", Component.PreferSynchronous);
        verify(comp.status === Component.Ready, "configLayout.qml should compile: " + comp.errorString());
        page = comp.createObject(null, {
            width: 700,
            height: 900,
            cfg_layoutJson: "",
            cfg_languageMode: "ar",
            cfg_use24Hour: false,
            cfg_digitStyle: "auto"
        });
        verify(page !== null, "page should be created");
    }

    function cleanupTestCase() {
        if (page) {
            page.destroy();
            page = null;
        }
    }

    function typesOf(items) {
        var out = [];
        for (var i = 0; i < items.length; i++) {
            out.push(items[i].type);
        }
        return out.join(",");
    }

    function test_01_defaultsAndAdd() {
        compare(page.currentSurface, "panelHorizontal");
        compare(page.currentSections.length, 1);
        compare(typesOf(page.currentSections[0].items), "next.icon,next.name,next.time,countdown");
        compare(page.presetIndex, 1, "Next Prayer preset selected");

        page.addElement("hijri.date");
        compare(page.currentSections[0].items.length, 5);
        compare(page.currentSections[0].items[4].type, "hijri.date");
        compare(page.selectedElement.type, "hijri.date");
        verify(page.cfg_layoutJson.indexOf("hijri.date") >= 0, "cfg JSON updated");
        verify(page.presetIndex === 0, "editing marks surface custom");
    }

    function test_02_dropMovesBetweenSections() {
        page.addSection();
        compare(page.currentSections.length, 2);
        compare(page.activeSection, 1);

        // Move the first element of section 0 to the empty section 1.
        page.handleDrop(1, "move:0:0");
        compare(page.currentSections[0].items.length, 4);
        compare(page.currentSections[1].items.length, 1);
        compare(page.currentSections[1].items[0].type, "next.icon");
        compare(page.selectedSection, 1);
        compare(page.selectedIndex, 0);

        // Palette add to section 0 by drop.
        page.handleDrop(0, "add:divider");
        compare(page.currentSections[0].items.length, 5);
        compare(page.currentSections[0].items[4].type, "divider");

        // Restore one section.
        page.deleteSection(1);
        compare(page.currentSections.length, 1);
    }

    function test_03_presetsAndSurfaces() {
        page.applyPreset("minimal");
        compare(page.presetIndex, 2);
        compare(typesOf(page.currentSections[0].items), "next.icon,next.time");
        page.applyPreset("hero");
        compare(page.presetIndex, 4);
        compare(typesOf(page.currentSections[0].items), "next.icon,next.name,countdown");

        page.setSurface("full");
        compare(page.currentSurface, "full");
        compare(page.previewWidth, 360);
        compare(page.currentSections.length, 5, "full keeps the default Next Prayer preset");
        compare(typesOf(page.currentSections[3].items), "prayer.list");

        page.setSurface("panelVertical");
        compare(page.previewWidth, 84);
        page.applyPreset("allPrayers");
        compare(page.presetIndex, 3);

        page.setSurface("full");
        compare(page.currentSections.length, 5, "full surface was not changed by panelVertical preset");
    }

    function test_04_inspectorMutations() {
        page.setSurface("panelHorizontal");
        page.applyPreset("nextPrayer");
        page.selectItem(0, 2); // next.time
        compare(page.selectedElement.type, "next.time");
        compare(page.selectedElement.props.size, "m");
        page.setItemProp(page.selectedSection, page.selectedIndex, "size", "l");
        compare(page.selectedElement.props.size, "l");
        verify(page.cfg_layoutJson.indexOf("\"size\":\"l\"") >= 0);
        page.setItemFit(page.selectedSection, page.selectedIndex, "hideTight");
        compare(page.selectedElement.fit, "hideTight");
        page.setItemFit(page.selectedSection, page.selectedIndex, "keep");
        compare(page.selectedElement.fit, "keep");

        // Section property change
        page.setSectionProp(0, "gap", "l");
        compare(page.currentSections[0].gap, "l");
        page.setSectionProp(0, "align", "start");
        compare(page.currentSections[0].align, "start");
    }

    function test_05_removeAndKeyboardMove() {
        page.applyPreset("nextPrayer");
        page.setSurface("panelHorizontal");
        page.applyPreset("nextPrayer");
        // items: icon, name, time, countdown
        page.selectItem(0, 2);
        page.removeItem(0, 0); // remove before selection -> selection shifts
        compare(page.currentSections[0].items.length, 3);
        compare(page.selectedIndex, 1);
        compare(page.selectedElement.type, "next.time");

        page.moveItem(0, 1, 1); // move selected time later
        compare(typesOf(page.currentSections[0].items), "next.name,countdown,next.time");
        compare(page.selectedIndex, 2);
        compare(page.selectedElement.type, "next.time");

        page.removeItem(0, 2); // remove selected
        compare(page.selectedElement, null);
    }

    function test_06_previewLanguageDoesNotMutateConfig() {
        var before = page.cfg_layoutJson;
        page.previewLanguageMode = "ar";
        verify(page.cfg_layoutJson === before);
        compare(page.l10n.lang, "ar");
        page.previewLanguageMode = "en";
        verify(page.cfg_layoutJson === before);
        compare(page.l10n.lang, "en");
        page.previewLanguageMode = "auto";
    }

    function test_07_externalCfgReloadAndCorruptJson() {
        page.cfg_layoutJson = "{not valid json";
        compare(page.currentSections.length, 1);
        compare(typesOf(page.currentSections[0].items), "next.icon,next.name,next.time,countdown");
        compare(page.presetIndex, 1);
    }

    function test_08_presetsAndMoveViaInspector() {
        page.setSurface("panelHorizontal");
        page.applyPreset("minimal");
        page.addSection();
        var target = page.currentSections.length - 1;
        compare(page.currentSections.length, 2);
        page.selectItem(0, 0); // next.icon in Section 1
        compare(page.selectedElement.type, "next.icon");
        compare(page.sectionChoices.length, 2);
        page.moveItemToSection(0, 0, target);
        compare(page.currentSections[0].items.length, 1);
        compare(page.currentSections[0].items[0].type, "next.time");
        compare(page.currentSections[target].items.length, 1);
        compare(page.currentSections[target].items[0].type, "next.icon");
        compare(page.selectedSection, target);
        compare(page.selectedIndex, 0);
        compare(page.selectedElement.type, "next.icon");
        // Preset helpers used by the gallery.
        page.resetPreset(); // custom -> Next Prayer
        compare(page.currentPresetName, "nextPrayer");
        compare(page.presetTitle("hero"), "Hero");
        verify(page.presetHint("hero").length > 0);
        compare(page.presetTitle("minimal"), "Minimal");
    }
}
