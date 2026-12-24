import QtQuick
import QtTest
import "../../package/contents/ui/code/Bands.js" as Bands

TestCase {
    id: testCase
    name: "LayoutPage"
    when: windowShown
    visible: true
    width: 1000
    height: 700

    property var component: null
    property var page: null

    function initTestCase() {
        component = Qt.createComponent("../../package/contents/ui/config/configLayout.qml", Component.PreferSynchronous);
        verify(component.status === Component.Ready, "configLayout.qml should compile: " + component.errorString());
    }
    function init() {
        page = open("en", "");
    }
    function open(lang, json) {
        var p = createTemporaryObject(component, testCase, { width: 1000, height: 700, cfg_languageMode: lang, cfg_layoutJson: json });
        verify(p !== null, "page should be created");
        waitForRendering(p);
        return p;
    }
    function types(p) {
        return p.currentSections.map(function (s) { return s.items.map(function (i) { return i.type; }).join(","); }).join(" | ");
    }
    function find(item, test) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i];
            var hit = test(child) ? child : find(child, test);
            if (hit) {
                return hit;
            }
        }
        return null;
    }
    // The block for an element in the canvas.
    function block(p, type) {
        var hit = find(p, function (c) { return c.held !== undefined && c.dropHere !== undefined && c.element.type === type; });
        verify(hit !== null, "block for " + type);
        return hit;
    }
    // Moves with a real pointer from one item's middle to a point in another.
    // Waits until no block has moved for a while: a fixed wait is too short on a busy computer.
    function settle() {
        var last = "", same = 0;
        for (var i = 0; i < 100 && same < 4; i++) {
            wait(20);
            var now = places(page);
            same = now === last ? same + 1 : 0;
            last = now;
        }
    }
    function places(item) {
        var text = "";
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i], at = child.mapToItem(testCase, 0, 0);
            text += Math.round(at.x) + "," + Math.round(at.y) + "," + Math.round(child.width) + ";" + places(child);
        }
        return text;
    }
    function drag(from, to, x, y) {
        var end = to.mapToItem(testCase, x, y);
        var start = from.mapToItem(testCase, from.width / 2, from.height / 2);
        mousePress(testCase, start.x, start.y);
        for (var i = 1; i <= 8; i++) {
            mouseMove(testCase, start.x + (end.x - start.x) * i / 8, start.y + (end.y - start.y) * i / 8, 5, Qt.LeftButton);
        }
        mouseRelease(testCase, end.x, end.y);
        settle();
    }

    readonly property string start: "next.icon,next.name,next.time,countdown"

    function test_clickSelectsWithoutADialog() {
        compare(types(page), start);
        compare(page.selectedElement, null);
        mouseClick(block(page, "next.time"));
        compare(page.selectedElement.type, "next.time");
        verify(!page.changed, "selecting is not a change");
        verify(page.inspectorProps.length > 0);
    }

    function test_dragWithinARow() {
        var target = block(page, "countdown");
        drag(block(page, "next.icon"), target, target.width - 3, target.height / 2);
        compare(types(page), "next.name,next.time,countdown,next.icon");
        compare(page.selectedElement.type, "next.icon");
        verify(page.changed);
        page.undo();
        compare(types(page), start);
        verify(!page.changed);
        page.redo();
        compare(types(page), "next.name,next.time,countdown,next.icon");
    }

    function test_dragWithinARowRightToLeft() {
        var p = open("ar", "");
        var target = block(p, "countdown");
        drag(block(p, "next.icon"), target, 3, target.height / 2);
        compare(types(p), "next.name,next.time,countdown,next.icon");
    }

    function test_dragToANewRowAndBack() {
        var icon = block(page, "next.icon");
        drag(block(page, "countdown"), icon, icon.width / 2, icon.height + 40);
        compare(types(page), "next.icon,next.name,next.time | countdown");
        drag(block(page, "next.time"), block(page, "countdown"), 3, 10);
        compare(types(page), "next.icon,next.name | next.time,countdown");
        icon = block(page, "next.icon");
        drag(block(page, "next.time"), icon, icon.width / 2, -9);
        compare(types(page), "next.time | next.icon,next.name | countdown");
    }

    // " / " = rows of one column, " + " = the next column, " | " = below.
    function shape(p) {
        return Bands.group(p.currentSections).map(function (b) {
            return b.columns.map(function (c) {
                return c.map(function (r) { return p.currentSections[r].items.map(function (i) { return i.type; }).join(","); }).join(" / ");
            }).join(" + ");
        }).join(" | ");
    }
    function test_columnsByDragging() {
        // The layout from the request: two rows, and a tall block beside both.
        var time = block(page, "next.time");
        drag(block(page, "countdown"), time, time.width / 2, time.height + 40);
        compare(shape(page), "next.icon,next.name,next.time | countdown");
        var name = block(page, "next.name");
        var canvas = find(page, function (c) { return c.sideSlot !== undefined; });
        var at = name.mapToItem(canvas, 0, 5);
        drag(block(page, "next.icon"), canvas, canvas.width - 9, at.y);
        compare(shape(page), "next.name,next.time + next.icon | countdown");
        name = block(page, "next.name");
        var row = name.mapToItem(canvas, 5, name.height + 9);
        drag(block(page, "countdown"), canvas, row.x, row.y);
        compare(shape(page), "next.name,next.time / countdown + next.icon");
        compare(page.selectedElement.type, "countdown");
        var icon = block(page, "next.icon");
        name = block(page, "next.name");
        verify(icon.parent.parent.height > name.parent.parent.height * 1.8, "the single block spans both rows");
        page.undo();
        compare(shape(page), "next.name,next.time + next.icon | countdown");
    }
    function test_columnsByDraggingRightToLeft() {
        page = open("ar", "");
        var canvas = find(page, function (c) { return c.sideSlot !== undefined; });
        var at = block(page, "next.name").mapToItem(canvas, 0, 8);
        drag(block(page, "next.icon"), canvas, 9, at.y);
        compare(shape(page), "next.name,next.time,countdown + next.icon");
    }
    function test_columnsByButtons() {
        page.applyPreset("nextPrayer");
        page.setSurface("full");
        page.applyPreset("nextPrayer");
        var before = shape(page);
        page.selectRow(1);
        page.moveBeside();
        verify(page.inColumns);
        page.setColumnProp("colWidth", 90);
        page.setColumnProp("colAlign", "end");
        compare(page.selectedColumn.colWidth, 90);
        page.leaveColumns();
        verify(!page.inColumns);
        compare(shape(page), before);
        compare(page.selectedRow.colWidth, undefined);
    }
    function test_textPosition() {
        page.setSurface("full");
        page.applyPreset("sideBySide");
        var dua = page.currentSections.length - 1;
        page.selectItem(dua, 0);
        page.setStyle("align", "center");
        compare(JSON.parse(page.cfg_layoutJson).surfaces.full.sections[dua].items[0].style.align, "center");
        page.setStyle("align", undefined);
        verify(!page.selectedElement.style || page.selectedElement.style.align === undefined);
    }

    function test_onlyOptionsThatDoSomething() {
        page.selectItem(0, 1);
        verify(page.inspectorProps.some(function (p) { return p.key === "emphasis"; }));
        page.setStyle("color", "#ff0000");
        verify(!page.inspectorProps.some(function (p) { return p.key === "emphasis"; }), "an own color replaces the named one");
    }

    function test_dragFromTheAddTab() {
        var tabs = find(page, function (c) { return c.addItem !== undefined && c.count === 3; });
        tabs.currentIndex = 1;
        wait(100);
        var tile = find(page, function (c) { return c.visible && c.clicked !== undefined && c.modelData && c.modelData.type === "next.icon"; });
        verify(tile !== null);
        drag(tile, block(page, "next.time"), 3, 10);
        compare(types(page), "next.icon,next.name,next.icon,next.time,countdown");
        compare(page.selectedIndex, 2);
    }

    function test_dropOutsideChangesNothing() {
        drag(block(page, "countdown"), testCase, 400, 20);
        compare(types(page), start);
        verify(!page.changed);
    }

    function test_addRemoveDuplicateStep() {
        page.addElement("hijri.date");
        compare(types(page), start + ",hijri.date");
        compare(page.selectedElement.type, "hijri.date");
        page.step(1);
        compare(types(page), start + " | hijri.date");
        page.step(-1);
        compare(types(page), start + ",hijri.date");
        page.duplicateItem(0, 0);
        compare(page.selectedIndex, 1);
        page.removeItem(0, 1);
        compare(types(page), start + ",hijri.date");
        compare(page.selectedElement, null);
        page.setSurface("full");
        page.addElement("prayer.list");
        compare(page.selectedRow.align, "stretch");
    }

    function test_exactValues() {
        page.selectItem(0, 1);
        var controls = page.inspectorProps;
        page.setItemProp("size", 23);
        page.setItemProp("size", 24);
        compare(page.selectedElement.props.size, 24);
        verify(page.inspectorProps === controls || JSON.stringify(page.inspectorProps) === JSON.stringify(controls));
        page.undo();
        verify(page.selectedElement.props.size !== 23, "one slider drag is one step");
        page.setStyle("before", 7);
        compare(page.selectedElement.style.before, 7);
        page.setStyle("before", undefined);
        verify(!page.selectedElement.style);
        page.selectRow(0);
        page.setRowProp("gap", 11);
        compare(page.selectedRow.gap, 11);
        page.setSurfaceProp("spacing", 3);
        compare(page.currentLayout.spacing, 3);
    }

    function test_savedAndNotApplied() {
        page.applyPreset("minimal");
        compare(page.currentPresetName, "minimal");
        compare(page.savedPresetName, "nextPrayer");
        verify(page.changed);
        page.saveConfig();
        verify(!page.changed);
        compare(page.savedPresetName, "minimal");
        page.applyPreset("hero");
        page.backToSaved();
        compare(page.currentPresetName, "minimal");
        verify(!page.changed);
        page.undo();
        compare(page.currentPresetName, "hero", "going back can be undone");
    }

    function test_surfacesAreSeparate() {
        page.applyPreset("minimal");
        page.setSurface("full");
        compare(page.currentPresetName, "nextPrayer");
        compare(page.selectedSection, -1);
    }

    function test_previewLanguageDoesNotChangeSettings() {
        var before = page.cfg_layoutJson;
        page.otherLanguage = true;
        compare(page.l10n.lang, "ar");
        compare(page.cfg_layoutJson, before);
    }

    function test_corruptJson() {
        var p = open("en", "{not valid json");
        compare(types(p), start);
        verify(!p.changed);
    }
}
