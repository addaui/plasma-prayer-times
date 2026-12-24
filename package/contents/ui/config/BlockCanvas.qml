import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../code/Bands.js" as Bands

// The layout as rows of blocks, some of them in columns beside each other. A
// block can be dropped next to another one, between two rows for a new row, or
// at the side of a row for a new column. The delegates are counted, not bound
// to the data objects, so an edit never rebuilds what the pointer is holding.
QQC2.ScrollView {
    id: root
    property Item page
    property QtObject language
    readonly property var rows: page ? page.currentSections : []
    readonly property var bands: Bands.group(rows)
    readonly property bool isRtl: language ? language.isRtl : false
    readonly property real sideSlot: 16 // room at the sides, where a drop makes a column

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

    function sameSpot(a, b) {
        return !!a && !!b && a.row === b.row && a.band === b.band && a.col === b.col && a.beside === b.beside;
    }
    function targetAt(x, y) {
        if (isRtl) {
            x = column.width - x; // measured from where a line starts
        }
        for (var b = 0; b < bandRepeater.count; b++) {
            var band = bandRepeater.itemAt(b);
            var info = bands[b];
            if (!band || !info) {
                continue;
            }
            var top = band.y + gapHeight;
            if (y < top + 4) {
                return { row: info.first, newRow: true };
            }
            // Just below columns still belongs to them: a row at a column's end.
            if (y > band.y + band.height + (info.columns.length > 1 ? 4 : 0)) {
                continue;
            }
            if (x < sideSlot + 6) {
                return { beside: info.first, col: 0 };
            }
            if (x > column.width - sideSlot - 6) {
                return { beside: info.first, col: info.columns.length };
            }
            for (var c = 0; c < info.columns.length; c++) {
                var col = band.columnAt(c);
                if (c > 0 && x < col.start + 7) {
                    return { beside: info.first, col: c };
                }
                if (c < info.columns.length - 1 && x > col.start + col.width) {
                    continue;
                }
                return col.targetAt(y - top);
            }
        }
        return { row: rows.length, newRow: true };
    }

    component DropLine: Rectangle {
        height: 4
        radius: 2
        color: Kirigami.Theme.highlightColor
    }

    Column {
        id: column
        width: root.availableWidth

        Repeater {
            id: bandRepeater
            model: root.bands.length
            delegate: Item {
                id: band
                required property int index
                readonly property var info: root.bands[index] || ({ first: 0, last: 0, columns: [] })
                readonly property real inner: column.width - root.sideSlot * 2
                // Columns with more blocks get more room.
                readonly property var weights: info.columns.map(function (rows) {
                    var most = Math.max.apply(null, rows.map(function (r) { return root.rows[r] ? root.rows[r].items.length : 1; }));
                    return 1 + Math.min(2, Math.max(0, most - 1)) * 0.4;
                })
                readonly property real total: weights.reduce(function (sum, w) { return sum + w; }, 0) || 1
                readonly property real tallest: {
                    var most = 0;
                    for (var i = 0; i < columns.count; i++) {
                        var col = columns.itemAt(i);
                        most = col ? Math.max(most, col.natural) : most;
                    }
                    return most;
                }
                width: column.width
                height: tallest + root.gapHeight

                function columnAt(c) {
                    return columns.itemAt(c);
                }

                DropLine { // a row between bands
                    x: root.sideSlot
                    width: band.inner
                    y: root.gapHeight / 2 - 2
                    visible: root.sameSpot(root.target, { row: band.info.first })
                }
                Repeater { // new columns: at the sides and between
                    model: band.info.columns.length + 1
                    delegate: Rectangle {
                        id: slot
                        required property int index
                        readonly property bool here: root.sameSpot(root.target, { beside: band.info.first, col: index })
                        readonly property bool side: index === 0 || index === band.info.columns.length
                        readonly property real at: index === 0 ? root.sideSlot / 2
                            : index === band.info.columns.length ? column.width - root.sideSlot / 2
                            : (columns.count > index && columns.itemAt(index) ? columns.itemAt(index).start - root.gapHeight / 2 : 0)
                        visible: !!root.drag && (side || here)
                        width: here ? 6 : 4
                        x: (root.isRtl ? column.width - at : at) - width / 2
                        y: root.gapHeight
                        height: band.tallest
                        radius: width / 2
                        color: here ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.16)
                    }
                }

                Repeater {
                    id: columns
                    model: band.info.columns.length
                    delegate: Item {
                        id: col
                        required property int index
                        readonly property var places: band.info.columns[index] || []
                        readonly property real share: (band.inner - root.gapHeight * (band.info.columns.length - 1)) / band.total
                        // Distance from where a line starts, in either direction.
                        readonly property real start: {
                            var sum = root.sideSlot;
                            for (var i = 0; i < index; i++) {
                                sum += band.weights[i] * share + root.gapHeight;
                            }
                            return sum;
                        }
                        readonly property real natural: {
                            var sum = 0;
                            for (var i = 0; i < rowRepeater.count; i++) {
                                var row = rowRepeater.itemAt(i);
                                sum += row ? row.natural + (i > 0 ? root.gapHeight : 0) : 0;
                            }
                            return sum;
                        }
                        readonly property real extra: Math.max(0, band.tallest - natural) / Math.max(1, rowRepeater.count)
                        width: (band.weights[index] || 1) * share
                        height: band.tallest
                        x: root.isRtl ? column.width - start - width : start
                        y: root.gapHeight

                        function targetAt(y) {
                            var own = root.rows[places[0]] || {};
                            for (var i = 0; i < rowRepeater.count; i++) {
                                var row = rowRepeater.itemAt(i);
                                if (band.info.columns.length > 1 && y < row.y + 9) {
                                    return { row: places[i], newRow: true, band: own.band, col: own.col };
                                }
                                if (y <= row.y + row.height - (band.info.columns.length > 1 ? 9 : 0)) {
                                    return { row: places[i], index: row.indexAt() };
                                }
                            }
                            return { row: places[places.length - 1] + 1, newRow: true, band: own.band, col: own.col };
                        }
                        // A row above each one in this column, and one after the last.
                        Repeater {
                            model: band.info.columns.length > 1 ? rowRepeater.count + 1 : 0
                            delegate: DropLine {
                                required property int index
                                readonly property var own: root.rows[col.places[0]] || ({})
                                width: col.width
                                y: (index === 0 ? 0 : index === rowRepeater.count ? col.height
                                    : rowRepeater.itemAt(index) ? rowRepeater.itemAt(index).y - root.gapHeight / 2 : 0) - 2
                                z: 1
                                visible: root.sameSpot(root.target, { row: col.places[0] + index, band: own.band, col: own.col })
                                    && root.target.newRow === true
                            }
                        }

                        Repeater {
                            id: rowRepeater
                            model: col.places.length
                            delegate: Item {
                                id: row
                                required property int index
                                readonly property int place: col.places[index] !== undefined ? col.places[index] : -1
                                readonly property var section: root.rows[place] || ({ items: [] })
                                readonly property bool selected: root.page.selectedSection === place && root.page.selectedIndex < 0
                                readonly property bool stacked: section.direction === "column" || (section.direction === "auto" && root.page.currentSurface === "panelVertical")
                                readonly property real natural: Math.max(flow.implicitHeight, handle.height) + 10
                                width: col.width
                                height: natural + col.extra
                                y: {
                                    var sum = 0;
                                    for (var i = 0; i < index; i++) {
                                        var above = rowRepeater.itemAt(i);
                                        sum += above ? above.height + root.gapHeight : 0;
                                    }
                                    return sum;
                                }

                                // The place among this row's blocks under the pointer.
                                function indexAt() {
                                    var p0 = root.mapToItem(row, root.pointer.x, root.pointer.y);
                                    for (var i = 0; i < blocks.count; i++) {
                                        var block = blocks.itemAt(i);
                                        var p = block.mapToItem(row, 0, 0);
                                        if (row.stacked) {
                                            if (p0.y < p.y + block.height / 2) {
                                                return i;
                                            }
                                            continue;
                                        }
                                        var beforeMiddle = root.isRtl ? p0.x > p.x + block.width / 2 : p0.x < p.x + block.width / 2;
                                        if (p0.y < p.y - 8 || (p0.y <= p.y + block.height + 2 && beforeMiddle)) {
                                            return i;
                                        }
                                    }
                                    return blocks.count;
                                }

                        Rectangle {
                            id: box
                            y: 0
                            width: parent.width
                            height: row.height
                            radius: 8
                            color: Qt.tint(Kirigami.Theme.backgroundColor, Qt.alpha(row.selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor, row.selected ? 0.12 : 0.05))
                            border.width: row.selected ? 2 : 1
                            border.color: row.selected || (!!root.target && !root.target.newRow && root.target.beside === undefined && root.target.row === row.place)
                                ? Kirigami.Theme.highlightColor
                                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.page.selectRow(row.place)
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
                                        readonly property bool selected: root.page.selectedSection === row.place && root.page.selectedIndex === index
                                        readonly property bool held: !!root.drag && root.drag.row === row.place && root.drag.index === index
                                        readonly property bool dropHere: !!root.target && !root.target.newRow && root.target.beside === undefined && root.target.row === row.place
                                        width: Math.min(flow.width, content.implicitWidth + 20)
                                        height: Math.round(Kirigami.Units.gridUnit * 1.6)
                                        radius: 6
                                        opacity: held ? 0.35 : 1
                                        color: selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor
                                        border.width: activeFocus ? 2 : 1
                                        border.color: selected || activeFocus || mouse.containsMouse ? Kirigami.Theme.highlightColor
                                            : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.25)

                                        activeFocusOnTab: true
                                        Accessible.role: Accessible.Button
                                        Accessible.name: content.text
                                        Keys.onReturnPressed: root.page.selectItem(row.place, index)
                                        Keys.onSpacePressed: root.page.selectItem(row.place, index)
                                        Keys.onDeletePressed: root.page.removeItem(row.place, index)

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
                                                    root.begin({ type: block.element.type, row: row.place, index: block.index });
                                                }
                                                root.dragTo(mouse, event.x, event.y);
                                            }
                                            onReleased: {
                                                if (root.drag) {
                                                    root.end();
                                                } else {
                                                    root.page.selectItem(row.place, block.index);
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
                                onClicked: root.page.selectRow(row.place)
                                QQC2.ToolTip.visible: hovered
                                QQC2.ToolTip.text: text
                            }
                        }
                            }
                        }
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
                anchors.leftMargin: root.sideSlot
                anchors.rightMargin: root.sideSlot
                radius: 8
                readonly property bool here: !!root.target && root.target.newRow === true && root.target.row === root.rows.length
                color: here ? Qt.alpha(Kirigami.Theme.highlightColor, 0.2) : "transparent"
                border.width: 1
                border.color: here ? Kirigami.Theme.highlightColor
                    : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)
                QQC2.Label {
                    id: endHint
                    anchors.centerIn: parent
                    width: parent.width - 24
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
