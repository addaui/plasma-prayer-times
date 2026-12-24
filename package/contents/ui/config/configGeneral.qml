import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "../code/PrayerEngine.js" as PrayerEngine
import "../code/L10n.js" as L10n
import "../code/CityPresets.js" as CityPresets

KCM.SimpleKCM {
    id: page

    property string cfg_languageMode: "system"
    property string cfg_settingsLanguage: "widget"
    property string cfg_locationName: ""
    property double cfg_latitude: 21.4225
    property double cfg_longitude: 39.8262
    property string cfg_method: "UmmAlQura"
    property string cfg_madhab: "shafi"
    property bool cfg_use24Hour: false
    property string cfg_digitStyle: "auto"
    property int cfg_hijriOffset: 0
    property int cfg_adjFajr: 0
    property int cfg_adjSunrise: 0
    property int cfg_adjDhuhr: 0
    property int cfg_adjAsr: 0
    property int cfg_adjMaghrib: 0
    property int cfg_adjIsha: 0

    property bool showAdvancedLocation: false
    property bool showAdjustments: false

    readonly property var names: L10n.make(texts.lang, "auto", false)
    readonly property var languages: L10n.supported().map(function (l) { return { value: l.id, text: l.nativeName }; })
    readonly property var languageModel: [
        { value: "system", text: tr("Follow the system ({language})", { language: L10n.catalogFor(L10n.resolveLanguage("system", texts.uiLanguages)).nativeName }) }
    ].concat(languages)
    readonly property var settingsLanguageModel: [
        { value: "widget", text: tr("Same as the widget") }
    ].concat(languages)
    readonly property var methodModel: {
        var out = [];
        for (var i = 0; i < PrayerEngine.METHODS.length; i++) {
            var id = PrayerEngine.METHODS[i];
            out.push({ value: id, text: names.t("method." + id) });
        }
        return out;
    }
    readonly property var madhabModel: [
        { value: "shafi", text: tr("Shafi'i (earlier Asr)") },
        { value: "hanafi", text: tr("Hanafi (later Asr)") }
    ]
    readonly property var digitsModel: [
        { value: "auto", text: tr("Follow language") },
        { value: "arabic", text: tr("Arabic-Indic (٠١٢٣)") },
        { value: "western", text: tr("Western (0123)") }
    ]
    readonly property var cityModel: {
        var out = [];
        var all = CityPresets.all();
        for (var i = 0; i < all.length; i++) {
            out.push({
                id: all[i].id,
                label: CityPresets.label(all[i], texts.lang),
                lat: all[i].lat,
                lon: all[i].lon
            });
        }
        out.push({ id: "custom", label: tr("Custom coordinates…"), lat: NaN, lon: NaN });
        return out;
    }
    readonly property int cityIndex: {
        var city = CityPresets.find(page.cfg_latitude, page.cfg_longitude);
        if (!city) {
            return page.cityModel.length - 1;
        }
        for (var i = 0; i < page.cityModel.length; i++) {
            if (page.cityModel[i].id === city.id) {
                return i;
            }
        }
        return page.cityModel.length - 1;
    }
    readonly property bool customCity: page.cityIndex === page.cityModel.length - 1
    readonly property string adjustmentSummary: {
        var parts = [];
        if (page.cfg_adjFajr !== 0) parts.push(tr("Fajr") + " " + page.signed(page.cfg_adjFajr));
        if (page.cfg_adjSunrise !== 0) parts.push(tr("Sunrise") + " " + page.signed(page.cfg_adjSunrise));
        if (page.cfg_adjDhuhr !== 0) parts.push(tr("Dhuhr") + " " + page.signed(page.cfg_adjDhuhr));
        if (page.cfg_adjAsr !== 0) parts.push(tr("Asr") + " " + page.signed(page.cfg_adjAsr));
        if (page.cfg_adjMaghrib !== 0) parts.push(tr("Maghrib") + " " + page.signed(page.cfg_adjMaghrib));
        if (page.cfg_adjIsha !== 0) parts.push(tr("Isha") + " " + page.signed(page.cfg_adjIsha));
        return parts.length === 0 ? tr("None") : parts.join(", ");
    }

    function signed(value) {
        return (value > 0 ? "+" : "") + value;
    }

    function indexForValue(model, value) {
        if (!model) {
            return 0;
        }
        for (var i = 0; i < model.length; i++) {
            if (model[i].value === value) {
                return i;
            }
        }
        return 0;
    }

    function syncCityCombo() {
        cityCombo.currentIndex = page.cityIndex;
    }

    function applyCity(modelIndex) {
        var entry = page.cityModel[modelIndex];
        if (!entry) {
            return;
        }
        if (entry.id === "custom") {
            page.showAdvancedLocation = true;
            return;
        }
        page.cfg_locationName = "";
        page.cfg_latitude = entry.lat;
        page.cfg_longitude = entry.lon;
        latitudeField.wrong = longitudeField.wrong = false;
        latitudeField.text = entry.lat.toFixed(4);
        longitudeField.text = entry.lon.toFixed(4);
        page.showAdvancedLocation = false;
    }

    function applyCoordinates(lat, lon) {
        page.cfg_latitude = lat;
        page.cfg_longitude = lon;
        if (!latitudeField.wrong) {
            latitudeField.text = lat.toFixed(4);
        }
        if (!longitudeField.wrong) {
            longitudeField.text = lon.toFixed(4);
        }
        syncCityCombo();
    }

    SettingsLanguage {
        id: texts
        settingsMode: page.cfg_settingsLanguage
        widgetMode: page.cfg_languageMode
    }
    function tr(text, values) {
        return texts.tr(text, values);
    }

    Kirigami.FormLayout {
        LayoutMirroring.enabled: texts.isRtl
        LayoutMirroring.childrenInherit: true
        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: page.tr("Languages")
            font.bold: true
        }
        QQC2.ComboBox {
            id: languageCombo
            Kirigami.FormData.label: page.tr("Widget:")
            model: page.languageModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.languageModel, page.cfg_languageMode)
            // A new language rebuilds this list. Doing that during the click on one
            // of its rows crashes Plasma, so the click finishes first.
            onActivated: {
                var value = currentValue;
                Qt.callLater(function () { page.cfg_languageMode = value; });
            }
        }
        QQC2.ComboBox {
            Kirigami.FormData.label: page.tr("These settings:")
            model: page.settingsLanguageModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.settingsLanguageModel, page.cfg_settingsLanguage)
            onActivated: {
                var value = currentValue;
                Qt.callLater(function () { page.cfg_settingsLanguage = value; });
            }
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: page.tr("The window's own buttons, such as Apply, always use the system language.")
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: page.tr("Location")
            font.bold: true
        }

        QQC2.ComboBox {
            id: cityCombo
            Kirigami.FormData.label: page.tr("City:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            model: page.cityModel
            textRole: "label"
            currentIndex: page.cityIndex
            onActivated: page.applyCity(currentIndex)
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: page.customCity
                ? page.tr("Using custom coordinates. Prayer times use your device's local time zone.")
                : page.tr("Choose the nearest city. Prayer times use your device's local time zone; no network or location service is used.")
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: page.tr("Advanced:")
            text: page.tr("Custom coordinates or a custom label")
            checked: page.showAdvancedLocation
            onClicked: page.showAdvancedLocation = checked
        }

        QQC2.TextField {
            visible: page.showAdvancedLocation
            Kirigami.FormData.label: page.tr("Label:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            text: page.cfg_locationName
            placeholderText: page.tr("Automatic city name")
            onEditingFinished: page.cfg_locationName = text
        }

        RowLayout {
            visible: page.showAdvancedLocation
            Kirigami.FormData.label: page.tr("Coordinates:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: latitudeField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                text: page.cfg_latitude.toFixed(4)
                placeholderText: page.tr("Latitude")
                property bool wrong: false
                onTextEdited: wrong = false
                onEditingFinished: {
                    var v = CityPresets.parseCoordinate(text, 90);
                    wrong = isNaN(v);
                    if (!wrong && text !== page.cfg_latitude.toFixed(4)) {
                        page.applyCoordinates(v, page.cfg_longitude);
                    }
                }
            }
            QQC2.TextField {
                id: longitudeField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                text: page.cfg_longitude.toFixed(4)
                placeholderText: page.tr("Longitude")
                property bool wrong: false
                onTextEdited: wrong = false
                onEditingFinished: {
                    var v = CityPresets.parseCoordinate(text, 180);
                    wrong = isNaN(v);
                    if (!wrong && text !== page.cfg_longitude.toFixed(4)) {
                        page.applyCoordinates(page.cfg_latitude, v);
                    }
                }
            }
            QQC2.Button {
                text: page.tr("Use Makkah")
                onClicked: {
                    page.cfg_locationName = "";
                    latitudeField.wrong = longitudeField.wrong = false;
                    page.applyCoordinates(21.4225, 39.8262);
                }
            }
        }

        Kirigami.InlineMessage {
            visible: page.showAdvancedLocation && (latitudeField.wrong || longitudeField.wrong)
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            type: Kirigami.MessageType.Error
            text: page.tr("Enter a latitude from -90 to 90 and a longitude from -180 to 180. Until then, the previous location is used.")
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: page.tr("Calculation")
            font.bold: true
        }

        QQC2.ComboBox {
            id: methodCombo
            Kirigami.FormData.label: page.tr("Method:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            model: page.methodModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.methodModel, page.cfg_method)
            onActivated: page.cfg_method = currentValue
        }

        QQC2.ComboBox {
            id: madhabCombo
            Kirigami.FormData.label: page.tr("Asr madhab:")
            model: page.madhabModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.madhabModel, page.cfg_madhab)
            onActivated: page.cfg_madhab = currentValue
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: page.tr("Display")
            font.bold: true
        }

        QQC2.ComboBox {
            id: digitsCombo
            Kirigami.FormData.label: page.tr("Digits:")
            model: page.digitsModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.digitsModel, page.cfg_digitStyle)
            onActivated: page.cfg_digitStyle = currentValue
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: page.tr("Clock:")
            text: page.tr("Use 24-hour time (15:47 instead of 3:47 PM)")
            checked: page.cfg_use24Hour
            onClicked: page.cfg_use24Hour = checked
        }

        QQC2.SpinBox {
            Kirigami.FormData.label: page.tr("Hijri date offset:")
            from: -2
            to: 2
            editable: true
            value: page.cfg_hijriOffset
            onValueModified: page.cfg_hijriOffset = value
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: page.tr("Prayer adjustments")
            font.bold: true
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: page.tr("Adjustments:")
            text: page.tr("Fine-tune prayer times (minutes)")
            checked: page.showAdjustments
            onClicked: page.showAdjustments = checked
        }

        QQC2.Label {
            visible: !page.showAdjustments
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: page.tr("Current: {summary}. Open this only if your local mosque's timetable differs by a few minutes.", { summary: page.adjustmentSummary })
        }

        QQC2.Label {
            visible: page.showAdjustments
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: page.tr("Positive values move a prayer later; negative values move it earlier.")
        }

        GridLayout {
            visible: page.showAdjustments
            columns: 2
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            QQC2.Label { text: page.tr("Fajr") }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjFajr; onValueModified: page.cfg_adjFajr = value }
            QQC2.Label { text: page.tr("Sunrise") }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjSunrise; onValueModified: page.cfg_adjSunrise = value }
            QQC2.Label { text: page.tr("Dhuhr") }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjDhuhr; onValueModified: page.cfg_adjDhuhr = value }
            QQC2.Label { text: page.tr("Asr") }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjAsr; onValueModified: page.cfg_adjAsr = value }
            QQC2.Label { text: page.tr("Maghrib") }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjMaghrib; onValueModified: page.cfg_adjMaghrib = value }
            QQC2.Label { text: page.tr("Isha") }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjIsha; onValueModified: page.cfg_adjIsha = value }
        }
    }
}
