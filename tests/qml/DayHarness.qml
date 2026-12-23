import QtQuick
import QtQuick.Controls as QQC2
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../package/contents/ui/code/PrayerEngine.js" as PrayerEngine

// The popup at different moments of the day, plus presets and awkward widths.
QQC2.ApplicationWindow {
    id: win
    visible: true
    width: 1420
    height: 960
    title: "Prayer Times Day Harness"

    function stateAt(h, m) {
        return PrayerEngine.computeState(new Date(2026, 11, 23, h, m).getTime(), {
            latitude: 21.4225, longitude: 39.8262, method: "UmmAlQura", madhab: "shafi", adjustments: {}, hijriOffset: 0
        });
    }
    function presetLayout(name) {
        return LayoutModel.applyPreset(LayoutModel.defaults(), "full", name).surfaces.full;
    }

    Ui.FontBundle { id: bundledFonts }

    Flow {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14
        Repeater {
            model: [
                { h: 3, m: 0, lang: "ar", preset: "nextPrayer", w: 327 },
                { h: 6, m: 10, lang: "ar", preset: "nextPrayer", w: 327 },
                { h: 13, m: 40, lang: "ar", preset: "nextPrayer", w: 327 },
                { h: 21, m: 30, lang: "en", preset: "nextPrayer", w: 280 },
                { h: 16, m: 50, lang: "en", preset: "minimal", w: 327 },
                { h: 18, m: 20, lang: "ar", preset: "allPrayers", w: 327 },
                { h: 9, m: 30, lang: "ar", preset: "hero", w: 327 },
                { h: 21, m: 30, lang: "ar", preset: "minimal", w: 440 }
            ]
            delegate: Ui.FullRepresentation {
                id: card
                required property var modelData
                width: modelData.w
                height: naturalHeight
                preview: true
                layout: win.presetLayout(modelData.preset)
                prayerState: win.stateAt(modelData.h, modelData.m)
                l10n: L10n.make(modelData.lang, "auto", false)
                tokens: Ui.ThemeTokens {
                    // System colors: what a default install looks like.
                    appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "system" })
                    bundledFamily: bundledFonts.family
                    bundledDisplayFamily: bundledFonts.displayFamily
                    language: card.modelData.lang
                }
            }
        }
    }
}
