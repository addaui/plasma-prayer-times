import QtQuick
import "../code/L10n.js" as L10n
import "../code/SettingsText.js" as SettingsText

// The language of a settings page, and its texts through tr().
QtObject {
    property string settingsMode: "widget"
    property string widgetMode: "system"
    readonly property var uiLanguages: {
        var loc = Qt.locale();
        return loc && loc.uiLanguages && loc.uiLanguages.length > 0 ? loc.uiLanguages : [loc && loc.name ? loc.name : "en"];
    }
    readonly property string lang: SettingsText.languageFor(settingsMode, widgetMode, uiLanguages)
    readonly property bool isRtl: L10n.isRtl(lang)
    function tr(text, values) {
        return SettingsText.translate(lang, text, values);
    }
}
