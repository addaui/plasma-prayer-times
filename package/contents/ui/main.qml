import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.notification
import "code/PrayerEngine.js" as PrayerEngine
import "code/L10n.js" as L10n
import "code/LayoutModel.js" as LayoutModel
import "code/Notifications.js" as Notifications
import "code/Duas.js" as Duas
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
            root.checkDua(previousMs, tickMs);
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

    // ---- Athan ----
    property string athanPrayer: "" // set while it plays
    property QtObject athanNotification: null
    Loader {
        id: athan
        active: false
        source: "AthanPlayer.qml"
        Binding { target: athan.item; property: "volume"; value: root.cfg.athanVolume; when: athan.item !== null }
        Connections {
            target: athan.item
            function onFinished() {
                root.endAthan();
                if (root.cfg.athanDua) {
                    root.notifyDua(Duas.AFTER_ATHAN, "notify.afterAthan");
                }
            }
            function onErrorChanged() {
                if (athan.item.error.length > 0) {
                    console.warn("Prayer Times: the athan recording could not be played:", athan.item.error);
                    root.athanFailed(root.athanPrayer);
                }
            }
        }
    }
    // Without sound, still say that the time has come.
    function athanFailed(name) {
        endAthan();
        sendNotification(l10n.template("notify.atTitle", { prayer: name }), l10n.t("notify.atBody"));
    }
    Component {
        id: athanNotificationComponent
        Notification {
            id: playing
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "preferences-system-time"
            flags: Notification.Persistent
            autoDelete: false
            property string stopText
            actions: NotificationAction {
                label: playing.stopText
                onActivated: root.stopAthan()
            }
        }
    }
    function startAthan(file, name) {
        endAthan();
        athan.active = true;
        if (!athan.item) {
            console.warn("Prayer Times: Qt Multimedia is not installed, so the athan cannot play");
            athanFailed(name);
            return;
        }
        athanPrayer = name;
        athanNotification = athanNotificationComponent.createObject(root, {
            title: l10n.template("notify.atTitle", { prayer: name }),
            text: l10n.t("notify.atBody"),
            stopText: l10n.t("athan.stop")
        });
        athanNotification.sendEvent();
        athan.item.play(file);
    }
    function stopAthan() {
        if (athan.item) {
            athan.item.stop();
        }
        endAthan();
    }
    function endAthan() {
        athanPrayer = "";
        if (athanNotification) {
            var old = athanNotification;
            athanNotification = null;
            old.close();
            old.destroy(1000);
        }
    }

    // ---- Duas ----
    function notifyDua(dua, titleKey) {
        var arabic = l10n.lang === "ar";
        sendNotification(l10n.t(titleKey), (arabic ? dua.ar : dua.en) + "\n" + (arabic ? dua.sourceAr : dua.sourceEn));
    }
    function checkDua(previousMs, nowMs) {
        var dua = Duas.due(nowMs, previousMs, { enabled: cfg.duaEnabled, count: cfg.duaPerDay, from: cfg.duaFrom, to: cfg.duaTo });
        if (dua) {
            notifyDua(dua, "notify.duaTitle");
        }
    }

    function checkNotifications(previousMs, nowMs) {
        if (!cfg.notificationsEnabled && !cfg.athanEnabled) {
            return;
        }
        var current = PrayerEngine.computeState(nowMs, engineConfig);
        if (!current.isValid) {
            return;
        }
        var events = Notifications.dueEvents(nowMs, previousMs, current, {
            enabled: true,
            atTime: cfg.athanEnabled || cfg.notifyAtPrayer !== false,
            preMinutes: cfg.notificationsEnabled ? cfg.notifyPreMinutes : 0
        });
        for (var i = 0; i < events.length; i++) {
            var event = events[i];
            var key = Notifications.eventKey(event);
            if (root.firedNotifications[key]) {
                continue;
            }
            root.firedNotifications[key] = true;
            var athanFile = Notifications.athanFor([event], nowMs, {
                enabled: cfg.athanEnabled, file: cfg.athanFile, fajrFile: cfg.athanFajrFile, prayers: cfg.athanPrayers.split(",")
            });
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
            } else if (athanFile) {
                root.startAthan(athanFile, name); // brings its own notification, with a stop button
            } else if (cfg.notificationsEnabled && cfg.notifyAtPrayer !== false) {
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

    readonly property bool panelCard: cfg.panelStyle === "card"
    // The card uses the panel's whole thickness instead of its inner margins.
    Plasmoid.constraintHints: panelCard ? Plasmoid.CanFillArea : Plasmoid.NoHint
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
        card: root.panelCard
        art: root.cfg.panelArt
        padding: root.cfg.panelPadding
        paddingEdge: root.cfg.panelPaddingEdge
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
        athanText: root.athanPrayer ? root.l10n.template("athan.playing", { prayer: root.athanPrayer }) : ""
        onStopAthanRequested: root.stopAthan()
    }
}
