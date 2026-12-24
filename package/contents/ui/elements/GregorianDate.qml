import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})

    text: root.l10n && root.prayerState && root.prayerState.isValid
        ? root.l10n.gregorian(root.prayerState.now, root.props.style || "date")
        : ""
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "xs") : 12
    font.weight: tokens ? tokens.weightOf(element, Font.Normal) : Font.Normal
    color: tokens ? tokens.inkOf(element, props.emphasis || "muted") : "gray"
    horizontalAlignment: tokens ? tokens.alignOf(element) : Text.AlignLeft
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
    // Shrink rather than elide: an eliding Text that starts at width 0 reports
    // no implicit width and never grows back.
    fontSizeMode: Text.HorizontalFit
    minimumPixelSize: Math.max(9, Math.round(font.pixelSize * 0.7))
    visible: text.length > 0
}
