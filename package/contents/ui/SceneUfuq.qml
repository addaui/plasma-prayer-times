import QtQuick
import QtQuick.Layouts
import "code/Sky.js" as Sky

// Ufuq (horizon): a living landscape above, a plain readable list below.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        anchors.fill: parent
        spacing: 0

        SkyCanvas {
            id: sky
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: implicitHeight
            Layout.verticalStretchFactor: 3
            implicitHeight: Math.round(268 * root.unit)
            prayerState: root.prayerState
            ms: root.viewMs
            isRtl: root.isRtl
            unit: root.unit
            radius: root.cardRadius
            ground: root.tokens.cardColor

            ColumnLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 22 * root.unit
                anchors.topMargin: 12 * root.unit
                spacing: 0
                RowLayout {
                    spacing: 10 * root.unit
                    Text {
                        Layout.alignment: Qt.AlignBaseline
                        text: root.shownName
                        font.family: root.tokens.displayFamily
                        font.pixelSize: Math.round(44 * root.unit)
                        font.weight: Font.Medium
                        color: "#FFFFFF"
                        textFormat: Text.PlainText
                    }
                    SceneText {
                        scene: root
                        visible: root.shownTomorrow
                        size: 20
                        text: root.l10n.t("tomorrow")
                        font.weight: Font.Medium
                        color: "#FFFFFF"
                        Layout.alignment: Qt.AlignBaseline
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8 * root.unit
                    SceneText {
                        id: timeLabel
                        scene: root
                        size: 23
                        text: root.shownTime
                        font.weight: Font.DemiBold
                        color: "#FFFFFF"
                        Layout.alignment: Qt.AlignBaseline
                    }
                    Item { Layout.fillWidth: true }
                    SceneWait {
                        scene: root
                        size: 17
                        room: root.width - 60 * root.unit - timeLabel.implicitWidth
                        font.weight: Font.Medium
                        color: "#FFFFFF"
                        Layout.alignment: Qt.AlignBaseline
                    }
                }
            }
        }

        SceneRows {
            scene: root
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 10 * root.unit
            Layout.rightMargin: 10 * root.unit
            textColor: root.tokens.textColor
            pastColor: root.tokens.mutedColor
            nextColor: Sky.INK
            nextFill: sky.accent
        }
        SceneDates {
            scene: root
            Layout.fillWidth: true
            Layout.margins: 22 * root.unit
            Layout.topMargin: 10 * root.unit
            Layout.bottomMargin: 14 * root.unit
            color: root.tokens.mutedColor
        }
    }
}
