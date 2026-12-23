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
    font.weight: (props.emphasis || "primary") === "primary" ? Font.Medium : Font.Normal
    color: tokens ? tokens.colorFor(props.emphasis || "primary") : "black"
    horizontalAlignment: l10n && l10n.isRtl ? Text.AlignRight : Text.AlignLeft
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
}
