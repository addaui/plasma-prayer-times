import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.notification
import "../code/L10n.js" as L10n
import "../code/Duas.js" as Duas

KCM.SimpleKCM {
    id: page

    property string cfg_languageMode: "system"
    property string cfg_settingsLanguage: "widget"
    property string cfg_digitStyle: "auto"
    property bool cfg_use24Hour: false
    property bool cfg_notificationsEnabled: false
    property bool cfg_notifyAtPrayer: true
    property int cfg_notifyPreMinutes: 10
    property bool cfg_athanEnabled: false
    property string cfg_athanFile: ""
    property string cfg_athanFajrFile: ""
    property real cfg_athanVolume: 0.8
    property string cfg_athanPrayers: "fajr,dhuhr,asr,maghrib,isha"
    property bool cfg_athanDua: true
    property bool cfg_duaEnabled: false
    property int cfg_duaPerDay: 3
    property int cfg_duaFrom: 8
    property int cfg_duaTo: 22

    readonly property var names: L10n.make(texts.lang, "auto", cfg_use24Hour)
    readonly property var widgetL10n: L10n.make(L10n.resolveLanguage(cfg_languageMode, texts.uiLanguages), cfg_digitStyle, cfg_use24Hour)
    readonly property bool playing: player.item !== null && player.item.playing

    function tr(text, values) {
        return texts.tr(text, values);
    }
    function fileName(path) {
        return decodeURIComponent(path.substring(path.lastIndexOf("/") + 1));
    }
    function setPrayer(id, on) {
        var chosen = cfg_athanPrayers.split(",");
        cfg_athanPrayers = ["fajr", "dhuhr", "asr", "maghrib", "isha"].filter(function (p) {
            return p === id ? on : chosen.indexOf(p) >= 0;
        }).join(",");
    }
    function listen(file) {
        player.active = true;
        if (player.item) {
            player.item.play(file);
        }
    }
    function notify(title, text) {
        var notification = notificationComponent.createObject(page);
        notification.title = title;
        notification.text = text;
        notification.sendEvent();
    }
    function hourText(hour) {
        return names.time(new Date(2026, 0, 1, hour % 24).getTime());
    }

    SettingsLanguage {
        id: texts
        settingsMode: page.cfg_settingsLanguage
        widgetMode: page.cfg_languageMode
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
    Loader {
        id: player
        active: false
        source: "../AthanPlayer.qml"
        Binding { target: player.item; property: "volume"; value: page.cfg_athanVolume; when: player.item !== null }
    }
    FileDialog {
        id: dialog
        property bool forFajr: false
        title: page.tr("Choose an audio file")
        nameFilters: ["Audio (*.mp3 *.ogg *.oga *.opus *.m4a *.aac *.flac *.wav *.webm)"]
        onAccepted: {
            if (forFajr) {
                page.cfg_athanFajrFile = selectedFile.toString();
            } else {
                page.cfg_athanFile = selectedFile.toString();
            }
        }
    }

    component Section: QQC2.Label {
        Kirigami.FormData.isSection: true
        font.bold: true
    }
    component Note: QQC2.Label {
        Layout.maximumWidth: Kirigami.Units.gridUnit * 26
        wrapMode: Text.WordWrap
        opacity: 0.75
        font: Kirigami.Theme.smallFont
    }
    component Recording: RowLayout {
        id: recording
        property string file
        property string empty
        property bool forFajr: false
        signal cleared()
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            text: recording.file ? page.fileName(recording.file) : recording.empty
            elide: Text.ElideMiddle
            opacity: recording.file ? 1 : 0.7
        }
        QQC2.Button {
            text: page.tr("Browse…")
            onClicked: {
                dialog.forFajr = recording.forFajr;
                dialog.open();
            }
        }
        QQC2.ToolButton {
            visible: recording.file.length > 0
            icon.name: "edit-clear-symbolic"
            text: page.tr("Clear")
            display: QQC2.AbstractButton.IconOnly
            onClicked: recording.cleared()
            QQC2.ToolTip.visible: hovered
            QQC2.ToolTip.text: text
        }
        QQC2.Button {
            visible: recording.file.length > 0
            text: page.playing ? page.tr("Stop") : page.tr("Listen")
            icon.name: page.playing ? "media-playback-stop-symbolic" : "media-playback-start-symbolic"
            onClicked: page.playing ? player.item.stop() : page.listen(recording.file)
        }
    }

    Kirigami.FormLayout {
        LayoutMirroring.enabled: texts.isRtl
        LayoutMirroring.childrenInherit: true

        Section { text: page.tr("Athan") }
        QQC2.CheckBox {
            Kirigami.FormData.label: page.tr("Athan:")
            text: page.tr("Play the athan when a prayer time enters")
            checked: page.cfg_athanEnabled
            onToggled: page.cfg_athanEnabled = checked
        }
        Flow {
            visible: page.cfg_athanEnabled
            Kirigami.FormData.label: page.tr("Prayers:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            spacing: Kirigami.Units.largeSpacing
            Repeater {
                model: ["fajr", "dhuhr", "asr", "maghrib", "isha"]
                QQC2.CheckBox {
                    required property string modelData
                    text: page.names.t("prayer." + modelData)
                    checked: page.cfg_athanPrayers.split(",").indexOf(modelData) >= 0
                    onToggled: page.setPrayer(modelData, checked)
                }
            }
        }
        Recording {
            visible: page.cfg_athanEnabled
            Kirigami.FormData.label: page.tr("Recording:")
            file: page.cfg_athanFile
            empty: page.tr("None")
            onCleared: page.cfg_athanFile = ""
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            visible: page.cfg_athanEnabled && page.cfg_athanFile.length === 0
            type: Kirigami.MessageType.Warning
            text: page.tr("No recording chosen, so the athan stays silent. Pick an audio file from your computer.")
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            visible: page.cfg_athanEnabled && (player.status === Loader.Error || (player.item !== null && player.item.error.length > 0))
            type: Kirigami.MessageType.Error
            text: player.item ? page.tr("This recording could not be played: {error}", { error: player.item.error })
                : page.tr("Sound is not available because Qt Multimedia is not installed.")
        }
        Recording {
            visible: page.cfg_athanEnabled
            Kirigami.FormData.label: page.tr("Fajr recording:")
            forFajr: true
            file: page.cfg_athanFajrFile
            empty: page.tr("Same recording as the others")
            onCleared: page.cfg_athanFajrFile = ""
        }
        RowLayout {
            visible: page.cfg_athanEnabled
            Kirigami.FormData.label: page.tr("Volume:")
            QQC2.Slider {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 1
                value: page.cfg_athanVolume
                onMoved: page.cfg_athanVolume = value
            }
            QQC2.Label { text: Math.round(page.cfg_athanVolume * 100) + "%" }
        }
        QQC2.CheckBox {
            visible: page.cfg_athanEnabled
            Kirigami.FormData.label: page.tr("Afterwards:")
            text: page.tr("Show the dua after the athan")
            checked: page.cfg_athanDua
            onToggled: page.cfg_athanDua = checked
        }
        Note {
            visible: page.cfg_athanEnabled
            text: page.tr("You can stop the athan from its notification or from the popup. It plays only while the widget is running, and not if the computer wakes up long after the prayer began.")
        }

        Section { text: page.tr("Prayer notifications") }
        QQC2.CheckBox {
            Kirigami.FormData.label: page.tr("Reminders:")
            text: page.tr("Show desktop notifications")
            checked: page.cfg_notificationsEnabled
            onToggled: page.cfg_notificationsEnabled = checked
        }
        QQC2.CheckBox {
            visible: page.cfg_notificationsEnabled
            Kirigami.FormData.label: page.tr("At prayer time:")
            text: page.tr("Notify when a prayer time enters")
            checked: page.cfg_notifyAtPrayer
            onToggled: page.cfg_notifyAtPrayer = checked
        }
        QQC2.SpinBox {
            visible: page.cfg_notificationsEnabled
            Kirigami.FormData.label: page.tr("Before prayer (minutes):")
            from: 0
            to: 60
            editable: true
            value: page.cfg_notifyPreMinutes
            onValueModified: page.cfg_notifyPreMinutes = value
        }
        Note {
            visible: page.cfg_notificationsEnabled
            text: page.tr("0 turns the early reminder off.")
        }
        QQC2.Button {
            visible: page.cfg_notificationsEnabled
            Kirigami.FormData.label: page.tr("Test:")
            text: page.tr("Send test notification")
            onClicked: page.notify(page.widgetL10n.t("notify.testTitle"), page.widgetL10n.t("notify.testBody"))
        }

        Section { text: page.tr("Dua reminders") }
        QQC2.CheckBox {
            Kirigami.FormData.label: page.tr("Duas:")
            text: page.tr("Show a random dua during the day")
            checked: page.cfg_duaEnabled
            onToggled: page.cfg_duaEnabled = checked
        }
        QQC2.SpinBox {
            visible: page.cfg_duaEnabled
            Kirigami.FormData.label: page.tr("Each day:")
            from: 1
            to: 12
            value: page.cfg_duaPerDay
            onValueModified: page.cfg_duaPerDay = value
        }
        RowLayout {
            visible: page.cfg_duaEnabled
            Kirigami.FormData.label: page.tr("Between:")
            component Hour: QQC2.SpinBox {
                textFromValue: function (v) { return page.hourText(v); }
            }
            Hour { from: 0; to: 23; value: page.cfg_duaFrom; onValueModified: page.cfg_duaFrom = value }
            QQC2.Label { text: page.tr("and") }
            Hour { from: 1; to: 24; value: page.cfg_duaTo; onValueModified: page.cfg_duaTo = value }
        }
        QQC2.Label {
            visible: page.cfg_duaEnabled && page.cfg_duaTo <= page.cfg_duaFrom
            color: Kirigami.Theme.negativeTextColor
            text: page.tr("Choose an end time after the start time.")
        }
        QQC2.Button {
            visible: page.cfg_duaEnabled
            text: page.tr("Show one now")
            onClicked: {
                var dua = Duas.LIST[Math.floor(Math.random() * Duas.LIST.length)];
                var arabic = page.widgetL10n.lang === "ar";
                page.notify(page.widgetL10n.t("notify.duaTitle"), (arabic ? dua.ar : dua.en) + "\n" + (arabic ? dua.sourceAr : dua.sourceEn));
            }
        }
        Note {
            text: page.tr("The moments are random and differ every day. The duas come from the Quran and from authentic hadiths, each with its source. You can also add a Dua block to the popup on the Layout page.")
        }
    }
}
