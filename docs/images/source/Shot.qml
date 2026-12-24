import QtQuick
import "../../../package/contents/ui" as Ui
import "../../../package/contents/ui/code/L10n.js" as L10n
import "../../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine

// The real popup or taskbar strip, at a chosen time, theme and language.
Item {
    id: shot
    property string theme: "ufuq"
    property string lang: "en"
    property int hour: 15
    property int minute: 5
    property real zoom: 1
    property string preset: "nextPrayer"
    property var layout: null
    property bool strip: false
    property bool art: true
    property real radius: 16

    readonly property var prayerState: PrayerEngine.computeState(new Date(2026, 11, 24, hour, minute).getTime(), {
        latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0
    })
    readonly property var l10n: L10n.make(lang, "auto", false)
    readonly property var shownLayout: layout || LayoutModel.applyPreset(LayoutModel.defaults(), strip ? "panelHorizontal" : "full", preset).surfaces[strip ? "panelHorizontal" : "full"]
    width: loader.item ? loader.item.width : 0
    height: loader.item ? loader.item.height : 0
    implicitWidth: width
    implicitHeight: height

    Ui.FontBundle { id: fonts }
    Ui.ThemeTokens {
        id: shotTokens
        appearance: ({ colorSource: shot.theme ? "custom" : "system", customTheme: shot.theme || "layl", fontScale: shot.zoom, themeLayout: shot.preset === "nextPrayer" && !shot.layout })
        bundledFamily: fonts.family
        bundledArabicFamily: fonts.arabicFamily
        bundledDisplayFamily: fonts.displayFamily
        language: shot.lang
    }
    Loader {
        id: loader
        sourceComponent: shot.strip ? stripPart : popupPart
    }
    Component {
        id: popupPart
        Ui.FullRepresentation {
            width: Math.max(minWidth, naturalWidth)
            height: naturalHeight
            preview: true
            layout: shot.shownLayout
            prayerState: shot.prayerState
            tokens: shotTokens
            l10n: shot.l10n
        }
    }
    Component {
        id: stripPart
        Ui.PanelStrip {
            height: Math.round(38 * shot.zoom)
            width: implicitWidth
            card: true
            art: shot.art
            layout: shot.shownLayout
            prayerState: shot.prayerState
            tokens: shotTokens
            l10n: shot.l10n
        }
    }
}
