import QtQuick
import QtQuick.Effects
import "../../../package/contents/ui/code/Duas.js" as Duas

Page {
    id: page
    pageWidth: 1800
    pageHeight: 1200
    sheet.color: "#E9E7F2"

    readonly property int edge: 32
    readonly property int gap: 20
    readonly property int left: 660
    readonly property int gridX: edge + left + gap
    readonly property int gridW: pageWidth - gridX - edge

    component Head: Text {
        font.family: page.display
        font.pixelSize: 46
        font.weight: Font.Medium
        font.wordSpacing: 5
        lineHeightMode: Text.FixedHeight
        lineHeight: Math.round(font.pixelSize * 1.12)
        color: "#23213F"
    }
    component Note: Text {
        font.family: page.body
        font.pixelSize: 22
        lineHeight: 1.12
        color: "#5D5A7C"
        wrapMode: Text.WordWrap
    }
    component Lifted: MultiEffect {
        shadowEnabled: true
        shadowBlur: 1
        blurMax: 48
        shadowVerticalOffset: 14
        shadowOpacity: 0.42
        shadowColor: "#000000"
    }

    // ---- The widget on a desktop ----
    Tile {
        x: page.edge
        y: page.edge
        width: page.left
        height: page.pageHeight - page.edge * 2
        from: "#1B2A5E"
        to: "#E58C6A"
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#141C46" }
                GradientStop { position: 0.45; color: "#4A3F7C" }
                GradientStop { position: 0.78; color: "#C46A6E" }
                GradientStop { position: 1; color: "#F0A56E" }
            }
        }
        Head { x: 44; y: 40; text: "Prayer Times"; font.pixelSize: 92; color: "white" }
        Note { x: 48; y: 166; text: "for KDE Plasma 6"; font.pixelSize: 30; color: "#D9D3F2" }
        Lifted { source: big; anchors.fill: big }
        Shot { id: big; theme: "ufuq"; hour: 17; minute: 12; zoom: 1.62; anchors.horizontalCenter: parent.horizontalCenter; y: 244 }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 76
            color: "#E612131C"
            Shot { strip: true; theme: "ufuq"; hour: 17; minute: 12; zoom: 1.62; anchors.centerIn: parent }
        }
    }

    // ---- Ten languages ----
    Tile {
        x: page.gridX
        y: page.edge
        width: 640
        height: 316
        from: "#FFFFFF"
        to: "#F6EEFF"
        Head { x: 36; y: 30; text: "Speaks ten languages" }
        Item {
            x: 36
            y: 104
            Repeater {
                model: [
                    { t: "الفجر", x: 0, y: 0, s: 74, c: "#5443B0" }, { t: "Fajr", x: 180, y: 14, s: 62, c: "#23213F" },
                    { t: "晨礼", x: 318, y: 10, s: 58, c: "#C4553B" }, { t: "फ़ज्र", x: 474, y: 16, s: 62, c: "#0E5A50" },
                    { t: "İmsak", x: 0, y: 108, s: 54, c: "#0E5A50" }, { t: "Subuh", x: 172, y: 108, s: 54, c: "#B0761B" },
                    { t: "صبح", x: 358, y: 92, s: 62, c: "#23213F" }, { t: "فجر", x: 482, y: 92, s: 62, c: "#5443B0" }
                ]
                Text {
                    required property var modelData
                    x: modelData.x
                    y: modelData.y
                    text: modelData.t
                    font.family: page.display
                    font.pixelSize: modelData.s
                    color: modelData.c
                }
            }
        }
    }

    // ---- Offline ----
    Tile {
        x: page.gridX + 640 + page.gap
        y: page.edge
        width: page.gridW - 640 - page.gap
        height: 316
        from: "#F4E6D2"
        to: "#E6CBA6"
        Head { x: 34; y: 30; text: "Never asks\nthe internet"; color: "#2E1B10" }
        Note { x: 36; y: 220; width: parent.width - 66; text: "Calculated on your computer.\nNo account, no tracking."; color: "#6B5140" }
    }

    // ---- Seven themes ----
    Tile {
        x: page.gridX
        y: page.edge + 316 + page.gap
        width: 700
        height: 470
        from: "#2A2A33"
        to: "#0F0F15"
        Head { x: 36; y: 30; text: "Seven themes, each its own world"; font.pixelSize: 41; color: "white" }
        Repeater {
            model: [
                { theme: "fajr", at: -290, zoom: 0.68, y: 176, h: 13, m: 1, lang: "en" },
                { theme: "sahar", at: 290, zoom: 0.68, y: 176, h: 17, m: 0, lang: "en" },
                { theme: "sadu", at: -168, zoom: 0.78, y: 146, h: 14, m: 10, lang: "en" },
                { theme: "khatt", at: 168, zoom: 0.78, y: 146, h: 14, m: 10, lang: "ar" },
                { theme: "layl", at: 0, zoom: 0.86, y: 112, h: 14, m: 10, lang: "en" }
            ]
            Item {
                id: slot
                required property var modelData
                anchors.fill: parent
                Lifted { source: card; anchors.fill: card }
                Shot {
                    id: card
                    theme: slot.modelData.theme
                    hour: slot.modelData.h
                    minute: slot.modelData.m
                    lang: slot.modelData.lang
                    zoom: slot.modelData.zoom
                    x: (parent.width - width) / 2 + slot.modelData.at
                    y: slot.modelData.y
                }
            }
        }
    }

    // ---- Duas ----
    Tile {
        x: page.gridX + 700 + page.gap
        y: page.edge + 316 + page.gap
        width: page.gridW - 700 - page.gap
        height: page.pageHeight - y - page.edge
        from: "#15423A"
        to: "#0B241F"
        Head { x: 32; y: 30; text: "A new dua\nevery hour"; color: "#F6EEDC" }
        Text {
            x: 32
            y: 160
            width: parent.width - 64
            text: Duas.LIST.filter(function (d) { return d.ar.indexOf("رَبَّنَا آتِنَا مِنْ لَدُنْكَ") >= 0; }).concat(Duas.LIST)[0].ar
            font.family: page.naskh
            font.pixelSize: 54
            lineHeight: 1.0
            color: "#F5B942"
            horizontalAlignment: Text.AlignRight
            wrapMode: Text.WordWrap
        }
        Note { x: 34; anchors.bottom: parent.bottom; anchors.bottomMargin: 34; width: parent.width - 60; text: "24 from the Quran and hadith, each with its source."; color: "#A9C4B8" }
    }

    // ---- Layout editor ----
    Tile {
        x: page.gridX
        y: page.edge + 316 + 470 + page.gap * 2
        width: 440
        height: page.pageHeight - y - page.edge
        from: "#CFE3F7"
        to: "#A9C8EA"
        Head { x: 32; y: 26; text: "Drag it your way"; color: "#10263F" }
        Tile {
            x: 32
            y: 100
            width: 620
            height: 340
            radius: 16
            Image { width: 620; fillMode: Image.PreserveAspectFit; source: "editor-crop.png"; mipmap: true }
        }
    }

    // ---- Athan ----
    Tile {
        x: page.gridX + 440 + page.gap
        y: page.edge + 316 + 470 + page.gap * 2
        width: 240
        height: page.pageHeight - y - page.edge
        from: "#F7B955"
        to: "#EE8F4B"
        Head { x: 28; y: 26; text: "Your athan,\non time"; font.pixelSize: 35; color: "#3A1B08" }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 34
            spacing: 9
            Repeater {
                model: [26, 58, 96, 70, 122, 88, 48, 78, 36]
                Rectangle {
                    required property int modelData
                    width: 11
                    height: modelData
                    radius: 5.5
                    color: "#3A1B08"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
