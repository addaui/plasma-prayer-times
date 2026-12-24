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
    readonly property var dua: Duas.inLanguage(Duas.forHour(prayerState && prayerState.now ? prayerState.now : 0), l10n ? l10n.lang : "ar")
    // Arabic keeps its own side and typeface among left-to-right languages.
    readonly property bool guest: root.dua.arabic && !root.dua.rtl
    readonly property int side: !tokens ? Text.AlignLeft : guest && !(element && element.style && element.style.align) ? Text.AlignRight : tokens.alignOf(element)

    // As wide as its longest line; long duas break into lines of this width.
    readonly property real widest: Math.round(280 * (tokens ? tokens.scale : 1))
    implicitWidth: Math.ceil(Math.max(measure.contentWidth, source.visible ? Math.min(widest, source.implicitWidth) : 0))
    implicitHeight: lines.implicitHeight

    Text {
        id: measure
        visible: false
        width: root.widest
        text: dua.text
        font: dua.font
        textFormat: Text.PlainText
        wrapMode: Text.WordWrap
    }
    Column {
        id: lines
        width: parent.width
        spacing: root.tokens ? root.tokens.gap("xs") : 2

        Text {
            id: dua
            width: root.width
            text: root.dua.text
            font.family: !root.tokens ? "" : root.dua.arabic ? root.tokens.arabicFamily : root.tokens.fontFamily
            font.pixelSize: root.tokens ? Math.round(root.tokens.fontPx(root.props.size || "s") * (root.dua.arabic ? root.tokens.arabicScale : 1)) : 13
            font.weight: root.tokens ? root.tokens.weightOf(root.element, Font.Normal) : Font.Normal
            color: root.tokens ? root.tokens.inkOf(root.element, root.props.emphasis || "primary") : "black"
            horizontalAlignment: root.side
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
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
