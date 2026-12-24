import QtQuick
import QtQuick.Effects

Page {
    id: page
    pageWidth: 1580
    pageHeight: 1300
    sheet.color: "#E9E7F2"
    component Line: Row {
        id: line
        property var shots: []
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 48
        Repeater {
            model: line.shots
            Item {
                id: cell
                required property var modelData
                width: 326
                height: 605
                Text { text: cell.modelData.name; font.family: page.display; font.pixelSize: 32; color: "#23213F" }
                Text { y: 38; text: cell.modelData.note; font.family: page.body; font.pixelSize: 16; color: "#5D5A7C" }
                MultiEffect { source: card; anchors.fill: card; shadowEnabled: true; shadowBlur: 1; shadowVerticalOffset: 10; shadowOpacity: 0.28 }
                Shot { id: card; y: 78; zoom: 1; theme: cell.modelData.theme; hour: cell.modelData.h; minute: cell.modelData.m; lang: cell.modelData.lang }
            }
        }
    }
    Column {
        anchors.centerIn: parent
        width: parent.width
        spacing: 34
        Line {
            shots: [
                { name: "Ufuq", note: "the sky outside, right now", theme: "ufuq", h: 17, m: 12, lang: "en" },
                { name: "Layl", note: "the day as a dial of stars", theme: "layl", h: 19, m: 40, lang: "en" },
                { name: "Khatt", note: "the prayer's name, filling up", theme: "khatt", h: 14, m: 10, lang: "ar" },
                { name: "Sadu", note: "Bedouin cloth, woven as you wait", theme: "sadu", h: 14, m: 40, lang: "en" }
            ]
        }
        Line {
            shots: [
                { name: "Sahar", note: "a clay wall that lights up", theme: "sahar", h: 17, m: 0, lang: "en" },
                { name: "Fajr", note: "dawn colors that drift", theme: "fajr", h: 11, m: 30, lang: "ar" },
                { name: "Zellij", note: "a rosette, petal by petal", theme: "zellij", h: 14, m: 30, lang: "en" }
            ]
        }
    }
}
