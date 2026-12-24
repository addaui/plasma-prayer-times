import QtQuick
import QtQuick.Effects

// The picture GitHub shows when the repository is shared (1280x640).
// It is often seen small, so it has fewer and larger parts than the hero.
Page {
    id: page
    pageWidth: 1280
    pageHeight: 640
    sheet.color: "#E9E7F2"

    readonly property int edge: 28
    readonly property int gap: 16
    readonly property int left: 676
    readonly property int gridX: edge + left + gap
    readonly property int gridW: pageWidth - gridX - edge
    readonly property int upper: 344

    component Head: Text {
        font.family: page.display
        font.pixelSize: 38
        font.weight: Font.Medium
        font.wordSpacing: 4
        lineHeightMode: Text.FixedHeight
        lineHeight: Math.round(font.pixelSize * 1.1)
        color: "#23213F"
    }
    component Lifted: MultiEffect {
        shadowEnabled: true
        shadowBlur: 1
        blurMax: 40
        shadowVerticalOffset: 10
        shadowOpacity: 0.42
        shadowColor: "#000000"
    }

    // ---- The name and the widget ----
    Tile {
        x: page.edge
        y: page.edge
        width: page.left
        height: page.pageHeight - page.edge * 2
        radius: 30
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: "#141C46" }
                GradientStop { position: 0.45; color: "#4A3F7C" }
                GradientStop { position: 0.8; color: "#C46A6E" }
                GradientStop { position: 1; color: "#F0A56E" }
            }
        }
        Image { x: 30; y: 40; width: 190; height: 190; source: "../../icon/icon-1024.png"; mipmap: true }
        Head { x: 38; y: 262; text: "Prayer\nTimes"; font.pixelSize: 92; lineHeight: 90; color: "white" }
        Text { x: 42; y: 468; text: "for KDE Plasma 6"; font.family: page.body; font.pixelSize: 30; color: "white" }
        Lifted { source: popup; anchors.fill: popup }
        Shot { id: popup; theme: "ufuq"; hour: 17; minute: 12; zoom: 0.96; x: parent.width - width - 32; anchors.verticalCenter: parent.verticalCenter }
    }

    // ---- Seven themes ----
    Tile {
        x: page.gridX
        y: page.edge
        width: page.gridW
        height: page.upper
        radius: 30
        from: "#2A2A33"
        to: "#0F0F15"
        Head { x: 30; y: 24; text: "Seven themes"; color: "white" }
        Repeater {
            model: [
                { theme: "sadu", at: -112, zoom: 0.68, y: 112, h: 14, m: 10, lang: "en" },
                { theme: "khatt", at: 112, zoom: 0.68, y: 112, h: 14, m: 10, lang: "ar" },
                { theme: "layl", at: 0, zoom: 0.76, y: 84, h: 14, m: 10, lang: "en" }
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

    // ---- Ten languages ----
    Tile {
        x: page.gridX
        y: page.edge + page.upper + page.gap
        width: 312
        height: page.pageHeight - y - page.edge
        radius: 30
        from: "#FFFFFF"
        to: "#F6EEFF"
        Head { x: 28; y: 22; text: "Ten languages" }
        Repeater {
            model: [
                { t: "الفجر", x: 28, y: 70, s: 56, c: "#5443B0" }, { t: "Fajr", x: 184, y: 80, s: 46, c: "#23213F" },
                { t: "晨礼", x: 28, y: 145, s: 40, c: "#C4553B" }, { t: "Subuh", x: 150, y: 143, s: 42, c: "#B0761B" }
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

    // ---- Offline ----
    Tile {
        x: page.gridX + 312 + page.gap
        y: page.edge + page.upper + page.gap
        width: page.gridW - 312 - page.gap
        height: page.pageHeight - y - page.edge
        radius: 30
        from: "#F7B955"
        to: "#EE8F4B"
        Head { x: 26; y: 22; text: "Never\nasks the\ninternet"; color: "#3A1B08" }
    }
}
