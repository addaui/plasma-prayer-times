import QtQuick

// A quiet dusk for the desktop screenshot.
Page {
    pageWidth: 1280
    pageHeight: 800
    sheet.gradient: Gradient {
        GradientStop { position: 0; color: "#141C46" }
        GradientStop { position: 0.45; color: "#4A3F7C" }
        GradientStop { position: 0.8; color: "#C46A6E" }
        GradientStop { position: 1; color: "#F0A56E" }
    }
}
