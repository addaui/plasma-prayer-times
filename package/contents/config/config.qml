import QtQuick
import org.kde.plasma.configuration
import org.kde.plasma.plasmoid
import "../ui/code/SettingsText.js" as SettingsText

ConfigModel {
    id: model
    // The page names follow the widget's settings language, like the pages.
    readonly property string lang: SettingsText.languageFor(Plasmoid.configuration.settingsLanguage, Plasmoid.configuration.languageMode, Qt.locale().uiLanguages)

    ConfigCategory {
        name: SettingsText.translate(model.lang, "General")
        icon: "preferences-system"
        source: "config/configGeneral.qml"
    }
    ConfigCategory {
        name: SettingsText.translate(model.lang, "Appearance")
        icon: "preferences-desktop-color"
        source: "config/configAppearance.qml"
    }
    ConfigCategory {
        name: SettingsText.translate(model.lang, "Layout")
        icon: "view-grid-symbolic"
        source: "config/configLayout.qml"
    }
    ConfigCategory {
        name: SettingsText.translate(model.lang, "Athan and reminders")
        icon: "notifications"
        source: "config/configReminders.qml"
    }
}
