import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.notification
import "code/PrayerEngine.js" as PrayerEngine
import "code/L10n.js" as L10n
import "code/LayoutModel.js" as LayoutModel
import "code/Notifications.js" as Notifications
import "code/CityPresets.js" as CityPresets

PlasmoidItem {
    id: root

    readonly property var cfg: plasmoid.configuration
    property double lastTickMs: 0
    property var firedNotifications: ({})
    readonly property var uiLanguages: {
        var loc = Qt.locale();
        if (loc && loc.uiLanguages && loc.uiLanguages.length > 0) {
            return loc.uiLanguages;
        }
        if (loc && loc.name) {
            return [loc.name];
        }
        if (Qt.uiLanguage) {
            return [Qt.uiLanguage];
        }
        return [];
    }
    readonly property string resolvedLanguage: L10n.resolveLanguage(cfg.languageMode, uiLanguages)
    readonly property var l10n: L10n.make(resolvedLanguage, cfg.digitStyle, cfg.use24Hour)

    property date now: new Date()

    readonly property var matchedCity: CityPresets.find(cfg.latitude, cfg.longitude)
    readonly property var engineConfig: ({
        locationName: matchedCity ? CityPresets.name(matchedCity, root.resolvedLanguage) : (cfg.locationName || l10n.t("myLocation")),
        latitude: cfg.latitude,
        longitude: cfg.longitude,
        method: cfg.method,
        madhab: cfg.madhab,
        hijriOffset: cfg.hijriOffset,
        adjustments: {
            fajr: cfg.adjFajr,
            sunrise: cfg.adjSunrise,
            dhuhr: cfg.adjDhuhr,
            asr: cfg.adjAsr,
            maghrib: cfg.adjMaghrib,
            isha: cfg.adjIsha
        }
    })
    readonly property var prayerState: PrayerEngine.computeState(now.getTime(), engineConfig)
    readonly property var layoutDoc: LayoutModel.load(cfg.layoutJson)

    readonly property var appearanceCfg: ({
        fontFamily: cfg.fontFamily || "",
        fontScale: cfg.fontScale,
        colorSource: cfg.colorSource,
        customTheme: cfg.customTheme,
        themeLayout: cfg.themeLayout,
        backgroundMode: cfg.backgroundMode,
        backgroundImage: cfg.backgroundImage || "",
        backgroundDim: cfg.backgroundDim
    })

    FontBundle {
        id: bundledFonts
    }

    ThemeTokens {
        id: theme
        appearance: root.appearanceCfg
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: root.resolvedLanguage
    }

    Component {
        id: notificationComponent
        Notification {
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "preferences-system-time"
            autoDelete: true
        }
    }

    Component.onCompleted: {
        root.lastTickMs = Date.now();
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var tickMs = Date.now();
            var previousMs = root.lastTickMs > 0 ? root.lastTickMs : tickMs;
            root.lastTickMs = tickMs;
            root.now = new Date(tickMs);
            root.checkNotifications(previousMs, tickMs);
        }
    }

    function toggleExpanded() {
        root.expanded = !root.expanded;
    }

    function openConfiguration() {
        var configureAction = plasmoid.action("configure");
        if (configureAction) {
            configureAction.trigger();
        }
    }

    function prayerErrorText() {
        if (prayerState && prayerState.isValid) {
            return "";
        }
        var code = prayerState ? prayerState.error : "";
        var key = (code === "invalid_times" || code === "invalid_location" || code === "invalid_date") ? code : "generic";
        return l10n.t("status." + key);
    }

    function sendNotification(title, text) {
        var notification = notificationComponent.createObject(root);
        if (!notification) {
            return;
        }
        notification.title = title;
        notification.text = text;
        notification.sendEvent();
    }

    function checkNotifications(previousMs, nowMs) {
        if (!cfg.notificationsEnabled) {
            return;
        }
        var current = PrayerEngine.computeState(nowMs, engineConfig);
        if (!current.isValid) {
            return;
        }
        var events = Notifications.dueEvents(nowMs, previousMs, current, {
            enabled: true,
            atTime: cfg.notifyAtPrayer !== false,
            preMinutes: cfg.notifyPreMinutes
        });
        for (var i = 0; i < events.length; i++) {
            var event = events[i];
            var key = Notifications.eventKey(event);
            if (root.firedNotifications[key]) {
                continue;
            }
            root.firedNotifications[key] = true;
            var name = l10n.prayer(event.id, {
                isJumuah: event.isFriday && event.id === "dhuhr",
                tomorrow: event.isTomorrow,
                withTomorrowHint: event.isTomorrow
            });
            if (event.kind === "pre") {
                root.sendNotification(
                    l10n.template("notify.preTitle", { prayer: name, duration: l10n.duration(event.preMinutes, false) }),
                    l10n.t("notify.preBody")
                );
            } else {
                root.sendNotification(
                    l10n.template("notify.atTitle", { prayer: name }),
                    l10n.t("notify.atBody")
                );
            }
        }
        if (Object.keys(root.firedNotifications).length > 40) {
            root.firedNotifications = ({});
        }
    }

    function prayerLabel(id, isTomorrow, tomorrowHint) {
        return l10n.prayer(id, {
            isJumuah: prayerState.isFriday && id === "dhuhr",
            tomorrow: isTomorrow === true,
            withTomorrowHint: tomorrowHint !== false
        });
    }

    Plasmoid.backgroundHints: theme.custom
        ? PlasmaCore.Types.NoBackground
        : (PlasmaCore.Types.StandardBackground | PlasmaCore.Types.ConfigurableBackground)
    toolTipMainText: prayerState.isValid
        ? l10n.t("nextPrayer") + ": " + prayerLabel(prayerState.next.id, prayerState.next.isTomorrow, true) + " · " + l10n.time(prayerState.next.time)
        : l10n.t("status.errorTitle")
    toolTipSubText: prayerState.isValid
        ? l10n.countdown(prayerState, "short", true) + " · " + (prayerState.locationName || l10n.t("defaultLocation"))
        : prayerErrorText()

    compactRepresentation: CompactRepresentation {
        layoutDoc: root.layoutDoc
        prayerState: root.prayerState
        tokens: theme
        l10n: root.l10n
        onToggleRequested: root.toggleExpanded()
    }

    fullRepresentation: FullRepresentation {
        layout: root.layoutDoc.surfaces.full
        prayerState: root.prayerState
        tokens: theme
        l10n: root.l10n
        preview: false
        appletMode: true
        onConfigureRequested: root.openConfiguration()
    }
}
