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

    implicitWidth: Math.max(label.implicitWidth, widest.width)
    implicitHeight: label.implicitHeight

    TextMetrics {
        id: widest
        font: label.font
        text: root.valid ? root.l10n.countdownSample(root.format, root.prefix) : "—"
    }

    Text {
        id: label
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        text: root.displayText
        font.family: root.tokens ? root.tokens.fontFamily : ""
        font.pixelSize: root.tokens ? root.tokens.fontPx(root.props.size || "m") : 16
        font.weight: Font.Medium
        font.features: ({ "tnum": 1 })
        color: root.tokens ? root.tokens.colorFor(root.props.emphasis || "accent") : "black"
        horizontalAlignment: Text.AlignHCenter
        textFormat: Text.PlainText
        wrapMode: Text.NoWrap
        elide: Text.ElideRight
    }
}
