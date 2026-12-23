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
    width: 860
    height: 980
    title: "Prayer Times Visual Harness"
    color: "#2a2e35"

    readonly property var previewState: PreviewState.make()
    readonly property var layoutDoc: LayoutModel.defaults()
    readonly property var ar: L10n.make("ar", "auto", false)
    readonly property var en: L10n.make("en", "auto", false)

    Ui.FontBundle { id: bundledFonts }

    Ui.ThemeTokens {
        id: laylTokens
        appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "custom", customTheme: "layl", backgroundMode: "theme", backgroundImage: "", backgroundDim: 0.45 })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: "ar"
    }
    Ui.ThemeTokens {
        id: saharTokens
        appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "custom", customTheme: "sahar", backgroundMode: "plain", backgroundImage: "", backgroundDim: 0.45 })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: "en"
    }
    Ui.ThemeTokens {
        id: fajrTokens
        appearance: ({ fontFamily: "", fontScale: 1.0, colorSource: "custom", customTheme: "fajr", backgroundMode: "theme", backgroundImage: "", backgroundDim: 0.45 })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: "en"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 14

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 18

            Ui.FullRepresentation {
                width: 390
                height: naturalHeight
                preview: true
                layout: win.layoutDoc.surfaces.full
                prayerState: win.previewState
                tokens: laylTokens
                l10n: win.ar
            }

            Ui.FullRepresentation {
                width: 390
                height: naturalHeight
                preview: true
                layout: win.layoutDoc.surfaces.full
                prayerState: win.previewState
                tokens: saharTokens
                l10n: win.en
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 24

            Rectangle {
                width: 300
                height: 62
                radius: 12
                color: laylTokens.cardColor
                border.width: 1
                border.color: laylTokens.borderColor
                Ui.SurfaceView {
                    anchors.centerIn: parent
                    width: implicitWidth
                    constraintWidth: parent.width
                    surface: "panelHorizontal"
                    layout: win.layoutDoc.surfaces.panelHorizontal
                    prayerState: win.previewState
                    tokens: laylTokens
                    l10n: win.ar
                    compact: true
                }
            }

            Rectangle {
                width: 86
                height: 140
                radius: 12
                color: fajrTokens.cardColor
                border.width: 1
                border.color: fajrTokens.borderColor
                Ui.SurfaceView {
                    anchors.centerIn: parent
                    width: implicitWidth
                    constraintWidth: parent.width
                    surface: "panelVertical"
                    layout: win.layoutDoc.surfaces.panelVertical
                    prayerState: win.previewState
                    tokens: fajrTokens
                    l10n: win.en
                    compact: true
                }
            }

            Rectangle {
                width: 300
                height: 62
                radius: 12
                color: saharTokens.cardColor
                border.width: 1
                border.color: saharTokens.borderColor
                Ui.SurfaceView {
                    anchors.centerIn: parent
                    width: implicitWidth
                    constraintWidth: parent.width
                    surface: "panelHorizontal"
                    layout: win.layoutDoc.surfaces.panelHorizontal
                    prayerState: win.previewState
                    tokens: saharTokens
                    l10n: win.en
                    compact: true
                }
            }
        }
    }
}
