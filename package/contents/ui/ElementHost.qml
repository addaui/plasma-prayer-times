import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "code/ElementRegistry.js" as Registry

// Loads one element component from its manifest and injects shared context.
Item {
    id: host

    property var element: ({ "type": "", "props": {}, "fit": "keep" })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property bool tight: false
    property bool fillWidth: false
    property string direction: "row"
    property string align: "center"
    property string surface: "full"
    property real availableWidth: 0
    // Where a text-like element sits in the space a stretched row gives it:
    // "fill", or "start" / "center" / "end" when it shares the row.
    property string placement: "fill"

    property QtObject editor: null
    property int sectionIndex: 0
    property int itemIndex: 0
    readonly property bool selected: editor !== null && editor.selectedSection === sectionIndex && editor.selectedIndex === itemIndex

    // Exact adjustments from the editor.
    readonly property var style: element && element.style ? element.style : ({})
    opacity: style.opacity !== undefined ? style.opacity : 1
    Layout.leftMargin: style.before && direction === "row" ? tokens.gap(style.before) : 0
    Layout.rightMargin: style.after && direction === "row" ? tokens.gap(style.after) : 0
    Layout.topMargin: style.before && direction !== "row" ? tokens.gap(style.before) : 0
    Layout.bottomMargin: style.after && direction !== "row" ? tokens.gap(style.after) : 0
    transform: Translate { y: host.style.shift ? host.tokens.gap(host.style.shift) : 0 }

    readonly property bool known: element && Registry.has(element.type)
    readonly property bool hiddenByFit: element && element.fit === "hideTight" && tight
    readonly property bool wantsFill: !boxWidth && (yields || fillWidth || Registry.spreads(element)) || (element && Registry.has(element.type) && element.type === "divider")

    visible: known && !hiddenByFit
    readonly property bool hugging: Registry.hugs(element)
    // These have a way to use less room: a dua wraps, a name gets smaller.
    readonly property bool yields: hugging || surface === "full" && !!element && element.type === "next.name"
    // In a row that fills the width, a hugging box stands where its words would.
    readonly property int hugSide: !hugging || !fillWidth ? 0 : style.align === "center" ? Qt.AlignHCenter : style.align === "end" ? Qt.AlignRight : Qt.AlignLeft
    readonly property real boxWidth: style.width ? tokens.gap(style.width) : 0
    implicitWidth: !visible || !loader.item ? 0 : boxWidth > 0 ? boxWidth : narrow ? Math.min(loader.item.implicitWidth, availableWidth) : loader.item.implicitWidth
    // A side panel is narrow: "12:21 PM" and "10h 14m" take two lines there.
    // A single word cannot break, so it gets smaller by itself. Chinese breaks anywhere.
    readonly property bool narrow: surface === "panelVertical" && availableWidth > 0 && !!element && Registry.takesAlign(element.type) && element.type !== "dua"
    readonly property bool wraps: narrow && !!loader.item && (loader.item.text === undefined || /[\s\u3000-\u9fff]/.test(loader.item.text))
    implicitHeight: visible && loader.item ? loader.item.implicitHeight : 0
    // What it cannot do without: a dua wraps, a name gets smaller, a drawing adapts.
    readonly property real leastWidth: !visible ? 0 : boxWidth > 0 ? boxWidth : !element ? 0
        : element.type === "dua" ? Math.min(implicitWidth, tokens.gap(110)) : element.type === "next.name" ? implicitWidth * 0.8
        : element.type === "prayer.list" || Registry.isText(element.type) ? implicitWidth : 0
    baselineOffset: loader.item ? loader.item.baselineOffset : 0
    // The trailing element keeps its size; the leading one shrinks first.
    Layout.minimumWidth: placement === "end" ? implicitWidth : 0
    Layout.fillWidth: wantsFill
    // It may give way to its neighbours, but never grows past its words.
    Layout.maximumWidth: !boxWidth && (hugging || yields && !fillWidth && !Registry.spreads(element)) ? implicitWidth : Number.POSITIVE_INFINITY
    Layout.alignment: {
        if (direction === "row") {
            return Qt.AlignVCenter;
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
        readonly property bool fills: host.placement === "fill"
        width: fills || !item ? host.width : Math.min(item.implicitWidth, host.width)
        height: host.height
        anchors.left: fills || host.placement === "start" ? parent.left : undefined
        anchors.right: host.placement === "end" ? parent.right : undefined
        anchors.horizontalCenter: host.placement === "center" ? parent.horizontalCenter : undefined
        source: host.known ? Registry.componentFor(host.element.type) : ""
    }

    Binding {
        target: loader.item
        property: "element"
        value: host.element
        when: loader.item !== null
    }
    Binding {
        target: loader.item
        property: "prayerState"
        value: host.prayerState
        when: loader.item !== null
    }
    Binding {
        target: loader.item
        property: "tokens"
        value: host.tokens
        when: loader.item !== null
    }
    Binding {
        target: loader.item
        property: "l10n"
        value: host.l10n
        when: loader.item !== null
    }
    Binding {
        target: loader.item
        property: "wrapMode"
        value: Text.WordWrap
        when: loader.item !== null && host.wraps
    }
    Binding {
        target: loader.item
        property: "horizontalAlignment"
        value: Text.AlignHCenter
        when: loader.item !== null && host.narrow && !host.style.align
    }
    Binding {
        target: loader.item
        property: "fontSizeMode"
        value: host.wraps ? Text.FixedSize : Text.HorizontalFit
        when: loader.item !== null && host.narrow
    }
    Binding {
        target: loader.item
        property: "minimumPixelSize"
        value: 6
        when: loader.item !== null && host.narrow && !host.wraps
    }
    Binding {
        target: loader.item
        property: "surface"
        value: host.surface
        when: loader.item !== null && host.element && (host.element.type === "prayer.list" || host.element.type === "dua")
    }
    Binding {
        target: loader.item
        property: "room"
        value: host.boxWidth
        when: loader.item !== null && host.element && host.element.type === "dua"
    }
    Binding {
        target: loader.item
        property: "availableWidth"
        value: host.availableWidth
        when: loader.item !== null && host.element && host.element.type === "prayer.list"
    }

    Loader {
        anchors.fill: parent
        anchors.margins: -3
        z: 1
        active: host.editor !== null
        sourceComponent: MouseArea {
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: host.editor.pick(host.sectionIndex, host.itemIndex)
            Rectangle {
                anchors.fill: parent
                radius: 4
                color: "transparent"
                border.width: host.selected ? 2 : 1
                border.color: Kirigami.Theme.highlightColor
                visible: host.selected || parent.containsMouse
                opacity: host.selected ? 1 : 0.6
            }
        }
    }
}
