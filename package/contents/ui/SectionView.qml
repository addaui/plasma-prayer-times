import QtQuick
import QtQuick.Layouts
import "code/ElementRegistry.js" as Registry

// One section = a row or column of elements, aligned inside the surface width.
Item {
    id: root

    property var section: ({ "direction": "row", "align": "center", "gap": "s", "items": [] })
    property string surface: "full"
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property bool compact: false
    property real availableWidth: 0
    property bool tightOverride: false
    property int sectionIndex: 0
    property QtObject editor: null

    readonly property var itemsList: section && section.items ? section.items : []
    readonly property string align: section && section.align ? section.align : "center"
    readonly property string direction: resolveDirection()
    readonly property bool isRow: direction === "row"
    readonly property bool stretch: align === "stretch"
    readonly property bool spreads: stretch || itemsList.some(Registry.spreads)
    readonly property bool isEmpty: itemsList.length === 0
    readonly property bool tight: {
        if (tightOverride) {
            return true;
        }
        if (compact && surface === "panelVertical") {
            return availableWidth > 0 && availableWidth < Math.round(68 * tokens.scale);
        }
        if (!compact) {
            return availableWidth > 0 && availableWidth < Math.round(280 * tokens.scale);
        }
        return false;
    }

    visible: !isEmpty
    implicitWidth: loader.item ? loader.item.implicitWidth : 0
    implicitHeight: loader.item ? Math.ceil(loader.item.implicitHeight * shrink) : 0
    // In a popup too narrow for its words, the row gets smaller as a whole.
    readonly property real shrink: {
        if (compact || width <= 1 || !loader.item) {
            return 1;
        }
        var least = 0, count = 0, hosts = loader.item.children;
        for (var i = 0; i < hosts.length; i++) {
            if (hosts[i].leastWidth === undefined || !hosts[i].visible) {
                continue;
            }
            var room = hosts[i].leastWidth + hosts[i].Layout.leftMargin + hosts[i].Layout.rightMargin;
            least = isRow ? least + room : Math.max(least, room);
            count++;
        }
        least += isRow ? Math.max(0, count - 1) * loader.item.spacing : 0;
        return least > width ? Math.max(0.5, width / least) : 1;
    }
    Layout.fillWidth: true
    Layout.preferredHeight: implicitHeight

    function resolveDirection() {
        var dir = section && section.direction ? section.direction : "row";
        if (dir === "row" || dir === "column") {
            return dir;
        }
        if (surface === "panelHorizontal") {
            return "row";
        }
        if (surface === "panelVertical") {
            return "column";
        }
        return availableWidth >= Math.round(320 * tokens.scale) ? "row" : "column";
    }

    // Rows made only of text share a baseline; rows with icons center on them.
    readonly property bool textOnly: {
        for (var i = 0; i < itemsList.length; i++) {
            if (!Registry.isText(itemsList[i].type)) {
                return false;
            }
        }
        return itemsList.length > 1;
    }

    function placementFor(index) {
        var item = itemsList[index];
        if ((item && item.style && item.style.align) || !stretch || !isRow || itemsList.length < 2 || !item || !Registry.isText(item.type)) {
            return "fill";
        }
        return index === 0 ? "start" : index === itemsList.length - 1 ? "end" : "center";
    }

    function childAlignment(directionName) {
        if (directionName === "row") {
            return textOnly ? Qt.AlignBaseline : Qt.AlignVCenter;
        }
        if (align === "end") {
            return Qt.AlignRight;
        }
        if (align === "center") {
            return Qt.AlignHCenter;
        }
        return Qt.AlignLeft;
    }

    Loader {
        id: loader
        sourceComponent: root.isRow ? rowComponent : columnComponent
        anchors.verticalCenter: root.isRow ? parent.verticalCenter : undefined
        anchors.top: root.isRow ? undefined : parent.top
        anchors.left: (root.align === "start" || root.spreads) ? parent.left : undefined
        anchors.right: root.align === "end" || root.spreads && root.shrink === 1 ? parent.right : undefined
        anchors.horizontalCenter: root.align === "center" && !root.spreads ? parent.horizontalCenter : undefined
        Binding on width {
            when: !root.compact && (!root.spreads || root.shrink < 1) && root.width > 1 && loader.item !== null
            value: !loader.item ? 0 : root.spreads ? root.width / root.shrink : Math.min(loader.item.implicitWidth, root.width / root.shrink)
        }
        scale: root.shrink
        readonly property bool fromLeft: (root.align === "end" && !root.spreads) === (root.l10n ? root.l10n.isRtl : false)
        transformOrigin: root.align === "center" && !root.spreads ? (root.isRow ? Item.Center : Item.Top)
            : root.isRow ? (fromLeft ? Item.Left : Item.Right) : fromLeft ? Item.TopLeft : Item.TopRight
    }

    Component {
        id: rowComponent
        RowLayout {
            spacing: root.tokens.gap(root.section.gap)
            Repeater {
                model: root.itemsList
                ElementHost {
                    required property var modelData
                    required property int index
                    placement: root.placementFor(index)
                    element: modelData
                    prayerState: root.prayerState
                    tokens: root.tokens
                    l10n: root.l10n
                    tight: root.tight
                    fillWidth: root.stretch
                    direction: "row"
                    align: root.align
                    surface: root.surface
                    availableWidth: root.availableWidth
                    editor: root.editor
                    sectionIndex: root.sectionIndex
                    itemIndex: index
                    Layout.alignment: root.childAlignment("row") | hugSide
                }
            }
        }
    }

    Component {
        id: columnComponent
        ColumnLayout {
            spacing: root.tokens.gap(root.section.gap)
            Repeater {
                model: root.itemsList
                ElementHost {
                    required property var modelData
                    required property int index
                    element: modelData
                    prayerState: root.prayerState
                    tokens: root.tokens
                    l10n: root.l10n
                    tight: root.tight
                    fillWidth: root.stretch
                    direction: "column"
                    align: root.align
                    surface: root.surface
                    availableWidth: root.availableWidth
                    editor: root.editor
                    sectionIndex: root.sectionIndex
                    itemIndex: index
                    Layout.alignment: root.childAlignment("column")
                }
            }
        }
    }
}
