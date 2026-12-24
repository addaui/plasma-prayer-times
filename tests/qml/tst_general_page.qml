import QtQuick
import QtTest
TestCase {
    name: "GeneralPageLogic"
    function test_citySelection() {
        var comp = Qt.createComponent("../../package/contents/ui/config/configGeneral.qml", Component.PreferSynchronous);
        verify(comp.status === Component.Ready, "compile: " + comp.errorString());
        var page = comp.createObject(null, { width: 700, height: 1000, cfg_languageMode: "en" });
        verify(page !== null);
        compare(page.cfg_latitude, 21.4225);
        compare(page.cityIndex, 0, "Makkah selected by default");
        compare(page.customCity, false);
        // Select Riyadh from the city model.
        var riyadhIndex = -1;
        for (var i = 0; i < page.cityModel.length; i++) if (page.cityModel[i].id === "riyadh") riyadhIndex = i;
        verify(riyadhIndex >= 0);
        page.applyCity(riyadhIndex);
        compare(page.cfg_latitude, 24.7136);
        compare(page.cfg_longitude, 46.6753);
        compare(page.cityIndex, riyadhIndex);
        compare(page.showAdvancedLocation, false);
        // Custom coordinates.
        page.applyCoordinates(10, 10);
        compare(page.customCity, true);
        compare(page.cityIndex, page.cityModel.length - 1);
        // Back to Makkah.
        page.applyCoordinates(21.4225, 39.8262);
        compare(page.cityIndex, 0);
        // Custom entry opens advanced.
        var customIndex = page.cityModel.length - 1;
        page.showAdvancedLocation = false;
        page.applyCity(customIndex);
        compare(page.showAdvancedLocation, true);
        // Adjustments summary reactively lists non-zero entries.
        compare(page.adjustmentSummary, "None");
        page.cfg_adjFajr = 2;
        page.cfg_adjAsr = -3;
        compare(page.adjustmentSummary, "Fajr +2, Asr -3");
        page.destroy();
    }

    function coordinateFields(item, found) {
        for (var i = 0; i < item.children.length; i++) {
            if (item.children[i].wrong !== undefined) found.push(item.children[i]);
            coordinateFields(item.children[i], found);
        }
        return found;
    }

    function test_typedCoordinates() {
        var comp = Qt.createComponent("../../package/contents/ui/config/configGeneral.qml", Component.PreferSynchronous);
        var page = comp.createObject(null, { width: 700, height: 1000, cfg_languageMode: "en", showAdvancedLocation: true });
        var fields = coordinateFields(page, []);
        compare(fields.length, 2);
        function type(field, text) { field.text = text; field.editingFinished(); }
        type(fields[0], "48,8566");
        compare(page.cfg_latitude, 48.8566);
        type(fields[0], "95");
        compare(fields[0].wrong, true);
        compare(page.cfg_latitude, 48.8566, "a wrong latitude is not saved");
        type(fields[1], "2.3522");
        compare(page.cfg_longitude, 2.3522);
        compare(fields[0].text, "95", "the wrong text stays, so it can be corrected");
        page.applyCity(0);
        compare(fields[0].wrong, false);
        compare(fields[0].text, "21.4225");
        page.destroy();
    }
}
