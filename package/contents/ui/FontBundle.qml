import QtQuick

// Loads the bundled OFL variable fonts once per QML engine.
//   arabicFamily   Noto Naskh Arabic: all Arabic text except the prayer name
//   family         Vazirmatn: the same text in English (the naskh has no Latin)
//   displayFamily  Reem Kufi: the large prayer name only
Item {
    id: root
    visible: false
    width: 0
    height: 0

    readonly property bool ready: textLoader.status === FontLoader.Ready
    readonly property string family: ready ? textLoader.name : "Vazirmatn"
    readonly property string arabicFamily: arabicLoader.status === FontLoader.Ready ? arabicLoader.name : "Noto Naskh Arabic"
    readonly property string displayFamily: displayLoader.status === FontLoader.Ready ? displayLoader.name : "Reem Kufi"

    FontLoader {
        id: textLoader
        source: "../fonts/Vazirmatn-Variable.ttf"
    }
    FontLoader {
        id: arabicLoader
        source: "../fonts/NotoNaskhArabic-Variable.ttf"
    }
    FontLoader {
        id: displayLoader
        source: "../fonts/ReemKufi-Variable.ttf"
    }
}
