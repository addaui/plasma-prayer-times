import QtQuick

Page {
    id: page
    pageWidth: 1500
    pageHeight: 620
    sheet.color: "#E9E7F2"
    Row {
        anchors.centerIn: parent
        spacing: 26
        Repeater {
            model: [{ l: "ar", t: "layl" }, { l: "zh", t: "sahar" }, { l: "hi", t: "ufuq" }, { l: "ur", t: "khatt" }]
            Shot { required property var modelData; lang: modelData.l; theme: modelData.t; hour: 14; minute: 5 }
        }
    }
}
