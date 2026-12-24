import QtQuick
import QtQuick.Layouts

// Khatt (script): the prayer's name, as large as the card allows, is also the
// progress bar. Its letters fill with color as the wait passes.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    // Summed from the parts: the column's own implicit height includes `extra`.
    implicitHeight: Math.ceil(header.implicitHeight + poster.implicitHeight + rows.implicitHeight + dates.implicitHeight + 40 * unit)

    ColumnLayout {
        id: column
        anchors.fill: parent
        spacing: 0

        RowLayout {
            id: header
            Layout.fillWidth: true
            Layout.leftMargin: 24 * root.unit
            Layout.rightMargin: 24 * root.unit
            Layout.topMargin: 16 * root.unit
            SceneText {
                id: timeLabel
                scene: root
                size: 26
                text: root.shownTime
                font.weight: Font.DemiBold
                color: root.tokens.textColor
                Layout.alignment: Qt.AlignBaseline
            }
            SceneText {
                id: tomorrowLabel
                scene: root
                visible: root.shownTomorrow
                size: 17
                text: root.l10n.t("tomorrow")
                color: root.tokens.textColor
                Layout.alignment: Qt.AlignBaseline
            }
            Item { Layout.fillWidth: true }
            SceneText {
                id: waitLabel
                scene: root
                size: 17
                TextMetrics {
                    id: longWait
                    font: waitLabel.font
                    text: root.shownWait
                }
                // The long wording when it fits beside the time, else the short one.
                readonly property real room: root.width - 48 * root.unit - timeLabel.implicitWidth
                    - (root.shownTomorrow ? tomorrowLabel.implicitWidth : 0) - header.spacing * 3
                text: longWait.advanceWidth <= room ? root.shownWait : root.waitText("short")
                font.weight: Font.DemiBold
                color: root.tokens.accentColor
                Layout.alignment: Qt.AlignBaseline
            }
        }

        Item {
            id: poster
            Layout.fillWidth: true
            Layout.leftMargin: 22 * root.unit
            Layout.rightMargin: 22 * root.unit
            // Extra height makes the name larger before it spreads the rows.
            implicitHeight: Math.round(146 * root.unit)
            Layout.preferredHeight: implicitHeight + Math.min(root.extra * 0.6, implicitHeight * 0.7)

            TextMetrics {
                id: measure
                font.family: root.tokens.displayFamily
                font.pixelSize: 100
                font.weight: Font.Medium
                text: root.shownName
            }
            readonly property real namePx: Math.max(10, Math.floor(Math.min(height * 0.85, 95 * width / Math.max(1, measure.advanceWidth))))
            readonly property real nameBaseline: Math.round(height * 0.685)

            Text {
                id: name
                anchors.left: parent.left
                y: poster.nameBaseline - baselineOffset
                text: root.shownName
                font.family: root.tokens.displayFamily
                font.pixelSize: poster.namePx
                font.weight: Font.Medium
                color: root.tokens.textColor
                textFormat: Text.PlainText
            }
            Item {
                anchors.left: name.left
                y: 0
                height: parent.height
                width: name.width * root.elapsed
                clip: true
                Behavior on width {
                    enabled: root.motion > 0
                    NumberAnimation { duration: root.motion * 2; easing.type: Easing.OutCubic }
                }
                Text {
                    anchors.left: parent.left
                    y: name.y
                    text: name.text
                    font: name.font
                    color: root.tokens.accentColor
                    textFormat: Text.PlainText
                }
            }
        }

        SceneRows {
            id: rows
            scene: root
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 12 * root.unit
            Layout.rightMargin: 12 * root.unit
            textColor: root.tokens.textColor
            pastColor: root.tokens.mutedColor
            nextColor: root.tokens.accentColor
        }
        SceneDates {
            id: dates
            scene: root
            Layout.fillWidth: true
            Layout.margins: 24 * root.unit
            Layout.topMargin: 10 * root.unit
            Layout.bottomMargin: 14 * root.unit
            color: root.tokens.mutedColor
        }
    }
}
