import QtQuick
import QtQuick.Controls as QQC2
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine

// Themes that draw their own popup, through the day and at awkward sizes.
//   qml tests/qml/SceneHarness.qml -- ufuq            (or sahar, fajr, layl, khatt, zellij, sadu)
//   qml tests/qml/SceneHarness.qml -- ufuq out.png    saves a picture and quits
QQC2.ApplicationWindow {
    id: win
    visible: true
    width: 1760
    height: 1180
    color: "#3a3d42"
    title: "Prayer Times Scene Harness"

    readonly property var args: {
        var list = Qt.application.arguments;
        var at = list.indexOf("--");
        return at >= 0 ? list.slice(at + 1) : list.filter(function (a) { return /^(sahar|fajr|layl|ufuq|khatt|zellij|sadu)$|\.png$/.test(a); });
    }
    readonly property string themeId: args.length > 0 ? args[0] : "ufuq"
    readonly property string output: args.length > 1 ? args[1] : ""

    function stateAt(date) {
        return PrayerEngine.computeState(date.getTime(), {
            latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0
        });
    }

    Ui.FontBundle { id: bundledFonts }
    Timer {
        interval: 2500
        running: win.output.length > 0
        onTriggered: sheet.grabToImage(function (r) { r.saveToFile(win.output); Qt.quit(); }, Qt.size(sheet.width * 1.4, sheet.height * 1.4))
    }

    Flow {
        id: sheet
        anchors.fill: parent
        anchors.margins: 14
        spacing: 14
        Repeater {
            model: [
                { at: new Date(2026, 11, 23, 6, 20), lang: "ar", w: 327 },
                { at: new Date(2026, 11, 23, 11, 40), lang: "ar", w: 327 },
                { at: new Date(2026, 11, 23, 16, 50), lang: "ar", w: 327 },
                { at: new Date(2026, 11, 23, 18, 15), lang: "ar", w: 327 },
                { at: new Date(2026, 11, 23, 21, 30), lang: "en", w: 280 },
                { at: new Date(2026, 11, 23, 16, 50), lang: "en", w: 327, hover: "fajr" },
                { at: new Date(2026, 11, 25, 10, 0), lang: "ar", w: 327, scale: 1.2 },
                { at: new Date(2027, 1, 13, 20, 30), lang: "ar", w: 420, h: 640 },
                { at: new Date(2026, 11, 23, 14, 0), lang: "ar", w: 300, hover: "maghrib" }
            ]
            delegate: Ui.FullRepresentation {
                id: card
                required property var modelData
                width: modelData.w * (modelData.scale || 1)
                height: modelData.h || naturalHeight
                preview: true
                layout: LayoutModel.defaults().surfaces.full
                prayerState: win.stateAt(modelData.at)
                l10n: L10n.make(modelData.lang, "auto", false)
                sceneHover: modelData.hover || ""
                tokens: Ui.ThemeTokens {
                    appearance: ({ fontFamily: "", fontScale: card.modelData.scale || 1.0, colorSource: "custom", customTheme: win.themeId, backgroundMode: "theme" })
                    bundledFamily: bundledFonts.family
                    bundledArabicFamily: bundledFonts.arabicFamily
                    bundledDisplayFamily: bundledFonts.displayFamily
                    language: card.modelData.lang
                }
            }
        }
    }
}
