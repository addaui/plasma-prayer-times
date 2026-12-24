import QtQuick
import QtQuick.Layouts

// Renders one surface layout (panelHorizontal, panelVertical, or full).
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

    LayoutMirroring.enabled: isRtl
    LayoutMirroring.childrenInherit: true
    readonly property real normalSpacing: layout && layout.spacing !== undefined ? tokens.gap(layout.spacing) : compact ? tokens.gap("xs") : tokens.gap("m")
    // Naskh line boxes are mostly air. In a thin panel, let the boxes overlap
    // so that the letters, rather than the boxes, fit the height.
    spacing: {
        var lines = 0;
        var sum = 0;
        for (var i = 0; i < repeater.count; i++) {
            var line = repeater.itemAt(i);
            if (line && !line.isEmpty) {
                lines++;
                sum += line.implicitHeight;
            }
        }
        if (fitHeight <= 0 || lines < 2 || sum + normalSpacing * (lines - 1) <= fitHeight) {
            return normalSpacing;
        }
        var average = sum / lines;
        return Math.round(Math.max(-average * 0.4, Math.min(normalSpacing, (fitHeight + average * 0.3 - sum) / (lines - 1))));
    }

    Repeater {
        id: repeater
        model: surfaceRoot.sections
        SectionView {
            required property var modelData
            required property int index
            sectionIndex: index
            editor: surfaceRoot.editor
            Layout.topMargin: modelData.before ? surfaceRoot.tokens.gap(modelData.before) : 0
            Layout.fillWidth: true
            section: modelData
            surface: surfaceRoot.surface
            prayerState: surfaceRoot.prayerState
            tokens: surfaceRoot.tokens
            l10n: surfaceRoot.l10n
            compact: surfaceRoot.compact
            availableWidth: surfaceRoot.constraintWidth > 0 ? surfaceRoot.constraintWidth : surfaceRoot.width
        }
    }
}
