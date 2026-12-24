import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})

    text: {
        if (root.prayerState && root.prayerState.locationName && root.prayerState.locationName.length > 0) {
            return root.prayerState.locationName;
        }
        return root.l10n ? root.l10n.t("defaultLocation") : "";
    }
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "xs") : 12
    font.weight: tokens ? tokens.weightOf(element, Font.Normal) : Font.Normal
    color: tokens ? tokens.inkOf(element, props.emphasis || "muted") : "gray"
    horizontalAlignment: Text.AlignLeft // mirrored for RTL by the surface
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
    // Shrink rather than elide: an eliding Text that starts at width 0 reports
    // no implicit width and never grows back.
    fontSizeMode: Text.HorizontalFit
    minimumPixelSize: Math.max(9, Math.round(font.pixelSize * 0.7))
}
