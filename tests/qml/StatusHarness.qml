import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine

QQC2.ApplicationWindow {
    id: win
    visible: true
    width: 880
    height: 600
    title: "Prayer Times Status Harness"
    color: "#2a2e35"

    readonly property var en: L10n.make("en", "auto", false)
    readonly property var ar: L10n.make("ar", "auto", false)
    readonly property var invalidState: PrayerEngine.computeState(Date.now(), {
        latitude: 21.4225,
        longitude: 39.8262,
        method: "UmmAlQura",
        madhab: "shafi",
        adjustments: { dhuhr: 180 },
        hijriOffset: 0
    })
    readonly property var emptyLayout: LayoutModel.load(JSON.stringify({ surfaces: { full: { sections: [] } } })).surfaces.full
    readonly property var validState: PrayerEngine.computeState(Date.now(), {
        latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0
    })

    Ui.FontBundle { id: bundledFonts }

    Ui.ThemeTokens {
        id: saharTokens
        appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "custom", customTheme: "sahar", backgroundMode: "theme", backgroundImage: "", backgroundDim: 0.45 })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: "en"
    }
    Ui.ThemeTokens {
        id: laylTokens
        appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "custom", customTheme: "layl", backgroundMode: "theme", backgroundImage: "", backgroundDim: 0.45 })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: "ar"
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 24

        Ui.FullRepresentation {
            width: 400
            height: naturalHeight
            preview: true
            appletMode: true
            layout: win.emptyLayout // invalid state wins
            prayerState: win.invalidState
            tokens: saharTokens
            l10n: win.en
        }

        Ui.FullRepresentation {
            width: 400
            height: naturalHeight
            preview: true
            appletMode: true
            layout: win.emptyLayout
            prayerState: win.validState
            tokens: laylTokens
            l10n: win.ar
        }
    }
}
