import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "code/ThemePresets.js" as ThemePresets

// Zellij (tilework): one bright tile for the shown prayer, small ones for the
// day. Every prayer has its own glaze.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    // Summed from the parts: the column's own implicit height includes `extra`.
    implicitHeight: Math.ceil(hero.implicitHeight + grid.implicitHeight + dates.implicitHeight + gap * 2 + 26 * unit)

    readonly property var glaze: ThemePresets.glaze(shownId)
    readonly property real gap: Math.round(8 * unit)

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 12 * root.unit
        spacing: root.gap

        Rectangle {
            id: hero
            Layout.fillWidth: true
            implicitHeight: Math.round(168 * root.unit)
            Layout.preferredHeight: implicitHeight + root.extra * 0.45
            radius: 14 * root.unit
            color: root.glaze.tile
            Behavior on color {
                enabled: root.motion > 0
                ColorAnimation { duration: root.motion }
            }

            Rosette {
                id: rosette
                anchors.right: parent.right
                anchors.rightMargin: 12 * root.unit
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(Math.min(hero.height - 50 * root.unit, hero.width * 0.4))
                height: width
                isRtl: root.isRtl
                ink: root.glaze.ink
                progress: root.elapsed
                Behavior on progress {
                    enabled: root.motion > 0
                    NumberAnimation { duration: root.motion * 2; easing.type: Easing.OutCubic }
                }
            }
            ColumnLayout {
                anchors.left: parent.left
                anchors.right: rosette.left
                anchors.leftMargin: 16 * root.unit
                anchors.rightMargin: 6 * root.unit
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                SceneText {
                    scene: root
                    Layout.fillWidth: true
                    size: 16
                    text: root.shownWait
                    font.weight: Font.DemiBold
                    color: root.glaze.ink
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 9
                }
                Text {
                    Layout.fillWidth: true
                    text: root.shownName
                    font.family: root.tokens.displayFamily
                    font.pixelSize: Math.round(46 * root.unit)
                    font.weight: Font.Medium
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 12
                    color: root.glaze.ink
                    horizontalAlignment: Text.AlignLeft
                    textFormat: Text.PlainText
                }
                RowLayout {
                    spacing: 8 * root.unit
                    SceneText {
                        scene: root
                        size: 24
                        text: root.shownTime
                        font.weight: Font.Bold
                        color: root.glaze.ink
                        Layout.alignment: Qt.AlignBaseline
                    }
                    SceneText {
                        scene: root
                        visible: root.shownTomorrow
                        size: 15
                        text: root.l10n.t("tomorrow")
                        font.weight: Font.DemiBold
                        color: root.glaze.ink
                        Layout.alignment: Qt.AlignBaseline
                    }
                }
            }
        }

        GridLayout {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            rowSpacing: root.gap
            columnSpacing: root.gap

            Repeater {
                model: root.entries
                delegate: Rectangle {
                    id: tile
                    required property var modelData
                    readonly property bool lit: root.shown === modelData || root.hoveredId === modelData.id || (!root.hovered && modelData.isNext)
                    readonly property var own: ThemePresets.glaze(modelData.id)
                    readonly property color ink: lit ? own.ink : root.isPast(modelData) ? root.tokens.mutedColor : root.tokens.textColor
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1 // equal columns
                    implicitHeight: Math.round(76 * root.unit)
                    radius: 12 * root.unit
                    color: lit ? own.tile : root.isPast(modelData) ? "#211B29" : "#2D2538"
                    border.width: modelData.isNext && !lit ? 2 : 0
                    border.color: own.tile
                    Behavior on color {
                        enabled: root.motion > 0
                        ColorAnimation { duration: root.motion / 2 }
                    }
                    Accessible.role: Accessible.ListItem
                    Accessible.name: root.nameOf(modelData.id) + ", " + root.l10n.time(modelData.time)

                    ColumnLayout {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 9 * root.unit
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0
                        RowLayout {
                            spacing: 4 * root.unit
                            Kirigami.Icon {
                                Layout.preferredWidth: Math.round(17 * root.unit)
                                Layout.preferredHeight: Layout.preferredWidth
                                source: Qt.resolvedUrl("../icons/prayer-" + tile.modelData.id + ".svg")
                                isMask: true
                                color: tile.ink
                            }
                            SceneText {
                                scene: root
                                Layout.fillWidth: true
                                size: 15.5
                                text: root.nameOf(tile.modelData.id)
                                font.weight: Font.Medium
                                color: tile.ink
                                fontSizeMode: Text.HorizontalFit
                                minimumPixelSize: 9
                            }
                        }
                        SceneText {
                            scene: root
                            size: 23
                            text: root.l10n.clock(tile.modelData.time)
                            font.weight: Font.DemiBold
                            color: tile.ink
                        }
                    }
                    HoverHandler {
                        onHoveredChanged: root.point(tile.modelData.id, hovered)
                    }
                }
            }
        }
        SceneDates {
            id: dates
            scene: root
            Layout.fillWidth: true
            Layout.leftMargin: 8 * root.unit
            Layout.rightMargin: 8 * root.unit
            color: root.tokens.mutedColor
        }
    }
}
