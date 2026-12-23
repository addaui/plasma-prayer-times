import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import "../../package/contents/ui" as Ui
import "../../package/contents/ui/code/L10n.js" as L10n
import "../../package/contents/ui/code/LayoutModel.js" as LayoutModel
import "../../package/contents/ui/code/PreviewState.js" as PreviewState

QQC2.ApplicationWindow {
    id: win
    visible: true
    width: 980
    height: 1080
    title: "Prayer Times Element Gallery"
    color: "#2a2e35"

    readonly property var previewState: PreviewState.make()
    readonly property var ar: L10n.make("ar", "auto", false)

    function makeDoc() {
        function it(type, props, fit) { return { type: type, props: props || {}, fit: fit || "keep" }; }
        function sec(direction, align, gap, items) { return { direction: direction, align: align, gap: gap, items: items }; }
        var full = { sections: [
            sec("row", "center", "s", [
                it("ornament", { variant: "arch", size: "m" }),
                it("ornament", { variant: "crescent", size: "m" }),
                it("custom.text", { text: "مواقيت الصلاة", size: "xl", emphasis: "primary" }),
                it("ornament", { variant: "star", size: "m" })
            ]),
            sec("row", "center", "m", [
                it("next.icon", { size: "xxl" }),
                it("next.icon", { size: "s" }),
                it("next.name", { size: "xl", emphasis: "primary", showTomorrowHint: true }),
                it("next.time", { size: "xl", emphasis: "primary" })
            ]),
            sec("row", "center", "l", [
                it("countdown", { format: "short", prefix: true, size: "s", emphasis: "accent" }),
                it("countdown", { format: "clock", prefix: true, size: "s", emphasis: "primary" }),
                it("countdown", { format: "until", prefix: true, size: "s", emphasis: "muted" }),
                it("countdown", { format: "long", prefix: true, size: "s", emphasis: "accent" }),
                it("countdown", { format: "minutes", prefix: true, size: "s", emphasis: "primary" })
            ]),
            sec("row", "center", "m", [
                it("label", { variant: "status", size: "s", emphasis: "muted" }),
                it("label", { variant: "next", size: "s", emphasis: "muted" }),
                it("label", { variant: "remaining", size: "s", emphasis: "muted" }),
                it("label", { variant: "title", size: "s", emphasis: "muted" })
            ]),
            sec("row", "center", "l", [
                it("progress", { variant: "ring", thickness: "m", showPercent: true, size: "xxl" }),
                it("progress", { variant: "ring", thickness: "l", showPercent: false, size: "l" })
            ]),
            sec("row", "stretch", "s", [
                it("progress", { variant: "line", thickness: "s", showPercent: false, size: "s" })
            ]),
            sec("row", "stretch", "s", [
                it("prayer.list", { orientation: "horizontal", content: "iconNameTime", showSunrise: true, highlightNext: true, size: "s" })
            ]),
            sec("row", "stretch", "s", [
                it("divider", {})
            ]),
            sec("row", "stretch", "s", [
                it("prayer.list", { orientation: "vertical", content: "iconNameTime", showSunrise: true, highlightNext: true, size: "m" })
            ]),
            sec("row", "stretch", "s", [
                it("prayer.list", { orientation: "horizontal", content: "name", showSunrise: false, highlightNext: false, size: "s" })
            ]),
            sec("row", "center", "m", [
                it("hijri.date", { style: "long", size: "s", emphasis: "muted" }),
                it("hijri.date", { style: "numeric", size: "s", emphasis: "muted" }),
                it("gregorian.date", { style: "full", size: "s", emphasis: "muted" }),
                it("location", { size: "s", emphasis: "muted" })
            ]),
            sec("row", "stretch", "s", [
                it("divider", {})
            ]),
            sec("column", "center", "s", [
                it("prayer.list", { orientation: "vertical", content: "time", showSunrise: false, highlightNext: true, size: "s" })
            ])
        ] };
        return LayoutModel.load(JSON.stringify({ version: 1, surfaces: { full: full } }));
    }

    readonly property var layoutDoc: makeDoc()

    Ui.FontBundle { id: bundledFonts }

    Ui.ThemeTokens {
        id: tokens
        appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "custom", customTheme: "fajr", backgroundMode: "plain", backgroundImage: "", backgroundDim: 0.45 })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: "ar"
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: card.height + 36
        clip: true

        Ui.FullRepresentation {
            id: card
            x: 18
            y: 18
            width: 900
            height: naturalHeight
            preview: true
            layout: win.layoutDoc.surfaces.full
            prayerState: win.previewState
            tokens: tokens
            l10n: win.ar
        }
    }
}
