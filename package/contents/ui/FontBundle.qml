import QtQuick

// Loads the bundled OFL variable fonts once per QML engine.
//   family         Vazirmatn: times, lists, dates, everything small
//   displayFamily  Reem Kufi: the large prayer name only
Item {
    id: root
    visible: false
    width: 0
    height: 0

    readonly property bool ready: textLoader.status === FontLoader.Ready
    readonly property string family: ready ? textLoader.name : "Vazirmatn"
    readonly property string displayFamily: displayLoader.status === FontLoader.Ready ? displayLoader.name : "Reem Kufi"

    FontLoader {
        id: textLoader
        source: "../fonts/Vazirmatn-Variable.ttf"
    }
    FontLoader {
        id: displayLoader
        source: "../fonts/ReemKufi-Variable.ttf"
    }
}
