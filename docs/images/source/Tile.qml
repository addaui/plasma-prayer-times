import QtQuick
import QtQuick.Effects

// A rounded tile that clips what is on it.
Item {
    id: tile
    default property alias content: inner.data
    property color from: "white"
    property color to: from
    property real radius: 34
    Item {
        id: inner
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: tile.from }
                GradientStop { position: 1; color: tile.to }
            }
        }
    }
    Rectangle { id: mask; anchors.fill: parent; radius: tile.radius; visible: false; layer.enabled: true }
}
