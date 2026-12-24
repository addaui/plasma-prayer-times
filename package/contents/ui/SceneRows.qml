import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// The six times as rows. Rows share any extra height.
ColumnLayout {
    id: root
    property Item scene
    property color textColor
    property color pastColor
    property color nextColor
    property color nextFill: "transparent"
    spacing: 0

    Repeater {
        model: root.scene ? root.scene.entries : []
        delegate: Item {
            id: row
            required property var modelData
            readonly property bool isNext: modelData.isNext
            readonly property bool pointed: root.scene.hoveredId === modelData.id
            readonly property color ink: isNext ? root.nextColor : root.scene.isPast(modelData) && !pointed ? root.pastColor : root.textColor
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: Math.round(37 * root.scene.unit)
            Accessible.role: Accessible.ListItem
            Accessible.name: root.scene.nameOf(modelData.id) + ", " + root.scene.l10n.time(modelData.time)

            Rectangle {
                anchors.fill: parent
                radius: 10 * root.scene.unit
                color: row.isNext ? root.nextFill : Qt.alpha(root.textColor, row.pointed ? 0.08 : 0)
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12 * root.scene.unit
                anchors.rightMargin: 12 * root.scene.unit
                spacing: 12 * root.scene.unit
                Kirigami.Icon {
                    Layout.preferredWidth: Math.round(20 * root.scene.unit)
                    Layout.preferredHeight: Layout.preferredWidth
                    source: Qt.resolvedUrl("../icons/prayer-" + row.modelData.id + ".svg")
                    isMask: true
                    color: row.ink
                }
                SceneText {
                    scene: root.scene
                    Layout.fillWidth: true
                    Layout.topMargin: 2 * root.scene.unit // optical centering on the icon
                    text: root.scene.nameOf(row.modelData.id)
                    font.weight: row.isNext ? Font.Bold : Font.Medium
                    color: row.ink
                    elide: Text.ElideRight
                }
                SceneText {
                    scene: root.scene
                    size: 19
                    Layout.topMargin: 2 * root.scene.unit
                    text: root.scene.l10n.clock(row.modelData.time)
                    font.weight: row.isNext ? Font.Bold : Font.DemiBold
                    color: row.ink
                }
            }
            HoverHandler {
                onHoveredChanged: root.scene.point(row.modelData.id, hovered)
            }
        }
    }
}
