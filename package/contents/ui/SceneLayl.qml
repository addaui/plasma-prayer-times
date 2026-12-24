import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "code/Sky.js" as Sky

// Layl: a 24-hour dial under the stars. The arc shows the wait, and sweeps to
// the prayer you point at. Stars and moon stay in the corners, off the text.
SceneBase {
    id: root
    implicitWidth: Math.round(327 * unit)
    implicitHeight: Math.ceil(sky.implicitHeight + grid.implicitHeight + dates.implicitHeight + 34 * unit)

    readonly property real nowAngle: valid ? dial.angleOf(prayerState.now) : 0
    // From now to the shown prayer. Kept as a distance, because the angles
    // themselves start over at midnight.
    readonly property real shownSpan: {
        if (!shown) {
            return 0;
        }
        var span = dial.angleOf(shown.time) - dial.angleOf(prayerState.now);
        return shownTomorrow && span < 0 ? span + Math.PI * 2 : span;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            id: sky
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: Math.round(278 * root.unit)

            // Stars, only where the dial is not.
            Repeater {
                model: {
                    var seed = 11;
                    var random = function () {
                        seed = (seed * 16807) % 2147483647;
                        return seed / 2147483647;
                    };
                    var out = [];
                    while (out.length < 34) {
                        var x = random(), y = random();
                        var dx = (x - 0.5) * 327, dy = (y - 0.5) * 278;
                        if (dx * dx + dy * dy > 139 * 139) {
                            out.push({ x: x, y: y, size: 1 + random() * 1.8, rest: 0.25 + random() * 0.4, pace: 1400 + random() * 2600 });
                        }
                    }
                    return out;
                }
                delegate: Rectangle {
                    id: star
                    required property var modelData
                    x: modelData.x * (sky.width - 12) + 6
                    y: modelData.y * (sky.height - 12) + 6
                    width: modelData.size * root.unit
                    height: width
                    radius: width / 2
                    color: "#DDE3FF"
                    opacity: modelData.rest
                    SequentialAnimation on opacity {
                        running: root.live
                        loops: Animation.Infinite
                        NumberAnimation { to: 1; duration: star.modelData.pace; easing.type: Easing.InOutSine }
                        NumberAnimation { to: star.modelData.rest * 0.5; duration: star.modelData.pace; easing.type: Easing.InOutSine }
                    }
                }
            }
            Canvas { // tonight's moon
                id: moon
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14 * root.unit
                width: Math.round(30 * root.unit)
                height: width
                readonly property real phase: root.valid && root.prayerState.hijri ? Sky.moonPhase(root.prayerState.hijri.day) : 0
                onPhaseChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    Sky.drawMoon(ctx, width / 2, height / 2, width * 0.42, phase);
                }
            }

            DialCanvas {
                id: dial
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 4 * root.unit
                width: Math.min(sky.width - 40 * root.unit, sky.height - 18 * root.unit)
                height: width
                thickness: 3 * root.unit
                prayerState: root.prayerState
                nowAngle: root.nowAngle
                toAngle: root.nowAngle + span
                property real span: root.shownSpan
                Behavior on span {
                    enabled: root.motion > 0
                    NumberAnimation { duration: root.motion * 3; easing.type: Easing.OutCubic }
                }

                Repeater {
                    model: root.entries
                    delegate: Rectangle {
                        id: node
                        required property var modelData
                        readonly property real angle: dial.angleOf(modelData.time) - Math.PI / 2
                        readonly property bool lit: modelData.id === root.shownId
                        width: Math.round((lit ? 32 : 25) * root.unit)
                        height: width
                        radius: width / 2
                        x: dial.width / 2 + Math.cos(angle) * dial.ringRadius - width / 2
                        y: dial.height / 2 + Math.sin(angle) * dial.ringRadius - height / 2
                        z: lit ? 1 : 0
                        color: lit ? root.tokens.accentColor : root.tokens.cardColor
                        Behavior on width {
                            enabled: root.motion > 0
                            NumberAnimation { duration: root.motion; easing.type: Easing.OutCubic }
                        }
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Math.round(18 * root.unit)
                            height: width
                            source: Qt.resolvedUrl("../icons/prayer-" + node.modelData.id + ".svg")
                            isMask: true
                            color: node.lit ? root.tokens.accentInk : root.isPast(node.modelData) ? root.tokens.mutedColor : root.tokens.textColor
                        }
                        HoverHandler {
                            onHoveredChanged: root.point(node.modelData.id, hovered)
                        }
                    }
                }
                ColumnLayout {
                    anchors.centerIn: parent
                    width: dial.ringRadius * 2 - 58 * root.unit
                    spacing: 0
                    Text {
                        Layout.fillWidth: true
                        text: root.shownName
                        font.family: root.tokens.displayFamily
                        font.pixelSize: Math.round(44 * root.unit)
                        font.weight: Font.Medium
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        color: root.tokens.textColor
                        textFormat: Text.PlainText
                    }
                    SceneText {
                        scene: root
                        Layout.alignment: Qt.AlignHCenter
                        size: 24
                        text: root.shownTime
                        font.weight: Font.DemiBold
                        color: root.tokens.textColor
                    }
                    SceneText {
                        scene: root
                        Layout.fillWidth: true
                        size: 16
                        text: root.shownTomorrow ? root.l10n.t("tomorrow") + root.l10n.strings.dateSeparator + root.waitText("short") : root.waitText("short")
                        horizontalAlignment: Text.AlignHCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 9
                        font.weight: Font.Medium
                        color: root.tokens.accentColor
                    }
                }
            }
        }

        GridLayout {
            id: grid
            Layout.fillWidth: true
            Layout.leftMargin: 14 * root.unit
            Layout.rightMargin: 14 * root.unit
            Layout.topMargin: 6 * root.unit
            columns: 2
            rowSpacing: 2 * root.unit
            columnSpacing: 14 * root.unit
            Repeater {
                model: root.entries
                delegate: Rectangle {
                    id: cell
                    required property var modelData
                    readonly property bool lit: modelData.id === root.shownId
                    readonly property color ink: lit ? root.tokens.accentColor : root.isPast(modelData) ? root.tokens.mutedColor : root.tokens.textColor
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: Math.round(33 * root.unit)
                    radius: 9 * root.unit
                    color: root.hoveredId === modelData.id ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                    Accessible.role: Accessible.ListItem
                    Accessible.name: root.nameOf(modelData.id) + ", " + root.l10n.time(modelData.time)
                    SceneText {
                        scene: root
                        anchors.left: parent.left
                        anchors.leftMargin: 8 * root.unit
                        anchors.right: cellTime.left
                        anchors.rightMargin: 4 * root.unit
                        anchors.verticalCenter: parent.verticalCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 9
                        size: 17
                        text: root.nameOf(cell.modelData.id)
                        font.weight: cell.lit ? Font.Bold : Font.Medium
                        color: cell.ink
                    }
                    SceneText {
                        id: cellTime
                        scene: root
                        anchors.right: parent.right
                        anchors.rightMargin: 8 * root.unit
                        anchors.verticalCenter: parent.verticalCenter
                        size: 18
                        text: root.l10n.clock(cell.modelData.time)
                        font.weight: cell.lit ? Font.Bold : Font.DemiBold
                        color: cell.ink
                    }
                    HoverHandler {
                        onHoveredChanged: root.point(cell.modelData.id, hovered)
                    }
                }
            }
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
