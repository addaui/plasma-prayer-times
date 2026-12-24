import QtQuick

// The wait for the shown prayer: the long wording where there is room for it,
// else the short one, made smaller when even that is too wide.
SceneText {
    id: root
    property real room: 0
    readonly property real base: scene ? scene.px(size) : size
    text: longWait.advanceWidth <= room ? scene.shownWait : scene.waitText("short")
    font.pixelSize: Math.max(9, Math.floor(base * Math.min(1, room / Math.max(1, longWait.advanceWidth <= room ? 1 : shortWait.advanceWidth))))

    TextMetrics {
        id: longWait
        font.family: root.font.family
        font.weight: root.font.weight
        font.pixelSize: root.base
        text: root.scene.shownWait
    }
    TextMetrics {
        id: shortWait
        font: longWait.font
        text: root.scene.waitText("short") + " "
    }
}
