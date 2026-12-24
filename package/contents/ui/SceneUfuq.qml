import QtQuick
import QtQuick.Layouts
import "code/Sky.js" as Sky

// Ufuq (horizon): a living landscape above, a plain readable list below.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    implicitHeight: column.implicitHeight

    readonly property double targetMs: hovered ? hovered.time : valid ? Math.floor(prayerState.now / 60000) * 60000 : 0
    // Pointing at a prayer sends the sun there; the clock's own ticks just jump.
    property double viewMs: 0
    property bool ready: false
    Component.onCompleted: {
        viewMs = targetMs;
        ready = true;
    }
    onTargetMsChanged: {
        if (!ready) {
            return;
        }
        travel.stop();
        if (motion > 0 && Math.abs(targetMs - viewMs) > 120000) {
            travel.from = viewMs;
            travel.to = targetMs;
            travel.start();
        } else {
            viewMs = targetMs;
        }
    }
    NumberAnimation {
        id: travel
        target: root
        property: "viewMs"
        duration: root.motion * 4
        easing.type: Easing.InOutCubic
    }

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
                        scene: root
                        size: 23
                        text: root.shownTime
                        font.weight: Font.DemiBold
                        color: "#FFFFFF"
                        Layout.alignment: Qt.AlignBaseline
                    }
                    Item { Layout.fillWidth: true }
                    SceneText {
                        scene: root
                        size: 17
                        text: root.shownWait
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
