import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root
    property var element: ({ "props": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    readonly property var props: element && element.props ? element.props : ({})
    readonly property string variant: props.variant || "badge"
    readonly property bool isBadge: variant === "badge"
    readonly property real iconSize: tokens ? tokens.iconPx(props.size || "l") : 32

    implicitWidth: iconSize
    implicitHeight: iconSize
    opacity: 0.92

    Kirigami.Icon {
        visible: !root.isBadge
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: Qt.resolvedUrl("../../icons/ornament-" + root.variant + ".svg")
        isMask: true
        color: root.element && root.element.style && root.element.style.color ? root.element.style.color : root.tokens ? root.tokens.ornamentColor : "#0F6B4F"
    }

    Image {
        visible: root.isBadge
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: Qt.resolvedUrl("../../icons/app.svg")
        fillMode: Image.PreserveAspectFit
        smooth: true
        sourceSize.width: root.iconSize * 2
        sourceSize.height: root.iconSize * 2
    }
}
