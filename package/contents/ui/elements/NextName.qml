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
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "m") : 16
    font.weight: (props.emphasis || "primary") === "primary" ? Font.Medium : Font.Normal
    color: tokens ? tokens.colorFor(props.emphasis || "primary") : "black"
    horizontalAlignment: l10n && l10n.isRtl ? Text.AlignRight : Text.AlignLeft
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
    renderType: Text.QtRendering
}
