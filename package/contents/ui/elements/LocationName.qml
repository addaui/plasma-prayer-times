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
    color: tokens ? tokens.colorFor(props.emphasis || "muted") : "gray"
    horizontalAlignment: l10n && l10n.isRtl ? Text.AlignRight : Text.AlignLeft
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
}
