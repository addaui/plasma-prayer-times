import QtQuick
import QtQuick.Layouts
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

    readonly property bool known: element && Registry.has(element.type)
    readonly property bool hiddenByFit: element && element.fit === "hideTight" && tight
    readonly property bool wantsFill: fillWidth || (element && Registry.has(element.type) && element.type === "divider")

    visible: known && !hiddenByFit
    implicitWidth: visible && loader.item ? loader.item.implicitWidth : 0
    implicitHeight: visible && loader.item ? loader.item.implicitHeight : 0
    Layout.fillWidth: wantsFill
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
        anchors.fill: parent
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
        property: "surface"
        value: host.surface
        when: loader.item !== null && host.element && host.element.type === "prayer.list"
    }
    Binding {
        target: loader.item
        property: "availableWidth"
        value: host.availableWidth
        when: loader.item !== null && host.element && host.element.type === "prayer.list"
    }
}
