import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.notification
import "../code/PrayerEngine.js" as PrayerEngine
import "../code/L10n.js" as L10n
import "../code/L10nEn.js" as L10nEn
import "../code/CityPresets.js" as CityPresets

KCM.SimpleKCM {
    id: page

    property string cfg_languageMode: "system"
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
    property bool cfg_notificationsEnabled: false
    property bool cfg_notifyAtPrayer: true
    property int cfg_notifyPreMinutes: 10

    property bool showAdvancedLocation: false
    property bool showAdjustments: false

    readonly property var uiLanguages: {
        var loc = Qt.locale();
        if (loc && loc.uiLanguages && loc.uiLanguages.length > 0) {
            return loc.uiLanguages;
        }
        return [loc && loc.name ? loc.name : "en"];
    }
    readonly property string systemLang: L10n.resolveLanguage("system", uiLanguages)
    readonly property var languageModel: [
        { value: "system", text: "Follow System — " + (systemLang === "ar" ? "العربية" : "English") },
        { value: "ar", text: "العربية" },
        { value: "en", text: "English" }
    ]
    readonly property var methodModel: {
        var out = [];
        for (var i = 0; i < PrayerEngine.METHODS.length; i++) {
            var id = PrayerEngine.METHODS[i];
            out.push({ value: id, text: L10nEn.strings["method." + id] || id });
        }
        return out;
    }
    readonly property var madhabModel: [
        { value: "shafi", text: "Shafi'i (earlier Asr)" },
        { value: "hanafi", text: "Hanafi (later Asr)" }
    ]
    readonly property var digitsModel: [
        { value: "auto", text: "Follow language" },
        { value: "arabic", text: "Arabic-Indic (٠١٢٣)" },
        { value: "western", text: "Western (0123)" }
    ]
    readonly property var cityModel: {
        var out = [];
        var all = CityPresets.all();
        for (var i = 0; i < all.length; i++) {
            out.push({
                id: all[i].id,
                label: CityPresets.label(all[i], "en"),
                lat: all[i].lat,
                lon: all[i].lon
            });
        }
        out.push({ id: "custom", label: "Custom coordinates…", lat: NaN, lon: NaN });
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
        if (page.cfg_adjFajr !== 0) parts.push("Fajr " + page.signed(page.cfg_adjFajr));
        if (page.cfg_adjSunrise !== 0) parts.push("Sunrise " + page.signed(page.cfg_adjSunrise));
        if (page.cfg_adjDhuhr !== 0) parts.push("Dhuhr " + page.signed(page.cfg_adjDhuhr));
        if (page.cfg_adjAsr !== 0) parts.push("Asr " + page.signed(page.cfg_adjAsr));
        if (page.cfg_adjMaghrib !== 0) parts.push("Maghrib " + page.signed(page.cfg_adjMaghrib));
        if (page.cfg_adjIsha !== 0) parts.push("Isha " + page.signed(page.cfg_adjIsha));
        return parts.length === 0 ? "None" : parts.join(", ");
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
        latitudeField.text = entry.lat.toFixed(4);
        longitudeField.text = entry.lon.toFixed(4);
        page.showAdvancedLocation = false;
    }

    function applyCoordinates(lat, lon) {
        page.cfg_latitude = lat;
        page.cfg_longitude = lon;
        latitudeField.text = lat.toFixed(4);
        longitudeField.text = lon.toFixed(4);
        syncCityCombo();
    }

    Component {
        id: testNotificationComponent
        Notification {
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "preferences-system-time"
            autoDelete: true
        }
    }

    function sendTestNotification() {
        var lang = L10n.resolveLanguage(page.cfg_languageMode, page.uiLanguages);
        var l10n = L10n.make(lang, page.cfg_digitStyle, page.cfg_use24Hour);
        var notification = testNotificationComponent.createObject(page);
        if (!notification) {
            return;
        }
        notification.title = l10n.t("notify.testTitle");
        notification.text = l10n.t("notify.testBody");
        notification.sendEvent();
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: languageCombo
            Kirigami.FormData.label: "Language:"
            model: page.languageModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.languageModel, page.cfg_languageMode)
            onActivated: page.cfg_languageMode = currentValue
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Location"
            font.bold: true
        }

        QQC2.ComboBox {
            id: cityCombo
            Kirigami.FormData.label: "City:"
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
                ? "Using custom coordinates. Prayer times use your device's local time zone."
                : "Choose the nearest city. Prayer times use your device's local time zone; no network or location service is used."
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: "Advanced:"
            text: "Custom coordinates or a custom label"
            checked: page.showAdvancedLocation
            onClicked: page.showAdvancedLocation = checked
        }

        QQC2.TextField {
            visible: page.showAdvancedLocation
            Kirigami.FormData.label: "Label:"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            text: page.cfg_locationName
            placeholderText: "Automatic city name"
            onEditingFinished: page.cfg_locationName = text
        }

        RowLayout {
            visible: page.showAdvancedLocation
            Kirigami.FormData.label: "Coordinates:"
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: latitudeField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                text: page.cfg_latitude.toFixed(4)
                placeholderText: "Latitude"
                validator: DoubleValidator { bottom: -90; top: 90; decimals: 6; notation: DoubleValidator.StandardNotation }
                onEditingFinished: {
                    var v = parseFloat(text);
                    if (isFinite(v) && v >= -90 && v <= 90) {
                        page.applyCoordinates(v, page.cfg_longitude);
                    } else {
                        text = page.cfg_latitude.toFixed(4);
                    }
                }
            }
            QQC2.TextField {
                id: longitudeField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                text: page.cfg_longitude.toFixed(4)
                placeholderText: "Longitude"
                validator: DoubleValidator { bottom: -180; top: 180; decimals: 6; notation: DoubleValidator.StandardNotation }
                onEditingFinished: {
                    var v = parseFloat(text);
                    if (isFinite(v) && v >= -180 && v <= 180) {
                        page.applyCoordinates(page.cfg_latitude, v);
                    } else {
                        text = page.cfg_longitude.toFixed(4);
                    }
                }
            }
            QQC2.Button {
                text: "Use Makkah"
                onClicked: {
                    page.cfg_locationName = "";
                    page.applyCoordinates(21.4225, 39.8262);
                }
            }
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Calculation"
            font.bold: true
        }

        QQC2.ComboBox {
            id: methodCombo
            Kirigami.FormData.label: "Method:"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            model: page.methodModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.methodModel, page.cfg_method)
            onActivated: page.cfg_method = currentValue
        }

        QQC2.ComboBox {
            id: madhabCombo
            Kirigami.FormData.label: "Asr madhab:"
            model: page.madhabModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.madhabModel, page.cfg_madhab)
            onActivated: page.cfg_madhab = currentValue
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Display"
            font.bold: true
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: "Clock:"
            text: "Use 24-hour time (15:47 instead of 3:47 PM)"
            checked: page.cfg_use24Hour
            onClicked: page.cfg_use24Hour = checked
        }

        QQC2.ComboBox {
            id: digitsCombo
            Kirigami.FormData.label: "Digits:"
            model: page.digitsModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.digitsModel, page.cfg_digitStyle)
            onActivated: page.cfg_digitStyle = currentValue
        }

        QQC2.SpinBox {
            Kirigami.FormData.label: "Hijri date offset:"
            from: -2
            to: 2
            editable: true
            value: page.cfg_hijriOffset
            onValueModified: page.cfg_hijriOffset = value
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Prayer adjustments"
            font.bold: true
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: "Adjustments:"
            text: "Fine-tune prayer times (minutes)"
            checked: page.showAdjustments
            onClicked: page.showAdjustments = checked
        }

        QQC2.Label {
            visible: !page.showAdjustments
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: "Current: " + page.adjustmentSummary + ". Open this only if your local mosque's timetable differs by a few minutes."
        }

        QQC2.Label {
            visible: page.showAdjustments
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: "Positive values move a prayer later; negative values move it earlier."
        }

        GridLayout {
            visible: page.showAdjustments
            columns: 2
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            QQC2.Label { text: "Fajr" }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjFajr; onValueModified: page.cfg_adjFajr = value }
            QQC2.Label { text: "Sunrise" }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjSunrise; onValueModified: page.cfg_adjSunrise = value }
            QQC2.Label { text: "Dhuhr" }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjDhuhr; onValueModified: page.cfg_adjDhuhr = value }
            QQC2.Label { text: "Asr" }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjAsr; onValueModified: page.cfg_adjAsr = value }
            QQC2.Label { text: "Maghrib" }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjMaghrib; onValueModified: page.cfg_adjMaghrib = value }
            QQC2.Label { text: "Isha" }
            QQC2.SpinBox { from: -30; to: 30; editable: true; value: page.cfg_adjIsha; onValueModified: page.cfg_adjIsha = value }
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Notifications"
            font.bold: true
        }

        QQC2.CheckBox {
            Kirigami.FormData.label: "Reminders:"
            text: "Enable desktop notifications"
            checked: page.cfg_notificationsEnabled
            onClicked: page.cfg_notificationsEnabled = checked
        }

        QQC2.Label {
            visible: !page.cfg_notificationsEnabled
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: "Get a notification when a prayer time enters, and optionally a few minutes before."
        }

        QQC2.CheckBox {
            visible: page.cfg_notificationsEnabled
            Kirigami.FormData.label: "At prayer time:"
            text: "Notify when a prayer time enters (not sunrise)"
            checked: page.cfg_notifyAtPrayer
            onClicked: page.cfg_notifyAtPrayer = checked
        }

        QQC2.SpinBox {
            visible: page.cfg_notificationsEnabled
            Kirigami.FormData.label: "Before prayer (minutes):"
            from: 0
            to: 60
            stepSize: 5
            editable: true
            value: page.cfg_notifyPreMinutes
            onValueModified: page.cfg_notifyPreMinutes = value
        }

        QQC2.Label {
            visible: page.cfg_notificationsEnabled
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: "0 turns the pre-reminder off. Notifications respect Do Not Disturb and are only sent while the widget is running."
        }

        RowLayout {
            visible: page.cfg_notificationsEnabled
            Kirigami.FormData.label: "Test:"
            QQC2.Button {
                text: "Send test notification"
                onClicked: page.sendTestNotification()
            }
        }
    }
}
