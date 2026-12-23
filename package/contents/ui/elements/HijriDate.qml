import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})

    text: root.l10n && root.prayerState && root.prayerState.isValid && root.prayerState.hijri
        ? root.l10n.hijri(root.prayerState.hijri, root.props.style || "long")
        : ""
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "s") : 13
    color: tokens ? tokens.colorFor(props.emphasis || "muted") : "gray"
    horizontalAlignment: l10n && l10n.isRtl ? Text.AlignRight : Text.AlignLeft
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
    visible: text.length > 0
}
