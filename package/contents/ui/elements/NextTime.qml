import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})

    text: root.l10n && root.prayerState && root.prayerState.isValid && root.prayerState.next
        ? root.l10n.time(root.prayerState.next.time)
        : "—"
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "m") : 16
    font.weight: tokens ? tokens.weightOf(element, Font.Medium) : Font.Normal
    // Fixed-width digits keep the panel steady but look loose at headline size.
    font.features: ({ "tnum": tokens && tokens.isDisplaySize(props.size || "m") ? 0 : 1 })
    color: tokens ? tokens.inkOf(element, props.emphasis || "primary") : "black"
    horizontalAlignment: tokens ? tokens.alignOf(element) : Text.AlignLeft
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
}
