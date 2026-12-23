import QtQuick

Rectangle {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    implicitWidth: tokens ? tokens.gap("xl") * 2 : 36
    implicitHeight: 1
    color: tokens ? tokens.borderColor : "#33000000"
}
