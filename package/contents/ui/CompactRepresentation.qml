import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore

Item {
    id: compactRoot

    property var layoutDoc: ({ "surfaces": {} })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n

    signal toggleRequested()

    readonly property string surface: plasmoid.formFactor === PlasmaCore.Types.Vertical ? "panelVertical" : "panelHorizontal"
    readonly property var layout: layoutDoc && layoutDoc.surfaces ? layoutDoc.surfaces[surface] : ({ "sections": [] })
    property bool card: false
    property bool art: true
    property int padding: 14
    property int paddingEdge: 2
    // The card brings its own edges.
    readonly property real padH: card ? 0 : surface === "panelVertical"
        ? (tokens ? Math.max(1, Math.round(tokens.gap("s") * 0.5)) : 2)
        : (tokens ? Math.max(4, Math.round(tokens.gap("m") * 0.9)) : 6)
    readonly property real padV: card ? 0 : tokens ? Math.max(2, Math.round(tokens.gap("s") * 0.8)) : 4
    readonly property bool invalid: !prayerState || prayerState.isValid === false
    readonly property bool hasContent: {
        var sections = layout && layout.sections ? layout.sections : [];
        for (var i = 0; i < sections.length; i++) {
            if (sections[i] && sections[i].items && sections[i].items.length > 0) {
                return true;
            }
        }
        return false;
    }

    Layout.preferredWidth: Math.ceil((hasContent ? strip.implicitWidth : fallbackText.implicitWidth) + padH * 2)
    Layout.minimumWidth: Layout.preferredWidth
    Layout.preferredHeight: Math.ceil((hasContent ? strip.implicitHeight : fallbackText.implicitHeight) + padV * 2)
    Layout.minimumHeight: Layout.preferredHeight
    implicitWidth: Layout.preferredWidth
    implicitHeight: Layout.preferredHeight

    Text {
        id: fallbackText
        visible: !compactRoot.hasContent
        anchors.centerIn: parent
        text: compactRoot.invalid ? "—" : (compactRoot.l10n ? compactRoot.l10n.t("title") : "")
        font.family: compactRoot.tokens ? compactRoot.tokens.fontFamily : ""
        font.pixelSize: compactRoot.tokens ? compactRoot.tokens.pxS : 13
        color: compactRoot.tokens ? (compactRoot.invalid ? compactRoot.tokens.mutedColor : compactRoot.tokens.textColor) : "black"
        textFormat: Text.PlainText
    }

    PanelStrip {
        id: strip
        visible: compactRoot.hasContent
        anchors.fill: parent
        surface: compactRoot.surface
        layout: compactRoot.layout
        prayerState: compactRoot.prayerState
        tokens: compactRoot.tokens
        l10n: compactRoot.l10n
        card: compactRoot.card
        art: compactRoot.art
        padding: compactRoot.padding
        paddingEdge: compactRoot.paddingEdge
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor
        onClicked: compactRoot.toggleRequested()
    }

    Accessible.role: Accessible.Button
    Accessible.name: {
        if (!compactRoot.l10n) {
            return "";
        }
        if (compactRoot.invalid) {
            return compactRoot.l10n.t("status.errorTitle");
        }
        if (!compactRoot.hasContent) {
            return compactRoot.l10n.t("status.emptyTitle");
        }
        return compactRoot.l10n.t("nextPrayer") + ": " + compactRoot.l10n.prayer(compactRoot.prayerState.next.id, {
            isJumuah: compactRoot.prayerState.isFriday && compactRoot.prayerState.next.id === "dhuhr",
            tomorrow: compactRoot.prayerState.next.isTomorrow,
            withTomorrowHint: true
        }) + " · " + compactRoot.l10n.time(compactRoot.prayerState.next.time) + " · " + compactRoot.l10n.countdown(compactRoot.prayerState, "short", true);
    }
}
