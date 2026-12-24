import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// The layout as rows of blocks. A block can be dropped next to another one, or
// between two rows to start a new row. The delegates are counted, not bound to
// the data objects, so an edit never rebuilds what the pointer is holding.
QQC2.ScrollView {
    id: root
    property Item page
    property QtObject language
    readonly property var rows: page ? page.currentSections : []
    readonly property bool isRtl: language ? language.isRtl : false

    // The drag in progress: { type } from the Add tab, or { type, row, index }.
    property var drag: null
    property var target: null
    property point pointer: Qt.point(0, 0)
    readonly property real gapHeight: 9

    contentWidth: availableWidth
    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

    function begin(what) {
        drag = what;
        target = null;
    }
    function dragTo(item, x, y) {
        if (!drag) {
            return;
        }
        var local = item.mapToItem(root, x, y);
        pointer = Qt.point(local.x, local.y);
        var inside = local.x >= 0 && local.y >= 0 && local.x <= width && local.y <= height;
        var at = item.mapToItem(column, x, y);
        target = inside ? targetAt(at.x, at.y) : null;
    }
    function end() {
        var what = drag;
        var where = target;
        drag = null;
        target = null;
        if (what && where) {
            // Later, because the drop may remove the block that holds the pointer.
            Qt.callLater(function () { root.page.drop(what, where); });
        }
    }
    function cancel() {
        drag = null;
        target = null;
    }

    function targetAt(x, y) {
        for (var r = 0; r < rowRepeater.count; r++) {
            var row = rowRepeater.itemAt(r);
            var top = row.y + row.box.y;
            if (y < top + 5) {
                return { row: r, newRow: true };
            }
            if (y <= top + row.box.height - 5) {
                return { row: r, index: row.indexAt(x, y) };
            }
        }
        return { row: rowRepeater.count, newRow: true };
    }

    Column {
        id: column
        width: root.availableWidth

        Repeater {
            id: rowRepeater
            model: root.rows.length
            delegate: Item {
                id: row
                required property int index
                readonly property var section: root.rows[index] || ({ items: [] })
                readonly property alias box: box
                readonly property bool selected: root.page.selectedSection === index && root.page.selectedIndex < 0
                readonly property bool stacked: section.direction === "column" || (section.direction === "auto" && root.page.currentSurface === "panelVertical")
                width: column.width
                height: box.height + root.gapHeight

                // The place among this row's blocks for a point in the column.
                function indexAt(x, y) {
                    for (var i = 0; i < blocks.count; i++) {
                        var block = blocks.itemAt(i);
                        var p = block.mapToItem(column, 0, 0);
                        if (row.stacked) {
                            if (y < p.y + block.height / 2) {
                                return i;
                            }
                            continue;
                        }
                        var beforeMiddle = root.isRtl ? x > p.x + block.width / 2 : x < p.x + block.width / 2;
                        if (y < p.y - 2 || (y <= p.y + block.height + 2 && beforeMiddle)) {
                            return i;
                        }
                    }
                    return blocks.count;
                }

                Rectangle { // drop between rows
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: root.gapHeight / 2 - 2
                    height: 4
                    radius: 2
                    color: Kirigami.Theme.highlightColor
                    visible: !!root.target && root.target.newRow === true && root.target.row === row.index
                }

                Rectangle {
                    id: box
                    y: root.gapHeight
                    width: parent.width
                    height: Math.max(flow.implicitHeight, handle.height) + 8
                    radius: Kirigami.Units.cornerRadius
                    color: Kirigami.Theme.alternateBackgroundColor
                    border.width: row.selected ? 2 : 1
                    border.color: row.selected || (!!root.target && !root.target.newRow && root.target.row === row.index)
                        ? Kirigami.Theme.highlightColor
                        : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.page.selectRow(row.index)
                    }
                    Flow {
                        id: flow
                        anchors.left: parent.left
                        anchors.right: handle.left
                        anchors.leftMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        flow: row.stacked ? Flow.TopToBottom : Flow.LeftToRight

                        Repeater {
                            id: blocks
                            model: row.section.items.length
                            delegate: Rectangle {
                                id: block
                                required property int index
                                readonly property var element: row.section.items[index] || ({ type: "" })
                                readonly property bool selected: root.page.selectedSection === row.index && root.page.selectedIndex === index
                                readonly property bool held: !!root.drag && root.drag.row === row.index && root.drag.index === index
                                readonly property bool dropHere: !!root.target && !root.target.newRow && root.target.row === row.index
                                width: Math.min(flow.width, content.implicitWidth + 20)
                                height: Math.round(Kirigami.Units.gridUnit * 1.6)
                                radius: Kirigami.Units.cornerRadius
                                opacity: held ? 0.35 : 1
                                color: selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor
                                border.width: activeFocus ? 2 : 1
                                border.color: selected || activeFocus || mouse.containsMouse ? Kirigami.Theme.highlightColor
                                    : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.25)

                                activeFocusOnTab: true
                                Accessible.role: Accessible.Button
                                Accessible.name: content.text
                                Keys.onReturnPressed: root.page.selectItem(row.index, index)
                                Keys.onSpacePressed: root.page.selectItem(row.index, index)
                                Keys.onDeletePressed: root.page.removeItem(row.index, index)

                                QQC2.Label {
                                    id: content
                                    anchors.centerIn: parent
                                    width: Math.min(implicitWidth, parent.width - 12)
                                    text: root.page.elementLabel(block.element.type)
                                    color: block.selected ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                                    elide: Text.ElideRight
                                }
                                component Mark: Rectangle {
                                    color: Kirigami.Theme.highlightColor
                                    radius: 2
                                    width: row.stacked ? parent.width : 4
                                    height: row.stacked ? 4 : parent.height
                                }
                                Mark {
                                    visible: block.dropHere && root.target.index === block.index
                                    x: row.stacked ? 0 : root.isRtl ? parent.width + 1 : -5
                                    y: row.stacked ? -5 : 0
                                }
                                Mark {
                                    visible: block.dropHere && block.index === blocks.count - 1 && root.target.index === blocks.count
                                    x: row.stacked ? 0 : root.isRtl ? -5 : parent.width + 1
                                    y: row.stacked ? parent.height + 1 : 0
                                }
                                MouseArea {
                                    id: mouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    preventStealing: true
                                    cursorShape: root.drag ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                    property point from
                                    onPressed: function (event) { from = Qt.point(event.x, event.y); }
                                    onPositionChanged: function (event) {
                                        if (pressed && !root.drag && Math.abs(event.x - from.x) + Math.abs(event.y - from.y) > 8) {
                                            root.begin({ type: block.element.type, row: row.index, index: block.index });
                                        }
                                        root.dragTo(mouse, event.x, event.y);
                                    }
                                    onReleased: {
                                        if (root.drag) {
                                            root.end();
                                        } else {
                                            root.page.selectItem(row.index, block.index);
                                        }
                                    }
                                    onCanceled: root.cancel()
                                }
                            }
                        }
                    }
                    QQC2.ToolButton {
                        id: handle
                        anchors.right: parent.right
                        anchors.rightMargin: 3
                        anchors.verticalCenter: parent.verticalCenter
                        icon.name: "configure-symbolic"
                        implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.6)
                        implicitWidth: implicitHeight
                        text: root.language.tr("Row settings")
                        display: QQC2.AbstractButton.IconOnly
                        checked: row.selected
                        onClicked: root.page.selectRow(row.index)
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.text: text
                    }
                }
            }
        }
        Item { // the end of the layout is always a place to drop
            width: column.width
            height: Math.max(Kirigami.Units.gridUnit * 3.2, endHint.implicitHeight + 24)
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: root.gapHeight
                radius: Kirigami.Units.cornerRadius
                readonly property bool here: !!root.target && root.target.newRow === true && root.target.row === root.rows.length
                color: here ? Qt.alpha(Kirigami.Theme.highlightColor, 0.2) : "transparent"
                border.width: 1
                border.color: here ? Kirigami.Theme.highlightColor
                    : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)
                QQC2.Label {
                    id: endHint
                    anchors.centerIn: parent
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    text: root.language.tr("Drag a block here, or choose one from Add")
                    opacity: 0.7
                }
            }
        }
    }

    // Scroll while a block is held near an edge.
    Timer {
        interval: 16
        repeat: true
        running: !!root.drag && root.contentItem.contentHeight > root.height
        onTriggered: {
            var flick = root.contentItem;
            var step = root.pointer.y < 24 ? -6 : root.pointer.y > root.height - 24 ? 6 : 0;
            flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, flick.contentY + step));
        }
    }
}
