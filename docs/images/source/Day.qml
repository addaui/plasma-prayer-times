import QtQuick
import QtQuick.Window

// One day of the widget in three themes, as numbered pictures for day.webp:
//   QT_SCALE_FACTOR=1 qml docs/images/source/Day.qml -- /an/empty/folder
Window {
    id: page
    property int frame: 0
    readonly property int step: 15 // minutes between two pictures
    readonly property int frames: 24 * 60 / step
    readonly property int time: (4 * 60 + frame * step) % (24 * 60)
    readonly property string folder: Qt.application.arguments[Qt.application.arguments.length - 1]
    visible: true
    width: 1120
    height: 600
    color: "transparent"
    Item {
        id: sheet
        anchors.fill: parent
        Row {
            anchors.centerIn: parent
            spacing: 36
            Repeater {
                model: ["layl", "ufuq", "khatt"]
                Shot {
                    required property string modelData
                    anchors.verticalCenter: parent.verticalCenter
                    theme: modelData
                    hour: Math.floor(page.time / 60)
                    minute: page.time % 60
                }
            }
        }
    }
    Timer {
        interval: page.frame === 0 ? 2500 : 330
        running: true
        repeat: true
        onTriggered: sheet.grabToImage(function (result) {
            result.saveToFile(page.folder + "/" + String(page.frame).padStart(3, "0") + ".png");
            page.frame++;
            if (page.frame === page.frames) {
                Qt.quit();
            }
        })
    }
}
