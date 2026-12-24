import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// An exact number: drag the slider, type it, or step it.
ColumnLayout {
    id: root
    property QtObject language
    property string label
    property string suffix: "px"
    property int value: 0
    property int from: 0
    property int to: 100
    property bool automatic: true // no own value set
    signal edited(int value)
    signal cleared()
    spacing: 0
    Layout.fillWidth: true

    QQC2.Label {
        Layout.fillWidth: true
        text: root.label
        elide: Text.ElideRight
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: slider
            Layout.fillWidth: true
            Layout.minimumWidth: Kirigami.Units.gridUnit * 3
            from: root.from
            to: root.to
            // No stepSize: styles draw a tick for every step. The box beside it is exact.
            onMoved: root.edited(Math.round(value))
            Accessible.name: root.label
            Binding on value { value: root.value; when: !slider.pressed }
        }
        QQC2.SpinBox {
            id: box
            from: root.from
            to: root.to
            editable: true
            onValueModified: root.edited(value)
            textFromValue: function (v) { return v + (root.suffix === "%" ? "%" : ""); }
            valueFromText: function (t) { return parseInt(t, 10) || 0; }
            Accessible.name: root.label
            Binding on value { value: root.value }
        }
        QQC2.ToolButton {
            icon.name: "edit-reset-symbolic"
            enabled: !root.automatic
            opacity: enabled ? 1 : 0.25
            onClicked: root.cleared()
            text: root.language.tr("Back to automatic")
            display: QQC2.AbstractButton.IconOnly
            QQC2.ToolTip.visible: hovered
            QQC2.ToolTip.text: text
        }
    }
}
