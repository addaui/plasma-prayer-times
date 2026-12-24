import QtQuick
import QtQuick.Layouts

// Rows below each other: one column of a band. In a thin panel the line boxes
// overlap, so that the letters rather than the boxes fit the height.
ColumnLayout {
    id: stack
    property QtObject owner
    property var rows: [] // places in the surface's list of sections
    property real fitHeight: 0
    property bool shared: false // stands beside other columns
    readonly property bool hasContent: rows.some(function (r) {
        var section = stack.owner.sections[r];
        return !!section && section.items.length > 0;
    })

    spacing: owner.spacingFor(repeater, fitHeight)

    Repeater {
        id: repeater
        model: stack.rows
        SectionView {
            required property int modelData
            readonly property QtObject owner: stack.owner
            sectionIndex: modelData
            section: owner.sections[modelData] || ({ items: [] })
            editor: owner.editor
            Layout.topMargin: section.before ? owner.tokens.gap(section.before) : 0
            Layout.fillWidth: true
            surface: owner.surface
            prayerState: owner.prayerState
            tokens: owner.tokens
            l10n: owner.l10n
            compact: owner.compact
            availableWidth: owner.constraintWidth > 0 ? owner.constraintWidth : owner.width
            confined: stack.shared && !owner.compact
        }
    }
}
