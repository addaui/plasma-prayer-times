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

    readonly property bool isRtl: l10n ? l10n.isRtl : false
    readonly property var sections: layout && layout.sections ? layout.sections : []

    LayoutMirroring.enabled: isRtl
    LayoutMirroring.childrenInherit: true
    spacing: compact ? tokens.gap("xs") : tokens.gap("m")

    Repeater {
        model: surfaceRoot.sections
        SectionView {
            required property var modelData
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
