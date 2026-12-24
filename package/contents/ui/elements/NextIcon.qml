import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string prayerId: prayerState && prayerState.isValid && prayerState.next ? prayerState.next.id : "fajr"
    readonly property real iconSize: tokens ? tokens.iconPx(props.size || "m") : 24
    readonly property color iconColor: tokens ? tokens.inkOf(element, "accent") : "#0F6B4F"

    implicitWidth: iconSize
    implicitHeight: iconSize

    Kirigami.Icon {
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: Qt.resolvedUrl("../../icons/prayer-" + root.prayerId + ".svg")
        isMask: true
        color: root.iconColor
    }
}
