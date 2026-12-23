import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Today's six times as a compact horizontal strip or a vertical list.
Item {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property string surface: ""
    property real availableWidth: 0

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string orientation: props.orientation || "auto"
    readonly property bool horizontal: {
        if (orientation === "horizontal") {
            return true;
        }
        if (orientation === "vertical") {
            return false;
        }
        if (surface === "panelHorizontal") {
            return true;
        }
        if (surface === "panelVertical") {
            return false;
        }
        return availableWidth >= Math.round(430 * (tokens ? tokens.scale : 1));
    }
    readonly property string content: props.content || "nameTime"
    readonly property bool showName: content === "nameTime" || content === "iconNameTime" || content === "name"
    readonly property bool showTime: content === "nameTime" || content === "iconNameTime" || content === "time" || content === "iconTime"
    readonly property bool showIcon: content === "icon" || content === "iconNameTime" || content === "iconTime"
    readonly property bool highlightNext: props.highlightNext !== false
    readonly property real fontSize: tokens ? tokens.fontPx(props.size || "s") : 13
    readonly property real cellIconSize: Math.max(18, Math.round(fontSize * 1.35))
    readonly property real textLineHeight: isRtl ? 1.25 : 1.15
    readonly property bool isRtl: l10n ? l10n.isRtl : false

    readonly property var entries: {
        if (!prayerState || !prayerState.isValid || !prayerState.timeline) {
            return [];
        }
        var includeSunrise = props.showSunrise !== false;
        var out = [];
        for (var i = 0; i < prayerState.timeline.length; i++) {
            var entry = prayerState.timeline[i];
            if (entry.isSunrise && !includeSunrise) {
                continue;
            }
            out.push(entry);
        }
        return out;
    }

    implicitWidth: horizontal ? horizontalRow.implicitWidth : verticalColumn.implicitWidth
    implicitHeight: horizontal ? horizontalRow.implicitHeight : verticalColumn.implicitHeight

    // Horizontal strip
    RowLayout {
        id: horizontalRow
        visible: root.horizontal
        width: root.width
        spacing: root.tokens ? root.tokens.gap("m") : 8

        Repeater {
            model: root.entries
            delegate: RowLayout {
                required property var modelData
                readonly property bool isNext: root.highlightNext && modelData.isNext
                readonly property color baseColor: modelData.isSunrise ? root.tokens.mutedColor : (isNext ? root.tokens.accentColor : root.tokens.textColor)
                spacing: root.tokens ? root.tokens.gap("xs") : 2

                Kirigami.Icon {
                    visible: root.showIcon
                    Layout.preferredWidth: root.cellIconSize
                    Layout.preferredHeight: root.cellIconSize
                    Layout.alignment: Qt.AlignVCenter
                    source: Qt.resolvedUrl("../../icons/prayer-" + modelData.id + ".svg")
                    isMask: true
                    color: parent.baseColor
                }

                Text {
                    visible: root.showName
                    text: root.l10n ? root.l10n.prayer(modelData.id, {
                        isJumuah: root.prayerState.isFriday && modelData.id === "dhuhr"
                    }) : ""
                    font.family: root.tokens ? root.tokens.fontFamily : ""
                    font.pixelSize: root.fontSize
                    font.weight: parent.isNext ? Font.DemiBold : Font.Normal
                    color: parent.baseColor
                    lineHeight: root.textLineHeight
                    lineHeightMode: Text.ProportionalHeight
                    textFormat: Text.PlainText
                    wrapMode: Text.NoWrap
                }

                Text {
                    visible: root.showTime
                    text: root.l10n ? root.l10n.time(modelData.time) : ""
                    font.family: root.tokens ? root.tokens.fontFamily : ""
                    font.pixelSize: root.fontSize
                    font.weight: parent.isNext ? Font.DemiBold : Font.Normal
                    font.features: ({ "tnum": 1 })
                    color: parent.baseColor
                    lineHeight: root.textLineHeight
                    lineHeightMode: Text.ProportionalHeight
                    textFormat: Text.PlainText
                    wrapMode: Text.NoWrap
                }
            }
        }
    }

    // Vertical list
    ColumnLayout {
        id: verticalColumn
        visible: !root.horizontal
        width: root.width
        spacing: root.tokens ? root.tokens.gap("xs") : 2

        Repeater {
            model: root.entries
            delegate: RowLayout {
                required property var modelData
                readonly property bool isNext: root.highlightNext && modelData.isNext
                readonly property color baseColor: modelData.isSunrise ? root.tokens.mutedColor : (isNext ? root.tokens.accentColor : root.tokens.textColor)
                Layout.fillWidth: true
                spacing: root.tokens ? root.tokens.gap("s") : 4

                Rectangle {
                    visible: parent.isNext
                    Layout.preferredWidth: Math.max(4, Math.round((root.tokens ? root.tokens.scale : 1) * 5))
                    Layout.preferredHeight: Layout.preferredWidth
                    Layout.alignment: Qt.AlignVCenter
                    radius: width / 2
                    color: root.tokens ? root.tokens.accentColor : "#0F6B4F"
                }

                Kirigami.Icon {
                    visible: root.showIcon
                    Layout.preferredWidth: root.cellIconSize
                    Layout.preferredHeight: root.cellIconSize
                    Layout.alignment: Qt.AlignVCenter
                    source: Qt.resolvedUrl("../../icons/prayer-" + modelData.id + ".svg")
                    isMask: true
                    color: parent.baseColor
                }

                Text {
                    visible: root.showName
                    text: root.l10n ? root.l10n.prayer(modelData.id, {
                        isJumuah: root.prayerState.isFriday && modelData.id === "dhuhr"
                    }) : ""
                    font.family: root.tokens ? root.tokens.fontFamily : ""
                    font.pixelSize: root.fontSize
                    font.weight: parent.isNext ? Font.DemiBold : Font.Normal
                    color: parent.baseColor
                    lineHeight: root.textLineHeight
                    lineHeightMode: Text.ProportionalHeight
                    textFormat: Text.PlainText
                    wrapMode: Text.NoWrap
                }

                Item {
                    visible: root.showName && root.showTime
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                }

                Text {
                    visible: root.showTime
                    Layout.fillWidth: !root.showName
                    text: root.l10n ? root.l10n.time(modelData.time) : ""
                    font.family: root.tokens ? root.tokens.fontFamily : ""
                    font.pixelSize: root.fontSize
                    font.weight: parent.isNext ? Font.DemiBold : Font.Normal
                    font.features: ({ "tnum": 1 })
                    color: parent.baseColor
                    horizontalAlignment: !root.showName
                        ? (root.isRtl ? Text.AlignRight : Text.AlignLeft)
                        : (root.isRtl ? Text.AlignLeft : Text.AlignRight)
                    lineHeight: root.textLineHeight
                    lineHeightMode: Text.ProportionalHeight
                    textFormat: Text.PlainText
                    wrapMode: Text.NoWrap
                }
            }
        }
    }
}
