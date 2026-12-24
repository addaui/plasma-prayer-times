import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// A few choices as joined buttons. `model`: [{ value, text, icon? }].
ColumnLayout {
    id: root
    property string label
    property var model: []
    property var value
    signal picked(var value)
    Layout.fillWidth: true
    spacing: 2

    QQC2.Label {
        Layout.fillWidth: true
        visible: text.length > 0
        text: root.label
        wrapMode: Text.WordWrap
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.9)
        radius: 7
        color: Qt.alpha(Kirigami.Theme.textColor, 0.07)
        Row {
            id: row
            anchors.fill: parent
            anchors.margins: 2
            Repeater {
                model: root.model
                delegate: QQC2.AbstractButton {
                    id: segment
                    required property var modelData
                    readonly property bool current: modelData.value === root.value
                    width: row.width / Math.max(1, root.model.length)
                    height: row.height
                    text: modelData.text
                    onClicked: root.picked(modelData.value)
                    Accessible.name: (root.label.length > 0 ? root.label + ": " : "") + text
                    Accessible.checked: current
                    QQC2.ToolTip.visible: hovered && (!!modelData.icon || label.truncated)
                    QQC2.ToolTip.text: text
                    background: Rectangle {
                        radius: 5
                        color: segment.current ? Kirigami.Theme.highlightColor
                            : Qt.alpha(Kirigami.Theme.textColor, segment.hovered ? 0.08 : 0)
                        border.width: segment.visualFocus ? 2 : 0
                        border.color: Kirigami.Theme.focusColor
                    }
                    contentItem: Item {
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: Kirigami.Units.iconSizes.small
                            height: width
                            visible: !!segment.modelData.icon
                            source: segment.modelData.icon || ""
                            isMask: true
                            color: segment.current ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        }
                        QQC2.Label {
                            id: label
                            anchors.fill: parent
                            anchors.margins: 2
                            visible: !segment.modelData.icon
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: segment.text
                            elide: Text.ElideRight
                            color: segment.current ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                        }
                    }
                }
            }
        }
    }
}
