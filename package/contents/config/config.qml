import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-system"
        source: "config/configGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Layout")
        icon: "view-grid-symbolic"
        source: "config/configLayout.qml"
    }
    ConfigCategory {
        name: i18n("Appearance")
        icon: "preferences-desktop-color"
        source: "config/configAppearance.qml"
    }
}
