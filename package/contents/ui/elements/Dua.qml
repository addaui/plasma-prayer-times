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
    readonly property var dua: Duas.forHour(prayerState && prayerState.now ? prayerState.now : 0)
    readonly property bool arabic: !l10n || l10n.lang === "ar"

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
            text: root.arabic ? root.dua.ar : root.dua.en
            font.family: root.tokens ? root.tokens.fontFamily : ""
            font.pixelSize: root.tokens ? root.tokens.fontPx(root.props.size || "s") : 13
            font.weight: root.tokens ? root.tokens.weightOf(root.element, Font.Normal) : Font.Normal
            color: root.tokens ? root.tokens.inkOf(root.element, root.props.emphasis || "primary") : "black"
            horizontalAlignment: root.tokens ? root.tokens.alignOf(root.element) : Text.AlignLeft
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
        }
        Text {
            id: source
            visible: root.props.showSource !== false
            width: root.width
            text: root.arabic ? root.dua.sourceAr : root.dua.sourceEn
            font.family: root.tokens ? root.tokens.fontFamily : ""
            font.pixelSize: root.tokens ? root.tokens.pxXS : 11
            color: root.tokens ? root.tokens.mutedColor : "gray"
            horizontalAlignment: root.tokens ? root.tokens.alignOf(root.element) : Text.AlignLeft
            textFormat: Text.PlainText
            elide: Text.ElideRight
        }
    }
}
