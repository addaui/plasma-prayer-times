import QtQuick

Item {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string format: props.format || "short"
    readonly property bool prefix: props.prefix !== false
    readonly property bool valid: !!l10n && !!prayerState && prayerState.isValid && !!prayerState.next
    readonly property string displayText: valid ? l10n.countdown(prayerState, format, prefix) : "—"

    property alias wrapMode: label.wrapMode
    property alias fontSizeMode: label.fontSizeMode
    property alias horizontalAlignment: label.horizontalAlignment
    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    baselineOffset: label.y + label.baselineOffset

    Text {
        id: label
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        text: root.displayText
        font.family: root.tokens ? root.tokens.fontFamily : ""
        font.pixelSize: root.tokens ? root.tokens.fontPx(root.props.size || "m") : 16
        font.weight: root.tokens ? root.tokens.weightOf(root.element, Font.Medium) : Font.Normal
        font.features: ({ "tnum": 1 })
        color: root.tokens ? root.tokens.inkOf(root.element, root.props.emphasis || "accent") : "black"
        horizontalAlignment: root.tokens ? root.tokens.alignOf(root.element) : Text.AlignLeft
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
        elide: Text.ElideRight
    }
}
