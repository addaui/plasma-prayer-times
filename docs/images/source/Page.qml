import QtQuick
import QtQuick.Window
import "../../../package/contents/ui" as Ui

// Shows one picture in a window and saves it at twice its size:
//   QT_SCALE_FACTOR=2 qml docs/images/source/Hero.qml -- /path/to/hero.png
Window {
    id: page
    default property alias content: sheet.data
    property alias sheet: sheet
    property int pageWidth: 1600
    property int pageHeight: 900
    readonly property string display: fonts.displayFamily
    readonly property string body: fonts.family
    readonly property string naskh: fonts.arabicFamily
    visible: true
    width: pageWidth
    height: pageHeight
    Ui.FontBundle { id: fonts }
    Rectangle {
        id: sheet
        width: page.pageWidth
        height: page.pageHeight
    }
    MouseArea { anchors.fill: parent; z: 1; hoverEnabled: true } // keeps the pointer off the widgets
    Timer {
        interval: 3500
        running: true
        onTriggered: sheet.grabToImage(function (result) {
            result.saveToFile(Qt.application.arguments[Qt.application.arguments.length - 1]);
            Qt.quit();
        }, Qt.size(page.pageWidth, page.pageHeight))
    }
}
