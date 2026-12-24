import QtQuick

// The picture GitHub shows when the repository is shared (1280x640).
Page {
    id: page
    pageWidth: 1280
    pageHeight: 640
    sheet.gradient: Gradient {
        GradientStop { position: 0; color: "#1c4a4c" }
        GradientStop { position: 1; color: "#0d1c22" }
    }
    Image {
        x: 90
        anchors.verticalCenter: parent.verticalCenter
        width: 440
        height: 440
        source: "../../icon/icon-1024.png"
        mipmap: true
    }
    Column {
        x: 600
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14
        Text { text: "Prayer Times"; color: "#f3e4c8"; font.family: page.display; font.pixelSize: 96 }
        Text { text: "for KDE Plasma 6"; color: "#e2b25f"; font.family: page.body; font.pixelSize: 38 }
        Text { text: "Offline. Six themes. Ten languages."; color: "#b7d0cd"; font.family: page.body; font.pixelSize: 30; topPadding: 18 }
    }
}
