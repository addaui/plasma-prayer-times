import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import ".." as Ui
import "../code/L10n.js" as L10n
import "../code/LayoutModel.js" as LayoutModel
import "../code/PreviewState.js" as PreviewState
import "../code/ThemePresets.js" as ThemePresets

KCM.SimpleKCM {
    id: page

    property string cfg_fontFamily: ""
    property real cfg_fontScale: 1.0
    property string cfg_colorSource: "system"
    property string cfg_customTheme: "sahar"
    property bool cfg_themeLayout: true
    property string cfg_backgroundMode: "theme"
    property string cfg_backgroundImage: ""
    property real cfg_backgroundDim: 0.45

    // Read-only preview context (also supplied by the config dialog).
    property string cfg_languageMode: "system"
    property bool cfg_use24Hour: false
    property string cfg_digitStyle: "auto"

    readonly property var installedFonts: {
        var fonts = Qt.fontFamilies();
        var copy = [];
        for (var i = 0; i < fonts.length; i++) {
            copy.push(fonts[i]);
        }
        copy.sort(function (a, b) { return a.localeCompare(b); });
        return copy;
    }
    property var fontModel: []
    readonly property bool chosenFontMissing: cfg_fontFamily.length > 0 && installedFonts.indexOf(cfg_fontFamily) < 0

    readonly property var previewAppearance: ({
        fontFamily: page.cfg_fontFamily,
        fontScale: page.cfg_fontScale,
        colorSource: page.cfg_colorSource,
        customTheme: page.cfg_customTheme,
        themeLayout: page.cfg_themeLayout,
        backgroundMode: page.cfg_backgroundMode,
        backgroundImage: page.cfg_backgroundImage,
        backgroundDim: page.cfg_backgroundDim
    })
    readonly property var previewState: PreviewState.make()
    readonly property string previewLanguage: {
        var loc = Qt.locale();
        var langs = loc && loc.uiLanguages && loc.uiLanguages.length > 0 ? loc.uiLanguages : [loc && loc.name ? loc.name : "en"];
        return L10n.resolveLanguage(page.cfg_languageMode, langs);
    }
    readonly property var previewL10n: L10n.make(previewLanguage, page.cfg_digitStyle, page.cfg_use24Hour)
    readonly property var previewLayout: LayoutModel.defaults().surfaces.full

    readonly property var backgroundModel: [
        { value: "theme", text: "Preset background" },
        { value: "plain", text: "Solid card color" },
        { value: "image", text: "Image with dim overlay" }
    ]

    function indexForValue(model, value) {
        if (!model) {
            return 0;
        }
        for (var i = 0; i < model.length; i++) {
            if (model[i].value === value) {
                return i;
            }
        }
        return 0;
    }

    function refreshFonts() {
        var model = [{ value: "", text: "Bundled: Reem Kufi and naskh" }];
        for (var i = 0; i < installedFonts.length; i++) {
            model.push({ value: installedFonts[i], text: installedFonts[i] });
        }
        fontModel = model;
    }

    Component.onCompleted: refreshFonts()

    Ui.FontBundle {
        id: bundledFonts
    }

    Ui.ThemeTokens {
        id: previewTokens
        appearance: page.previewAppearance
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: page.previewLanguage
    }

    FileDialog {
        id: imageDialog
        title: "Choose background image"
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.svg)"]
        onAccepted: page.cfg_backgroundImage = selectedFile.toString()
    }

    Kirigami.FormLayout {
        // Live preview
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Preview"
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 392
            Layout.preferredHeight: previewFull.height + 16

            Rectangle {
                anchors.fill: parent
                radius: previewTokens.cardRadius + 8
                color: "transparent"
                border.width: 1
                border.color: previewTokens.borderColor
            }

            Ui.FullRepresentation {
                id: previewFull
                x: 8
                y: 8
                width: 376
                height: naturalHeight
                preview: true
                layout: page.previewLayout
                prayerState: page.previewState
                tokens: previewTokens
                l10n: page.previewL10n
            }
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Typography"
            font.bold: true
        }

        QQC2.ComboBox {
            id: fontCombo
            Kirigami.FormData.label: "Font:"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            model: page.fontModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.fontModel, page.cfg_fontFamily)
            onActivated: page.cfg_fontFamily = currentValue
        }

        QQC2.Label {
            visible: page.chosenFontMissing
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            wrapMode: Text.WordWrap
            color: Kirigami.Theme.negativeTextColor
            font: Kirigami.Theme.smallFont
            text: "The selected font is not installed and will be ignored. Install it with your system font manager, then reopen this page."
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.78
            font: Kirigami.Theme.smallFont
            text: {
                if (page.cfg_fontFamily.length > 0 && !page.chosenFontMissing) {
                    return "All widget text uses \"" + page.cfg_fontFamily + "\".";
                }
                if (page.cfg_fontFamily.length > 0) {
                    return "That font is not installed, so the bundled fonts are used instead.";
                }
                return "The large prayer name uses Reem Kufi. Other text uses Noto Naskh Arabic in Arabic and Vazirmatn in English. Pick a font above to use one family for everything.";
            }
        }

        RowLayout {
            Kirigami.FormData.label: "Text size:"
            QQC2.Slider {
                id: scaleSlider
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                from: 0.85
                to: 1.30
                stepSize: 0.05
                value: page.cfg_fontScale
                onValueChanged: {
                    if (Math.abs(page.cfg_fontScale - value) > 0.001) {
                        page.cfg_fontScale = value;
                    }
                }
            }
            QQC2.Label {
                text: Math.round(scaleSlider.value * 100) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 3
            }
        }

        QQC2.Label {
            Kirigami.FormData.isSection: true
            text: "Colors & background"
            font.bold: true
        }

        QQC2.ComboBox {
            id: colorSourceCombo
            Kirigami.FormData.label: "Color source:"
            model: [
                { value: "system", text: "Follow system / Plasma theme (including Union)" },
                { value: "custom", text: "Custom theme" }
            ]
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(model, page.cfg_colorSource)
            onActivated: page.cfg_colorSource = currentValue
        }

        Flow {
            Kirigami.FormData.label: "Preset:"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 28
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: ThemePresets.list()
                delegate: Rectangle {
                    id: themeCard
                    required property var modelData
                    readonly property bool selected: page.cfg_colorSource === "custom" && page.cfg_customTheme === modelData.id
                    width: Kirigami.Units.gridUnit * 8
                    height: Kirigami.Units.gridUnit * 4.7
                    radius: 8
                    color: Kirigami.Theme.alternateBackgroundColor
                    border.width: selected ? 2 : 1
                    border.color: selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor
                    opacity: page.cfg_colorSource === "custom" ? 1.0 : 0.72

                    Ui.ThemeSwatch {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 4
                        height: parent.height * 0.6
                        theme: themeCard.modelData
                        prayerState: page.previewState
                        displayFamily: bundledFonts.displayFamily
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 5
                        text: themeCard.modelData.name + " · " + themeCard.modelData.nameAr
                        color: Kirigami.Theme.textColor
                        font.pixelSize: Math.round(Kirigami.Units.gridUnit * 0.68)
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            page.cfg_colorSource = "custom";
                            page.cfg_customTheme = themeCard.modelData.id;
                        }
                    }
                }
            }
        }

        QQC2.CheckBox {
            id: themeLayoutCheck
            Kirigami.FormData.label: "Popup:"
            visible: page.cfg_colorSource === "custom" && !!ThemePresets.get(page.cfg_customTheme).scene
            enabled: page.cfg_backgroundMode === "theme"
            text: "Use this theme's own design"
            checked: page.cfg_themeLayout
            onToggled: page.cfg_themeLayout = checked
        }

        QQC2.Label {
            visible: themeLayoutCheck.visible
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: "Turn this off to keep the theme's colors with the popup layout you made on the Layout page. Your layout is never changed. The theme's own design needs the preset background."
        }

        QQC2.ComboBox {
            id: backgroundModeCombo
            Kirigami.FormData.label: "Background:"
            enabled: page.cfg_colorSource === "custom"
            model: page.backgroundModel
            textRole: "text"
            valueRole: "value"
            currentIndex: page.indexForValue(page.backgroundModel, page.cfg_backgroundMode)
            onActivated: page.cfg_backgroundMode = currentValue
        }

        RowLayout {
            visible: enabled && page.cfg_backgroundMode === "image"
            enabled: visible
            Kirigami.FormData.label: "Image:"

            QQC2.TextField {
                id: imageField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 15
                text: page.cfg_backgroundImage
                placeholderText: "Path or URL to an image"
                onEditingFinished: page.cfg_backgroundImage = text
            }
            QQC2.Button {
                text: "Browse…"
                onClicked: imageDialog.open()
            }
        }

        RowLayout {
            visible: enabled && page.cfg_backgroundMode === "image"
            enabled: visible
            Kirigami.FormData.label: "Image dim:"

            QQC2.Slider {
                id: dimSlider
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                from: 0
                to: 0.85
                stepSize: 0.05
                value: page.cfg_backgroundDim
                onValueChanged: {
                    if (Math.abs(page.cfg_backgroundDim - value) > 0.001) {
                        page.cfg_backgroundDim = value;
                    }
                }
            }
            QQC2.Label {
                text: Math.round(dimSlider.value * 100) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 3
            }
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.75
            font: Kirigami.Theme.smallFont
            text: "Follow System uses Plasma's own widget background and colors, so Breeze, third-party styles, and Breeze (Union) stay in sync. A custom theme draws its own card in the popup/desktop view; compact panels stay transparent."
        }
    }
}
