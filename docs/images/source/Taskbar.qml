import QtQuick

// The same taskbar card through the day, each time in another theme and language.
Page {
    id: page
    pageWidth: 1200
    pageHeight: 470
    sheet.color: "#1A1B22"
    readonly property var twoLines: ({ sections: [
        { direction: "row", align: "center", gap: "s", items: [{ type: "next.name", props: { size: "s", showTomorrowHint: false } }, { type: "next.time", props: { size: "s" } }, { type: "countdown", props: { format: "short", prefix: true, size: "xs", emphasis: "accent" } }] },
        { direction: "row", align: "center", gap: "s", items: [{ type: "dua", props: { showSource: false, width: "content", size: "s" } }] }
    ] })
    Grid {
        anchors.centerIn: parent
        columns: 2
        columnSpacing: 40
        rowSpacing: 30
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        Shot { strip: true; zoom: 1.9; theme: "ufuq"; hour: 5; minute: 50; lang: "en" }
        Shot { strip: true; zoom: 1.9; theme: "layl"; hour: 13; minute: 20; lang: "ar"; layout: page.twoLines; art: false }
        Shot { strip: true; zoom: 1.9; theme: "sahar"; hour: 14; minute: 10; lang: "tr" }
        Shot { strip: true; zoom: 1.9; theme: "sadu"; hour: 11; minute: 0; lang: "zh" }
        Shot { strip: true; zoom: 1.9; theme: "khatt"; hour: 16; minute: 50; lang: "ar" }
        Shot { strip: true; zoom: 1.9; theme: "zellij"; hour: 18; minute: 20; lang: "id" }
    }
}
