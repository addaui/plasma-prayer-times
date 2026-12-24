import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string prayerId: prayerState && prayerState.isValid && prayerState.next ? prayerState.next.id : ""
    readonly property bool isJumuah: !!prayerState && !!prayerState.isFriday && prayerId === "dhuhr"
    readonly property bool isTomorrow: !!prayerState && !!prayerState.next && prayerState.next.isTomorrow === true

    text: {
        if (!root.l10n || !root.prayerId) {
            return "—";
        }
        return root.l10n.prayer(root.prayerId, {
            isJumuah: root.isJumuah,
            tomorrow: root.isTomorrow,
            withTomorrowHint: root.props.showTomorrowHint !== false
        });
    }
    readonly property bool display: tokens ? tokens.isDisplaySize(props.size || "m") : false
    font.family: tokens ? (display ? tokens.displayFamily : tokens.fontFamily) : ""
    readonly property real basePx: tokens ? (display ? tokens.displayPx(props.size) : tokens.fontPx(props.size || "m")) : 16
    font.pixelSize: basePx
    font.weight: tokens ? tokens.weightOf(element, (props.emphasis || "primary") === "primary" ? (display ? Font.DemiBold : Font.Medium) : Font.Normal) : Font.Normal
    color: tokens ? tokens.inkOf(element, props.emphasis || "primary") : "black"
    horizontalAlignment: tokens ? tokens.alignOf(element) : Text.AlignLeft
    // Long names ("Fajr tomorrow") shrink to fit a narrow popup.
    font.wordSpacing: display ? basePx * 0.1 : 0
    fontSizeMode: Text.HorizontalFit
    minimumPixelSize: Math.round(basePx * 0.6)
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
    renderType: Text.QtRendering
}
