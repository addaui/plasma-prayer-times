import QtQuick
import org.kde.kirigami as Kirigami

// One of the separate cards an editing page is made of.
Item {
    id: root
    property color color: Kirigami.Theme.backgroundColor
    readonly property int radius: 10
    default property alias content: inside.data
    Kirigami.Theme.colorSet: Kirigami.Theme.View
    Kirigami.Theme.inherit: false

    Kirigami.ShadowedRectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.color
        shadow.size: 10
        shadow.yOffset: 2
        shadow.color: Qt.rgba(0, 0, 0, 0.18)
        border.width: 1
        border.color: Qt.alpha(Kirigami.Theme.textColor, 0.1)
    }
    Item {
        id: inside
        anchors.fill: parent
    }
}
