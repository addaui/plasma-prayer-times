import QtQuick
import "code/ThemePresets.js" as ThemePresets

// The small picture of a theme in the Appearance page.
Rectangle {
    id: root
    property var theme
    property var prayerState
    property string displayFamily: ""
    readonly property string scene: theme && theme.scene ? theme.scene : ""

    radius: 5
    gradient: Gradient {
        GradientStop { position: 0.0; color: root.theme.gradientTop }
        GradientStop { position: 1.0; color: root.theme.gradientBottom }
    }

    Loader {
        anchors.fill: parent
        active: root.scene === "sahar"
        sourceComponent: WallCanvas {
            prayerState: root.prayerState
            ms: root.prayerState.now
            shownId: "asr"
            isRtl: true
            bare: true
            radius: root.radius
        }
    }
    Loader {
        anchors.fill: parent
        active: root.scene === "fajr"
        sourceComponent: DawnCanvas {
            radius: root.radius
            tints: ThemePresets.dawn("maghrib")
            Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.8
                height: parent.height * 0.34
                radius: 6
                color: "#A6FFFFFF"
                Rectangle {
                    x: 2 + (parent.width - 4) / 6
                    y: 2
                    width: (parent.width - 4) / 6
                    height: parent.height - 4
                    radius: 4
                    color: root.theme.accent
                }
            }
        }
    }
    Loader {
        anchors.fill: parent
        active: root.scene === "layl"
        sourceComponent: Item {
            DialCanvas {
                id: ring
                anchors.centerIn: parent
                width: parent.height * 0.98
                height: width
                thickness: 2
                prayerState: root.prayerState
                nowAngle: angleOf(root.prayerState.today.asr)
                toAngle: angleOf(root.prayerState.today.isha)
            }
            Repeater {
                model: [[0.08, 0.25], [0.16, 0.7], [0.24, 0.35], [0.8, 0.2], [0.9, 0.6], [0.76, 0.8]]
                Rectangle {
                    required property var modelData
                    x: parent.width * modelData[0]
                    y: parent.height * modelData[1]
                    width: 2
                    height: 2
                    radius: 1
                    color: "#DDE3FF"
                }
            }
        }
    }
    Rectangle {
        visible: root.scene === ""
        anchors.centerIn: parent
        width: parent.height * 0.42
        height: width
        radius: width / 2
        color: root.theme.accent
    }
    Loader {
        anchors.fill: parent
        active: root.scene === "ufuq"
        sourceComponent: SkyCanvas {
            prayerState: root.prayerState
            ms: root.prayerState.today.maghrib - 25 * 60000
            isRtl: true
            unit: height / 118
            clearTop: 20
            radius: root.radius
            ground: root.theme.card
        }
    }
    Loader {
        anchors.fill: parent
        active: root.scene === "khatt"
        sourceComponent: Item {
            Text {
                id: word
                anchors.centerIn: parent
                text: "خط"
                font.family: root.displayFamily
                font.pixelSize: Math.round(parent.height * 0.72)
                font.weight: Font.Medium
                color: root.theme.text
            }
            Item {
                anchors.right: word.right
                width: word.width * 0.55
                height: parent.height
                clip: true
                Text {
                    anchors.right: parent.right
                    y: word.y
                    text: word.text
                    font: word.font
                    color: root.theme.accent
                }
            }
        }
    }
    Loader {
        anchors.fill: parent
        anchors.margins: 4
        active: root.scene === "zellij"
        sourceComponent: Row {
            spacing: 3
            Repeater {
                model: ["fajr", "dhuhr", "maghrib"]
                Rectangle {
                    required property string modelData
                    required property int index
                    readonly property var glaze: ThemePresets.glaze(modelData)
                    width: (parent.width - 6) / 3
                    height: parent.height
                    radius: 4
                    color: glaze.tile
                    Rosette {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) - 6
                        height: width
                        ink: parent.glaze.ink
                        progress: [1, 0.625, 0.25][parent.index]
                    }
                }
            }
        }
    }
    Loader {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height * 0.76
        active: root.scene === "sadu"
        sourceComponent: WeaveCanvas {
            shownId: "asr"
            progress: 0.7
        }
    }
}
