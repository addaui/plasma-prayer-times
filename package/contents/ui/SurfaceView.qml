import QtQuick
import QtQuick.Layouts
import "code/Bands.js" as Bands
import "code/ElementRegistry.js" as Registry

// Renders one surface layout (panelHorizontal, panelVertical, or full): bands
// below each other, each with one or more columns of rows.
ColumnLayout {
    id: surfaceRoot

    property var layout: ({ "sections": [] })
    property string surface: "full"
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property bool compact: false
    property real constraintWidth: 0
    // Set by the settings page so that a click selects the element.
    property QtObject editor: null
    // Panel thickness, when the sections must fit in it. 0 = no limit.
    property real fitHeight: 0

    readonly property bool isRtl: l10n ? l10n.isRtl : false
    readonly property var sections: layout && layout.sections ? layout.sections : []
    readonly property var bands: Bands.group(sections)
    // A dua carries vowel marks above and below, so its line may overlap less.
    readonly property bool marked: sections.some(function (s) { return s.items.some(function (item) { return item.type === "dua"; }); })

    LayoutMirroring.enabled: isRtl
    LayoutMirroring.childrenInherit: true
    readonly property real normalSpacing: !tokens ? 0 : layout && layout.spacing !== undefined ? tokens.gap(layout.spacing) : compact ? tokens.gap("xs") : tokens.gap("m")

    // Space between lines, less than none when they must fit a thin panel.
    function spacingFor(repeater, limit) {
        var lines = 0;
        var sum = 0;
        for (var i = 0; i < repeater.count; i++) {
            var line = repeater.itemAt(i);
            if (line && !line.isEmpty) {
                lines++;
                sum += line.implicitHeight;
            }
        }
        if (limit <= 0 || lines < 2 || sum + normalSpacing * (lines - 1) <= limit) {
            return normalSpacing;
        }
        var average = sum / lines;
        return Math.round(Math.max(-average * (marked ? 0.27 : 0.4), Math.min(normalSpacing, (limit + average * 0.3 - sum) / (lines - 1))));
    }
    // Columns with words or wide elements share the free space; icons keep to themselves.
    function growsInBand(rows) {
        return rows.some(function (r) {
            return sections[r].align === "stretch" || sections[r].items.some(function (item) {
                var manifest = Registry.get(item.type);
                return Registry.takesAlign(item.type) || (manifest && manifest.fillWidth && !(item.type === "progress" && item.props.variant === "ring"));
            });
        });
    }

    spacing: spacingFor(bandRepeater, fitHeight)

    Repeater {
        id: bandRepeater
        model: surfaceRoot.bands
        RowLayout {
            id: band
            required property var modelData
            readonly property bool shared: modelData.columns.length > 1
            readonly property bool isEmpty: surfaceRoot.sections.slice(modelData.first, modelData.last + 1).every(function (s) { return s.items.length === 0; })
            visible: !isEmpty
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: band.modelData.columns
                SectionStack {
                    required property var modelData
                    required property int index
                    readonly property var head: surfaceRoot.sections[modelData[0]] || ({})
                    readonly property bool grows: !band.shared || (!head.colWidth && !surfaceRoot.compact && surfaceRoot.growsInBand(modelData))
                    owner: surfaceRoot
                    rows: modelData
                    fitHeight: surfaceRoot.bands.length === 1 ? surfaceRoot.fitHeight : 0
                    visible: hasContent
                    Layout.fillWidth: grows
                    Layout.preferredWidth: head.colWidth ? surfaceRoot.tokens.gap(head.colWidth) : -1
                    Layout.minimumWidth: head.colWidth ? Layout.preferredWidth : band.shared && !grows ? implicitWidth : 0
                    Layout.maximumWidth: head.colWidth ? Layout.preferredWidth : Number.POSITIVE_INFINITY
                    Layout.leftMargin: index === 0 ? 0 : head.colGap !== undefined ? surfaceRoot.tokens.gap(head.colGap) : surfaceRoot.tokens.gap(surfaceRoot.compact ? "m" : "l")
                    Layout.alignment: head.colAlign === "start" ? Qt.AlignTop : head.colAlign === "end" ? Qt.AlignBottom : Qt.AlignVCenter
                }
            }
        }
    }
}
