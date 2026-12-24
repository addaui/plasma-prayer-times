import QtQuick
import QtQuick.Window

// Opens every settings page in one language and prints each text that is cut
// off, leaves the window or runs into another text.
//   QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 qml tests/qml/SettingsSweep.qml -- fr
Window {
    id: win
    visible: true
    width: 760
    height: 1500

    readonly property string lang: Qt.application.arguments[Qt.application.arguments.length - 1]
    readonly property var pages: [
        ["configGeneral", { cfg_adjFajr: 3 }, [function (p) { p.showAdvancedLocation = true; p.showAdjustments = true; }]],
        ["configAppearance", { cfg_colorSource: "custom", cfg_customTheme: "layl", cfg_panelStyle: "card" }, [function () {}]],
        ["configLayout", {}, [
            function (p) { p.setSurface("full"); p.selectItem(0, 0); p.fineTuning = true; },
            function (p) { p.selectRow(0); },
            function (p) { p.clearSelection(); },
            function (p) { p.applyPreset("sideBySide"); p.selectItem(4, 0); }
        ]],
        ["configReminders", { cfg_athanEnabled: true, cfg_duaEnabled: true, cfg_notificationsEnabled: true }, [function () {}]]
    ]
    property int page: 0
    property int step: -1
    property int seen: 0
    property var found: ({})

    Loader { id: loader; anchors.fill: parent }

    function texts(item, clip, out) {
        if (!item.visible || item.opacity === 0) {
            return;
        }
        if (item.truncated !== undefined && item.contentWidth !== undefined && String(item.text).length > 0) {
            var align = item.effectiveHorizontalAlignment;
            var x = align === Text.AlignRight ? item.width - item.contentWidth : align === Text.AlignHCenter ? (item.width - item.contentWidth) / 2 : 0;
            var trim = item.contentHeight / Math.max(1, item.lineCount) * 0.24;
            var y = item.verticalAlignment === Text.AlignVCenter ? (item.height - item.contentHeight) / 2 : 0;
            out.push({ text: item.text, cut: item.truncated, box: item.mapToItem(null, x, y + trim, item.contentWidth, item.contentHeight - trim * 2) });
        }
        for (var i = 0; i < item.children.length; i++) {
            texts(item.children[i], clip, out);
        }
    }
    function report(problem) {
        found[pages[page][0] + " | " + problem] = true;
    }
    function inspect() {
        var list = [];
        texts(loader.item, null, list);
        seen += list.length;
        list.forEach(function (a, i) {
            if (a.cut) {
                report("cut off «" + a.text + "»");
            }
            if (a.box.x < -1 || a.box.x + a.box.width > win.width + 1) {
                report("leaves the window «" + a.text + "»");
            }
            list.slice(i + 1).forEach(function (b) {
                if (a.text !== b.text && Math.min(a.box.x + a.box.width, b.box.x + b.box.width) - Math.max(a.box.x, b.box.x) > 1
                        && Math.min(a.box.y + a.box.height, b.box.y + b.box.height) - Math.max(a.box.y, b.box.y) > 1) {
                    report("«" + a.text + "» runs into «" + b.text + "»");
                }
            });
        });
    }
    function open() {
        loader.setSource("../../package/contents/ui/config/" + pages[page][0] + ".qml", Object.assign({ cfg_languageMode: lang }, pages[page][1]));
    }
    Component.onCompleted: open()
    Timer {
        interval: 700
        running: true
        repeat: true
        onTriggered: {
            if (win.step >= 0) {
                win.inspect();
            }
            if (++win.step === win.pages[win.page][2].length) {
                win.step = -1;
                if (++win.page === win.pages.length) {
                    running = false;
                    for (var key in win.found) {
                        console.warn(win.lang + " | " + key);
                    }
                    console.warn(win.lang + " done: " + win.seen + " texts, " + Object.keys(win.found).length + " problems");
                    Qt.quit();
                    return;
                }
                win.open();
                return;
            }
            win.pages[win.page][2][win.step](loader.item);
        }
    }
}
