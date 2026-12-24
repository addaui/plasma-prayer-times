import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "code/ThemePresets.js" as ThemePresets

// Fajr: the time in the middle of slowly drifting dawn colors, and the day as a
// glass strip. Every prayer has its own colors.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    implicitHeight: Math.ceil(hero.implicitHeight + strip.implicitHeight + dates.implicitHeight + 38 * unit)

    DawnCanvas {
        anchors.fill: parent
        radius: root.cardRadius
        tints: ThemePresets.dawn(root.shownId)
        fade: root.motion * 3
        drifting: root.live
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            id: hero
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: Math.round(202 * root.unit)
            ColumnLayout {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 4 * root.unit
                width: parent.width - 40 * root.unit
                spacing: 0
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.shownName
                    font.family: root.tokens.displayFamily
                    font.pixelSize: Math.round(34 * root.unit)
                    font.weight: Font.Medium
                    color: root.tokens.textColor
                    textFormat: Text.PlainText
                }
                SceneText {
                    scene: root
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: -10 * root.unit
                    Layout.bottomMargin: -10 * root.unit
                    size: 66
                    text: root.shown ? root.l10n.clock(root.shown.time) : ""
                    font.weight: Font.Medium
                    color: root.tokens.textColor
                }
                SceneText {
                    scene: root
                    Layout.alignment: Qt.AlignHCenter
                    size: 17
                    text: (root.shownTomorrow ? root.l10n.t("tomorrow") + root.l10n.strings.dateSeparator : "") + root.shownWait
                    font.weight: Font.DemiBold
                    color: root.tokens.textColor
                }
            }
        }

        Rectangle {
            id: strip
            Layout.fillWidth: true
            Layout.leftMargin: 12 * root.unit
            Layout.rightMargin: 12 * root.unit
            implicitHeight: Math.round(96 * root.unit)
            radius: 16 * root.unit
            color: "#A6FFFFFF"

            Rectangle { // glides to the shown time
                readonly property int at: {
                    for (var i = 0; i < root.entries.length; i++) {
                        if (root.entries[i].id === root.shownId) {
                            return i;
                        }
                    }
                    return 0;
                }
                readonly property real cell: (strip.width - 8 * root.unit) / 6
                x: 4 * root.unit + cell * (root.isRtl ? 5 - at : at)
                y: 4 * root.unit
                width: cell
                height: strip.height - 8 * root.unit
                radius: 12 * root.unit
                color: root.tokens.accentColor
                Behavior on x {
                    enabled: root.motion > 0
                    NumberAnimation { duration: root.motion * 1.6; easing.type: Easing.OutCubic }
                }
            }
            RowLayout {
                anchors.fill: parent
                anchors.margins: 4 * root.unit
                spacing: 0
                Repeater {
                    model: root.entries
                    delegate: Item {
                        id: stop
                        required property var modelData
                        readonly property bool lit: modelData.id === root.shownId
                        readonly property color ink: lit ? root.tokens.accentInk : root.isPast(modelData) ? root.tokens.mutedColor : root.tokens.textColor
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        Accessible.role: Accessible.ListItem
                        Accessible.name: root.nameOf(modelData.id) + ", " + root.l10n.time(modelData.time)
                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width - 4 * root.unit
                            spacing: 1 * root.unit
                            Kirigami.Icon {
                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredWidth: Math.round(20 * root.unit)
                                Layout.preferredHeight: Layout.preferredWidth
                                source: Qt.resolvedUrl("../icons/prayer-" + stop.modelData.id + ".svg")
                                isMask: true
                                color: stop.ink
                            }
                            SceneText {
                                scene: root
                                Layout.fillWidth: true
                                size: 14
                                text: root.nameOf(stop.modelData.id)
                                horizontalAlignment: Text.AlignHCenter
                                fontSizeMode: Text.HorizontalFit
                                minimumPixelSize: 8
                                font.weight: Font.Medium
                                color: stop.ink
                            }
                            SceneText {
                                scene: root
                                Layout.fillWidth: true
                                size: 16
                                text: root.l10n.clock(stop.modelData.time)
                                horizontalAlignment: Text.AlignHCenter
                                fontSizeMode: Text.HorizontalFit
                                minimumPixelSize: 8
                                font.weight: Font.Bold
                                color: stop.ink
                            }
                        }
                        HoverHandler {
                            onHoveredChanged: root.point(stop.modelData.id, hovered)
                        }
                    }
                }
            }
        }
        SceneDates {
            id: dates
            scene: root
            Layout.fillWidth: true
            Layout.margins: 22 * root.unit
            Layout.topMargin: 14 * root.unit
            Layout.bottomMargin: 14 * root.unit
            color: root.tokens.textColor
        }
    }
}
