import QtQuick
import org.kde.kirigami as Kirigami
import "code/ThemePresets.js" as ThemePresets

// Resolves either the live system palette or a custom theme preset.
// Every visual component reads colors, sizes, and spacing from this object.
QtObject {
    id: tokens

    property var appearance: ({})
    property string bundledFamily: "Vazirmatn"
    property string bundledArabicFamily: "Noto Naskh Arabic"
    property string bundledDisplayFamily: "Reem Kufi"
    // Resolved widget/preview language.
    property string language: ""

    readonly property string colorSource: appearance && appearance.colorSource === "custom" ? "custom" : "system"
    readonly property bool custom: colorSource === "custom"
    readonly property var preset: ThemePresets.get(appearance && appearance.customTheme ? appearance.customTheme : ThemePresets.DEFAULT_ID)
    readonly property string backgroundMode: appearance && appearance.backgroundMode ? appearance.backgroundMode : "theme"
    readonly property string backgroundImage: appearance && appearance.backgroundImage ? appearance.backgroundImage : ""
    readonly property real backgroundDim: {
        var v = appearance && appearance.backgroundDim !== undefined ? Number(appearance.backgroundDim) : 0.45;
        return isFinite(v) ? Math.max(0, Math.min(0.9, v)) : 0.45;
    }
    readonly property real scale: {
        var v = appearance && appearance.fontScale !== undefined ? Number(appearance.fontScale) : 1.0;
        return isFinite(v) ? Math.max(0.8, Math.min(1.35, v)) : 1.0;
    }

    // Font resolution: custom installed family, else the bundled OFL family.
    // Reading `appearance` makes this refresh when config is applied, so a font
    // installed after the widget started is recognized when it is selected.
    readonly property var installedFamilies: {
        var revision = appearance ? appearance.fontFamily : null;
        return Qt.fontFamilies();
    }
    readonly property string requestedFont: appearance && appearance.fontFamily ? String(appearance.fontFamily) : ""
    readonly property bool customFontAvailable: requestedFont.length > 0 && installedFamilies.indexOf(requestedFont) >= 0
    readonly property string fontFamily: customFontAvailable ? requestedFont
        : naskh ? bundledArabicFamily : bundledFamily
    // Persian has Vazirmatn, its own face. Hindi and Chinese letters come from the system's fonts.
    readonly property bool naskh: language === "ar" || language === "ur"
    // Arabic quoted in another language, such as a dua.
    readonly property string arabicFamily: customFontAvailable && naskh ? requestedFont : bundledArabicFamily
    readonly property real arabicScale: arabicFamily === bundledArabicFamily ? 1.14 / textScale : 1
    // Naskh letters are small for their point size; even them out with Vazirmatn.
    readonly property real textScale: !customFontAvailable && naskh ? 1.14 : 1.0
    // Used for the large prayer name only; a custom font replaces both families.
    readonly property string displayFamily: customFontAvailable ? requestedFont : bundledDisplayFamily

    // A preset may bring its own popup design. The user can turn that off and
    // keep the preset's colors with their own layout.
    readonly property string scene: custom && preset.scene && backgroundMode === "theme"
        && !(appearance && appearance.themeLayout === false) ? preset.scene : ""

    readonly property color _presetText: preset.text
    readonly property color _presetMuted: preset.muted
    readonly property color _presetAccent: preset.accent
    readonly property color _presetOnAccent: preset.onAccent
    readonly property color _presetTrack: preset.track
    readonly property color _presetOrnament: preset.ornamentColor
    readonly property color _presetCard: preset.card
    readonly property color _presetGradientTop: preset.gradientTop
    readonly property color _presetGradientBottom: preset.gradientBottom

    // Colors for text on another ground, such as the card in the panel.
    property var ink: null

    readonly property color textColor: ink ? ink.text : custom ? _presetText : Kirigami.Theme.textColor
    readonly property color mutedColor: ink ? ink.muted : custom ? _presetMuted : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.64)
    readonly property color accentColor: ink ? ink.accent : custom ? _presetAccent : Kirigami.Theme.highlightColor
    // Not "onAccentColor": QML takes on+Capital for a signal handler and never sets it.
    readonly property color accentInk: ink ? ink.accentInk : custom ? _presetOnAccent : Kirigami.Theme.highlightedTextColor
    readonly property color trackColor: ink ? ink.track : custom ? _presetTrack : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14)
    // The unlit part of the sun path: a line, so it needs more presence than a track.
    readonly property color curveColor: Qt.rgba(textColor.r, textColor.g, textColor.b, 0.38)
    readonly property color highlightFill: Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.16)
    readonly property color borderColor: custom
        ? Qt.rgba(_presetAccent.r, _presetAccent.g, _presetAccent.b, 0.28)
        : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14)
    readonly property color ornamentColor: ink ? ink.accent : custom ? _presetOrnament : accentColor
    readonly property color cardColor: custom ? _presetCard : Kirigami.Theme.backgroundColor
    readonly property color gradientTopColor: custom ? _presetGradientTop : Kirigami.Theme.backgroundColor
    readonly property color gradientBottomColor: custom ? _presetGradientBottom : Kirigami.Theme.backgroundColor
    readonly property color scrimColor: custom ? _presetGradientBottom : Kirigami.Theme.backgroundColor

    readonly property real gridUnit: Kirigami.Units.gridUnit
    readonly property real pxXS: Math.max(10, Math.round(gridUnit * 0.60 * scale * textScale))
    readonly property real pxS: Math.round(gridUnit * 0.76 * scale * textScale)
    readonly property real pxM: Math.round(gridUnit * 0.95 * scale * textScale)
    readonly property real pxL: Math.round(gridUnit * 1.32 * scale * textScale)
    readonly property real pxXL: Math.round(gridUnit * 1.88 * scale * textScale)
    readonly property real pxXXL: Math.round(gridUnit * 2.62 * scale * textScale)

    readonly property real gapXS: Math.max(2, Math.round(2 * scale))
    readonly property real gapS: Math.max(4, Math.round(4 * scale))
    readonly property real gapM: Math.round(8 * scale)
    readonly property real gapL: Math.round(12 * scale)

    readonly property real cardRadius: Math.round(14 * scale)
    readonly property real cardPadding: Math.round(18 * scale)

    // Reem Kufi only at sizes where its geometry reads; small text stays in the text face.
    // A number is an exact size in px at 100% text size; names follow the system font.
    function isDisplaySize(size) {
        if (typeof size === "number") {
            return size >= 21;
        }
        return size === "l" || size === "xl" || size === "xxl";
    }

    function displayPx(size) {
        return typeof size === "number" ? fontPx(size) : Math.round(fontPx(size) / textScale);
    }

    function fontPx(size) {
        if (typeof size === "number") {
            return Math.max(6, Math.round(size * scale));
        }
        switch (size) {
        case "xs": return pxXS;
        case "s": return pxS;
        case "m": return pxM;
        case "l": return pxL;
        case "xl": return pxXL;
        case "xxl": return pxXXL;
        default: return pxM;
        }
    }

    function iconPx(size) {
        if (typeof size === "number") {
            return Math.max(6, Math.round(size * scale));
        }
        var base;
        switch (size) {
        case "xs": base = 16; break;
        case "s": base = 20; break;
        case "m": base = 28; break;
        case "l": base = 36; break;
        case "xl": base = 52; break;
        case "xxl": base = 72; break;
        default: base = 26;
        }
        return Math.round(base * scale);
    }

    function gap(gap) {
        if (typeof gap === "number") {
            return Math.round(gap * scale);
        }
        switch (gap) {
        case "xs": return gapXS;
        case "s": return gapS;
        case "m": return gapM;
        case "l": return gapL;
        default: return gapS;
        }
    }

    // An element's own color and weight, or what its emphasis gives it.
    function inkOf(element, emphasis) {
        return element && element.style && element.style.color ? element.style.color : colorFor(emphasis);
    }
    // Mirrored for right-to-left by the surface.
    function alignOf(element) {
        var align = element && element.style ? element.style.align : "";
        return align === "center" ? Text.AlignHCenter : align === "end" ? Text.AlignRight : Text.AlignLeft;
    }
    function weightOf(element, normal) {
        return element && element.style && element.style.weight ? element.style.weight : normal;
    }

    function colorFor(emphasis) {
        switch (emphasis) {
        case "muted": return mutedColor;
        case "accent": return accentColor;
        case "primary":
        default: return textColor;
        }
    }
}
