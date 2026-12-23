import QtQuick

// Loads the bundled OFL font files once per QML engine.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    readonly property bool ready: regularLoader.status === FontLoader.Ready
    readonly property string family: ready ? regularLoader.name : "IBM Plex Sans Arabic"

    FontLoader {
        id: regularLoader
        source: "../fonts/IBMPlexSansArabic-Regular.ttf"
    }
    FontLoader {
        id: mediumLoader
        source: "../fonts/IBMPlexSansArabic-Medium.ttf"
    }
    FontLoader {
        id: semiBoldLoader
        source: "../fonts/IBMPlexSansArabic-SemiBold.ttf"
    }
    FontLoader {
        id: boldLoader
        source: "../fonts/IBMPlexSansArabic-Bold.ttf"
    }
}
