import QtQuick
import QtQuick.Layouts

// Sahar: a clay wall whose openings light up as the prayers pass.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    implicitHeight: Math.ceil(wall.implicitHeight + rows.implicitHeight + dates.implicitHeight + 28 * unit)

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        WallCanvas {
            id: wall
            Layout.fillWidth: true
            implicitHeight: Math.round(186 * root.unit)
            Layout.preferredHeight: implicitHeight + root.extra * 0.35
            prayerState: root.prayerState
            ms: root.viewMs
            shownId: root.shownId
            isRtl: root.isRtl
            unit: root.unit
            radius: root.cardRadius
            ground: root.tokens.cardColor
            NumberAnimation on reveal {
                from: 0
                to: 1
                duration: root.motion * 6
                running: root.motion > 0
            }

            ColumnLayout {
                anchors.left: parent.left
                anchors.leftMargin: 22 * root.unit
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -6 * root.unit
                width: parent.width - 172 * root.unit
                spacing: 0
                Text {
                    Layout.fillWidth: true
                    text: root.shownName
                    font.family: root.tokens.displayFamily
                    font.pixelSize: Math.round(46 * root.unit)
                    font.weight: Font.Medium
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 12
                    color: root.tokens.textColor
                    horizontalAlignment: Text.AlignLeft
                    textFormat: Text.PlainText
                }
                SceneText {
                    scene: root
                    size: 23
                    text: root.shownTime
                    font.weight: Font.Bold
                    color: root.tokens.textColor
                }
                SceneText {
                    scene: root
                    Layout.fillWidth: true
                    size: 16
                    text: root.shownTomorrow ? root.l10n.t("tomorrow") + root.l10n.strings.dateSeparator + root.waitText("short") : root.shownWait
                    font.weight: Font.DemiBold
                    color: root.tokens.textColor
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                }
            }
        }
        SceneRows {
            id: rows
            scene: root
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 10 * root.unit
            Layout.rightMargin: 10 * root.unit
            textColor: root.tokens.textColor
            pastColor: root.tokens.mutedColor
            nextColor: root.tokens.accentInk
            nextFill: root.tokens.accentColor
        }
        SceneDates {
            id: dates
            scene: root
            Layout.fillWidth: true
            Layout.margins: 22 * root.unit
            Layout.topMargin: 12 * root.unit
            Layout.bottomMargin: 14 * root.unit
            color: root.tokens.mutedColor
        }
    }
}
