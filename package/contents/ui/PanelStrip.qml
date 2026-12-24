import QtQuick
import org.kde.kirigami as Kirigami
import "code/PanelLook.js" as PanelLook

// What the panel shows: the layout alone on the panel's own background, or on a
// card in the theme's colors. Also used by the settings previews. Its height
// (or width, in a side panel) is the panel's thickness.
Item {
    id: strip
    property var layout: ({ "sections": [] })
    property string surface: "panelHorizontal"
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property QtObject editor: null
    property bool card: false
    property bool art: true
    // Free space inside the card: at its two ends, and along its long edges.
    property int padding: 14
    property int paddingEdge: 2

    readonly property bool vertical: surface === "panelVertical"
    readonly property int lines: layout && layout.sections ? layout.sections.length : 0
    readonly property bool isRtl: l10n ? l10n.isRtl : false
    readonly property bool themed: tokens ? tokens.custom : false
    readonly property double minute: prayerState && prayerState.now ? Math.floor(prayerState.now / 60000) * 60000 : 0
    function hex(color) {
        return "#" + Qt.rgba(color.r, color.g, color.b, 1).toString().slice(-6);
    }
    // As text, so that a tick that changes nothing repaints nothing.
    readonly property string lookKey: card && tokens ? JSON.stringify(PanelLook.make(themed ? tokens.preset.id : "", prayerState, minute, {
        background: hex(Kirigami.Theme.backgroundColor), text: hex(Kirigami.Theme.textColor), accent: hex(Kirigami.Theme.highlightColor)
    })) : ""
    readonly property var look: lookKey.length > 0 ? JSON.parse(lookKey) : null
    readonly property string shownArt: card && art && look ? look.art : ""
    readonly property bool tile: shownArt.length > 0 && shownArt !== "line"

    // The shadow lives inside the panel, which cuts off anything beyond it.
    readonly property int inset: card ? 3 : 0
    readonly property int pad: !card ? 0 : vertical ? paddingEdge + 3 : padding
    readonly property int ends: !card ? 0 : padding
    readonly property int tileEnd: Math.round(ends * 0.6) // the picture carries its own air
    readonly property int lineSpace: shownArt === "line" && !vertical ? 4 : 0
    readonly property real tileSize: !tile ? 0 : vertical ? Math.max(0, Math.min(44, width - (inset + pad) * 2)) : Math.max(0, height - (inset + paddingEdge + 2) * 2)
    readonly property real tileSpace: tile ? tileSize + 7 : 0

    implicitWidth: Math.ceil(view.implicitWidth * (vertical ? 1 : view.scale) + inset * 2 + (vertical ? pad * 2 : (tile ? tileEnd + tileSpace : pad + lineSpace) + pad))
    implicitHeight: Math.ceil(view.implicitHeight * (vertical ? view.scale : 1) + inset * 2 + (vertical ? (tile ? tileEnd + tileSpace : ends) + ends : 0))

    ThemeTokens {
        id: cardTokens
        appearance: strip.tokens ? strip.tokens.appearance : ({})
        bundledFamily: strip.tokens ? strip.tokens.bundledFamily : ""
        bundledArabicFamily: strip.tokens ? strip.tokens.bundledArabicFamily : ""
        bundledDisplayFamily: strip.tokens ? strip.tokens.bundledDisplayFamily : ""
        language: strip.tokens ? strip.tokens.language : ""
        ink: strip.look
    }

    Loader {
        anchors.fill: parent
        anchors.margins: strip.inset
        active: strip.look !== null
        sourceComponent: Kirigami.ShadowedRectangle {
            id: ground
            radius: Math.min(12, height * 0.32, width * 0.32)
            color: strip.look.grounds[0]
            shadow.size: 5
            shadow.yOffset: 1
            shadow.color: Qt.rgba(0, 0, 0, 0.42)

            Rectangle {
                anchors.fill: parent
                radius: ground.radius
                visible: strip.look.grounds.length === 2
                gradient: Gradient {
                    orientation: strip.vertical ? Gradient.Vertical : Gradient.Horizontal
                    GradientStop { position: strip.isRtl && !strip.vertical ? 1 : 0; color: strip.look.grounds[0] }
                    GradientStop { position: strip.isRtl && !strip.vertical ? 0 : 1; color: strip.look.grounds[1] }
                }
            }
            Loader {
                anchors.fill: parent
                active: strip.look.grounds.length === 4
                sourceComponent: DawnCanvas {
                    radius: ground.radius
                    tints: strip.look.grounds
                    fade: Kirigami.Units.longDuration * 3
                }
            }
            Rectangle { // a light edge, like the popup's card
                anchors.fill: parent
                radius: ground.radius
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.16)
            }
            PanelArt {
                x: strip.vertical ? (parent.width - width) / 2 : strip.isRtl ? parent.width - width - strip.tileEnd : strip.tileEnd
                y: strip.vertical ? strip.tileEnd : (parent.height - height) / 2
                width: strip.tileSize
                height: strip.tileSize
                visible: strip.tile
                art: strip.shownArt
                prayerState: strip.prayerState
                ms: strip.minute
                isRtl: strip.isRtl
                ink: strip.look.text
            }
            Rectangle { // Khatt: a line beside the text that fills as the wait passes
                visible: strip.lineSpace > 0
                width: 3
                height: parent.height - 14
                x: strip.isRtl ? parent.width - width - strip.pad / 2 : strip.pad / 2
                y: 7
                radius: 1.5
                color: strip.look.track
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height * (strip.prayerState && strip.prayerState.progress ? strip.prayerState.progress : 0)
                    radius: 1.5
                    color: strip.look.accent
                }
            }
        }
    }

    SurfaceView {
        id: view
        readonly property real slack: width * (1 - scale) / 2 // it shrinks around its middle
        x: !strip.vertical && strip.card
            ? (strip.isRtl ? strip.inset + strip.pad - slack : strip.width - width - strip.inset - strip.pad + slack)
            : (strip.width - width) / 2
        y: strip.vertical && strip.card ? strip.inset + (strip.tile ? strip.tileEnd + strip.tileSpace : strip.ends) : (strip.height - height * (strip.vertical ? scale : 1)) / 2
        width: implicitWidth
        constraintWidth: strip.vertical ? strip.width - (strip.inset + strip.pad) * 2 : strip.width
        fitHeight: strip.vertical ? 0 : strip.height - strip.inset * 2 - (strip.card ? strip.paddingEdge * 2 : 0)
        // Two naskh line boxes are about 40% taller than their letters, which must stay on the card.
        scale: strip.vertical ? Math.max(0.4, Math.min(1, strip.width > 0 && implicitWidth > 0 ? (strip.width - (strip.inset + strip.pad) * 2) / implicitWidth : 1))
            : strip.card && implicitHeight > 0 ? Math.max(0.3, Math.min(1, (strip.height - (strip.inset + strip.paddingEdge) * 2) / (implicitHeight * (strip.lines > 1 ? (view.marked ? 0.8 : 0.74) : 0.85)))) : 1
        transformOrigin: strip.vertical ? Item.Top : Item.Center
        surface: strip.surface
        layout: strip.layout
        prayerState: strip.prayerState
        tokens: strip.card ? cardTokens : strip.tokens
        l10n: strip.l10n
        compact: true
        editor: strip.editor
    }
}
