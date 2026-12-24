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
    // Rows bleed past the content edge so their text lines up with the header.
    readonly property real rowInset: tokens ? tokens.gap("m") : 8

    // Fonts rarely center their letters in the line box. Nudge the text so its
    // capital height, not its box, is centered on the icon beside it.
    readonly property real opticalShift: Math.round((capSample.tightBoundingRect.height - (boxMetrics.ascent - boxMetrics.descent)) / 2)
    FontMetrics {
        id: boxMetrics
        font.family: root.tokens ? root.tokens.fontFamily : ""
        font.pixelSize: root.fontSize
    }
    TextMetrics {
        id: capSample
        font: boxMetrics.font
        text: "H"
    }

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

    // Horizontal strip; in a popup too narrow for it, two or three lines of cells
    GridLayout {
        id: horizontalRow
        visible: root.horizontal
        width: root.width
        columnSpacing: root.tokens ? root.tokens.gap("m") : 8
        rowSpacing: root.tokens ? root.tokens.gap("s") : 4
        columns: {
            var count = Math.max(1, root.entries.length), sum = -columnSpacing, widest = 0;
            for (var i = 0; i < children.length; i++) {
                if (children[i].modelData !== undefined) {
                    sum += children[i].implicitWidth + columnSpacing;
                    widest = Math.max(widest, children[i].implicitWidth);
                }
            }
            if (root.surface !== "full" || root.availableWidth <= 0 || sum <= root.availableWidth) {
                return count;
            }
            return widest * 3 + columnSpacing * 2 <= root.availableWidth ? 3 : 2;
        }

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
                    Layout.topMargin: root.opticalShift * 2
                    text: root.l10n ? root.l10n.prayer(modelData.id, {
                        isJumuah: root.prayerState.isFriday && modelData.id === "dhuhr"
                    }) : ""
                    font.family: root.tokens ? root.tokens.fontFamily : ""
                    font.pixelSize: root.fontSize
                    font.weight: parent.isNext ? Font.DemiBold : Font.Normal
                    color: parent.baseColor
                    textFormat: Text.PlainText
                    wrapMode: Text.NoWrap
                }

                Text {
                    visible: root.showTime
                    Layout.topMargin: root.opticalShift * 2
                    text: root.l10n ? root.l10n.clock(modelData.time) : ""
                    font.family: root.tokens ? root.tokens.fontFamily : ""
                    font.pixelSize: root.fontSize
                    font.weight: parent.isNext ? Font.DemiBold : Font.Normal
                    font.features: ({ "tnum": 1 })
                    color: parent.baseColor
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
        spacing: 0

        Repeater {
            model: root.entries
            delegate: Item {
                id: row
                required property var modelData
                readonly property bool isNext: root.highlightNext && modelData.isNext
                readonly property color baseColor: modelData.isSunrise ? root.tokens.mutedColor : root.tokens.textColor
                Layout.fillWidth: true
                implicitWidth: rowLayout.implicitWidth
                implicitHeight: Math.round(root.fontSize * 1.85)

                Rectangle {
                    visible: row.isNext
                    anchors.fill: parent
                    anchors.leftMargin: -root.rowInset
                    anchors.rightMargin: -root.rowInset
                    radius: Math.round(height * 0.28)
                    color: root.tokens ? root.tokens.highlightFill : "transparent"
                }

                RowLayout {
                    id: rowLayout
                    anchors.fill: parent
                    spacing: root.tokens ? root.tokens.gap("m") : 8

                    Kirigami.Icon {
                        visible: root.showIcon
                        Layout.preferredWidth: root.cellIconSize
                        Layout.preferredHeight: root.cellIconSize
                        Layout.alignment: Qt.AlignVCenter
                        source: Qt.resolvedUrl("../../icons/prayer-" + row.modelData.id + ".svg")
                        isMask: true
                        color: row.isNext ? root.tokens.accentColor : root.tokens.mutedColor
                    }

                    Text {
                        visible: root.showName
                        Layout.fillWidth: true
                        Layout.topMargin: root.opticalShift * 2
                        text: root.l10n ? root.l10n.prayer(row.modelData.id, {
                            isJumuah: root.prayerState.isFriday && row.modelData.id === "dhuhr"
                        }) : ""
                        font.family: root.tokens ? root.tokens.fontFamily : ""
                        font.pixelSize: root.fontSize
                        font.weight: row.isNext ? Font.Bold : Font.Normal
                        color: row.baseColor
                        horizontalAlignment: Text.AlignLeft // mirrored for RTL
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }

                    Text {
                        visible: root.showTime
                        Layout.fillWidth: !root.showName
                        horizontalAlignment: Text.AlignLeft // mirrored for RTL
                        Layout.topMargin: root.opticalShift * 2
                        text: root.l10n ? root.l10n.clock(row.modelData.time) : ""
                        font.family: root.tokens ? root.tokens.fontFamily : ""
                        font.pixelSize: root.fontSize
                        font.weight: row.isNext ? Font.Bold : Font.Normal
                        font.features: ({ "tnum": 1 })
                        color: row.baseColor
                        textFormat: Text.PlainText
                        wrapMode: Text.NoWrap
                    }
                }
            }
        }
    }
}
