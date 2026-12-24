import QtQuick

// Hijri and Gregorian dates at the two edges, shrunk together when tight.
Item {
    id: root
    property Item scene
    property color color
    readonly property real natural: hijri.implicitWidth + gregorian.implicitWidth + 14
    readonly property real fit: Math.min(1, width / Math.max(1, natural))
    implicitHeight: hijri.implicitHeight

    SceneText {
        id: hijri
        scene: root.scene
        size: 14.5
        anchors.left: parent.left
        text: root.scene.valid && root.scene.prayerState.hijri ? root.scene.l10n.hijri(root.scene.prayerState.hijri, "long") : ""
        color: root.color
        scale: root.fit
        transformOrigin: root.scene.isRtl ? Item.Right : Item.Left
    }
    SceneText {
        id: gregorian
        scene: root.scene
        size: 14.5
        anchors.right: parent.right
        text: root.scene.valid ? root.scene.l10n.gregorian(root.scene.prayerState.now, "date") : ""
        color: root.color
        scale: root.fit
        transformOrigin: root.scene.isRtl ? Item.Left : Item.Right
    }
}
