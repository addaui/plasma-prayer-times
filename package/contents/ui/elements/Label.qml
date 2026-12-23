import QtQuick

Text {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string variant: props.variant || "status"

    text: {
        if (!root.l10n) {
            return "";
        }
        if (root.variant === "next") {
            return root.l10n.t("nextPrayer");
        }
        if (root.variant === "remaining") {
            return root.l10n.t("timeRemaining");
        }
        if (root.variant === "title") {
            return root.l10n.t("title");
        }
        if (root.prayerState && root.prayerState.isValid) {
            return root.l10n.status(root.prayerState);
        }
        return root.l10n.t("title");
    }
    font.family: tokens ? tokens.fontFamily : ""
    font.pixelSize: tokens ? tokens.fontPx(props.size || "s") : 13
    font.weight: (props.emphasis || "muted") === "primary" ? Font.Medium : Font.Normal
    color: tokens ? tokens.colorFor(props.emphasis || "muted") : "gray"
    horizontalAlignment: l10n && l10n.isRtl ? Text.AlignRight : Text.AlignLeft
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
}
