import QtQuick
import QtQuick.Layouts

// Sadu: a strip of Bedouin cloth that is woven while you wait, and finished
// when the prayer begins.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    implicitHeight: Math.ceil(head.implicitHeight + cloth.implicitHeight + rows.implicitHeight + dates.implicitHeight + 62 * unit)

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            id: head
            Layout.fillWidth: true
            Layout.leftMargin: 22 * root.unit
            Layout.rightMargin: 22 * root.unit
            Layout.topMargin: 14 * root.unit
            Layout.bottomMargin: 12 * root.unit
            spacing: 14 * root.unit
            Text {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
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
            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter
                Layout.maximumWidth: 158 * root.unit
                spacing: 0
                SceneText {
                    scene: root
                    Layout.alignment: Qt.AlignRight
                    size: 23
                    text: root.shownTime
                    font.weight: Font.Bold
                    color: root.tokens.textColor
                }
                SceneText {
                    scene: root
                    Layout.fillWidth: true
                    size: 15.5
                    text: root.shownTomorrow ? root.l10n.t("tomorrow") + root.l10n.strings.dateSeparator + root.waitText("short") : root.shownWait
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignRight
                    color: root.tokens.accentColor
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                }
            }
        }
        WeaveCanvas {
            id: cloth
            Layout.fillWidth: true
            implicitHeight: Math.round(96 * root.unit)
            Layout.preferredHeight: implicitHeight + root.extra * 0.3
            shownId: root.shownId
            progress: root.filled
            isRtl: root.isRtl
        }
        SceneRows {
            id: rows
            scene: root
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 10 * root.unit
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
            Layout.leftMargin: 22 * root.unit
            Layout.rightMargin: 22 * root.unit
            Layout.topMargin: 12 * root.unit
            Layout.bottomMargin: 14 * root.unit
            color: root.tokens.mutedColor
        }
    }
}
