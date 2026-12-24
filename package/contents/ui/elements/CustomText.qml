import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})

    text: props.text && props.text.length > 0 ? props.text : (l10n ? l10n.t("title") : "")
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "l") : 22
    font.weight: tokens ? tokens.weightOf(element, (props.emphasis || "primary") === "primary" ? Font.Medium : Font.Normal) : Font.Normal
    color: tokens ? tokens.inkOf(element, props.emphasis || "primary") : "black"
    horizontalAlignment: Text.AlignLeft // mirrored for RTL by the surface
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
    // Shrink rather than elide: an eliding Text that starts at width 0 reports
    // no implicit width and never grows back.
    fontSizeMode: Text.HorizontalFit
    minimumPixelSize: Math.max(9, Math.round(font.pixelSize * 0.7))
}
