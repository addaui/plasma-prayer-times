import QtQuick
import "../code/Duas.js" as Duas

// A dua with its source. It changes with the hour, not with every glance.
Item {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    property string surface: "full"
    property real room: 0 // the width set for the block, if any
    readonly property string lang: l10n ? l10n.lang : "ar"
    readonly property double hour: Math.floor((prayerState ? prayerState.duaTime || prayerState.now || 0 : 0) / 3600000 * 4) * 900000
    // A taskbar has no height for a second line, and a dua is never cut off:
    // there it is chosen from those that fit.
    readonly property bool oneLine: surface === "panelHorizontal"
    readonly property var allowed: !oneLine ? null : Duas.fitting(Duas.LIST.map(function (d) {
        return metrics.advanceWidth(Duas.inLanguage(d, root.lang).text) + 2;
    }), room > 0 ? room : widest)
    readonly property var dua: Duas.inLanguage(Duas.forHour(hour, allowed), lang)
    // Arabic keeps its own side and typeface among left-to-right languages.
    readonly property bool guest: root.dua.arabic && !root.dua.rtl
    readonly property int side: !tokens ? Text.AlignLeft : guest && !(element && element.style && element.style.align) ? Text.AlignRight : tokens.alignOf(element)

    // As wide as its longest line; long duas break into lines of this width.
    readonly property real widest: Math.round((oneLine && lang === "en" ? 440 : 280) * (tokens ? tokens.scale : 1))
    readonly property font face: Qt.font({
        family: !tokens ? "" : lang === "en" ? tokens.fontFamily : tokens.arabicFamily,
        pixelSize: tokens ? Math.round(tokens.fontPx(props.size || "s") * (lang === "en" ? 1 : tokens.arabicScale)) : 13,
        weight: tokens ? tokens.weightOf(element, Font.Normal) : Font.Normal
    })
    FontMetrics { id: metrics; font: root.face }
    implicitWidth: Math.ceil(Math.max(oneLine ? Math.min(widest, measure.contentWidth) : measure.contentWidth, source.visible ? Math.min(widest, source.implicitWidth) : 0))
    implicitHeight: lines.implicitHeight

    Text {
        id: measure
        visible: false
        width: root.widest
        text: dua.text
        font: root.face
        textFormat: Text.PlainText
        wrapMode: root.oneLine ? Text.NoWrap : Text.WordWrap
    }
    Column {
        id: lines
        width: parent.width
        spacing: root.tokens ? root.tokens.gap("xs") : 2

        Text {
            id: dua
            width: root.width
            text: root.dua.text
            font: root.face
            color: root.tokens ? root.tokens.inkOf(root.element, root.props.emphasis || "primary") : "black"
            horizontalAlignment: root.side
            textFormat: Text.PlainText
            wrapMode: root.oneLine ? Text.NoWrap : Text.WordWrap
            fontSizeMode: root.oneLine ? Text.HorizontalFit : Text.FixedSize
            minimumPixelSize: 6
        }
        Text {
            id: source
            visible: root.props.showSource !== false
            width: root.width
            text: root.dua.source
            font.family: root.tokens ? root.tokens.fontFamily : ""
            font.pixelSize: root.tokens ? root.tokens.pxXS : 11
            color: root.tokens ? root.tokens.mutedColor : "gray"
            horizontalAlignment: root.side
            textFormat: Text.PlainText
            elide: Text.ElideRight
        }
    }
}
