import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: fullRoot

    property var layout: ({ "sections": [] })
    property var prayerState: ({})
    property QtObject tokens
    property var l10n
    property bool preview: false
    property bool appletMode: false

    signal configureRequested()

    readonly property bool invalid: !prayerState || prayerState.isValid === false
    readonly property int itemCount: {
        var count = 0;
        var sections = layout && layout.sections ? layout.sections : [];
        for (var i = 0; i < sections.length; i++) {
            var items = sections[i] && sections[i].items ? sections[i].items : [];
            count += items.length;
        }
        return count;
    }
    readonly property bool empty: !invalid && itemCount === 0
    readonly property bool statusMode: invalid || empty
    readonly property string errorKey: {
        var code = invalid && prayerState ? prayerState.error : "";
        if (code === "invalid_times" || code === "invalid_location" || code === "invalid_date") {
            return code;
        }
        return "generic";
    }
    readonly property string statusTitle: invalid
        ? (l10n ? l10n.t("status.errorTitle") : "Couldn't calculate prayer times")
        : (l10n ? l10n.t("status.emptyTitle") : "Nothing to show yet")
    readonly property string statusDetail: invalid
        ? (l10n ? l10n.t("status." + errorKey) : "")
        : (l10n ? l10n.t("status.emptyBody") : "")

    readonly property bool drawBackground: preview || (tokens && tokens.custom)
    readonly property bool useImageBackground: drawBackground && tokens && tokens.custom
        && tokens.backgroundMode === "image" && tokens.backgroundImage.length > 0
    readonly property string resolvedBackgroundImage: {
        var path = tokens ? tokens.backgroundImage : "";
        if (!path) {
            return "";
        }
        if (path.indexOf("://") >= 0 || path.indexOf("file:") === 0 || path.indexOf("qrc:") === 0) {
            return path;
        }
        return path.charAt(0) === "/" ? "file://" + path : path;
    }
    readonly property bool useThemeGradient: drawBackground && tokens && tokens.custom && tokens.backgroundMode === "theme"
    // Set by the sun path element so a drawn backdrop knows where the light is.
    property Item sunArc: null
    function registerSunArc(arc) {
        sunArc = arc;
    }
    function unregisterSunArc(arc) {
        if (sunArc === arc) {
            sunArc = null;
        }
    }
    onNaturalHeightChanged: rawshan.refresh()
    readonly property bool isRtl: l10n ? l10n.isRtl : false
    readonly property real pad: tokens ? tokens.cardPadding : 18
    readonly property real uiScale: tokens ? tokens.scale : 1
    readonly property real statusWidth: Math.max(minWidth, Math.round(330 * uiScale))
    readonly property real naturalWidth: statusMode ? statusWidth : Math.ceil(surfaceView.implicitWidth + pad * 2)
    readonly property real naturalHeight: statusMode ? Math.ceil(Math.max(minHeight, statusColumn.implicitHeight + pad * 2)) : Math.ceil(surfaceView.implicitHeight + pad * 2)
    readonly property real minWidth: Math.round(280 * uiScale)
    readonly property real minHeight: Math.round(140 * uiScale)

    Layout.minimumWidth: minWidth
    Layout.preferredWidth: Math.max(minWidth, naturalWidth)
    // Never let a saved popup size cut off the last rows.
    Layout.minimumHeight: Math.max(minHeight, naturalHeight)
    Layout.preferredHeight: Math.max(minHeight, naturalHeight)
    implicitWidth: Layout.preferredWidth
    implicitHeight: Layout.preferredHeight
    clip: true

    LayoutMirroring.enabled: isRtl
    LayoutMirroring.childrenInherit: true

    Rectangle {
        id: background
        anchors.fill: parent
        visible: fullRoot.drawBackground
        radius: fullRoot.tokens ? fullRoot.tokens.cardRadius : 14
        color: fullRoot.tokens ? fullRoot.tokens.cardColor : "transparent"
        border.width: fullRoot.tokens && (fullRoot.preview || fullRoot.tokens.custom) ? 1 : 0
        border.color: fullRoot.tokens ? fullRoot.tokens.borderColor : "transparent"

        Rectangle {
            anchors.fill: parent
            anchors.margins: parent.border.width
            radius: Math.max(0, parent.radius - parent.border.width)
            visible: fullRoot.useThemeGradient
            gradient: Gradient {
                GradientStop { position: 0.0; color: fullRoot.tokens ? fullRoot.tokens.gradientTopColor : "white" }
                GradientStop { position: 1.0; color: fullRoot.tokens ? fullRoot.tokens.gradientBottomColor : "white" }
            }
        }

        RawshanBackdrop {
            id: rawshan
            anchors.fill: parent
            anchors.margins: parent.border.width
            visible: fullRoot.useThemeGradient && fullRoot.tokens.scene === "rawshan"
            prayerState: fullRoot.prayerState
            sunArc: fullRoot.sunArc
            isRtl: fullRoot.isRtl
            tile: Math.round(34 * fullRoot.uiScale)
            radius: parent.radius - parent.border.width
        }

        // ShadowedImage because clip does not follow rounded corners.
        Kirigami.ShadowedImage {
            anchors.fill: parent
            visible: fullRoot.useImageBackground
            radius: parent.radius
            color: "transparent"
            source: fullRoot.useImageBackground ? fullRoot.resolvedBackgroundImage : ""
            fillMode: Image.PreserveAspectCrop
        }

        Rectangle {
            anchors.fill: parent
            visible: fullRoot.useImageBackground
            radius: parent.radius
            color: fullRoot.tokens ? fullRoot.tokens.scrimColor : "black"
            opacity: fullRoot.tokens ? fullRoot.tokens.backgroundDim : 0.45
        }
    }

    SurfaceView {
        id: surfaceView
        visible: !fullRoot.statusMode
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: fullRoot.pad
        anchors.leftMargin: fullRoot.pad
        anchors.rightMargin: fullRoot.pad
        surface: "full"
        layout: fullRoot.layout
        prayerState: fullRoot.prayerState
        tokens: fullRoot.tokens
        l10n: fullRoot.l10n
        compact: false
    }

    // Shown instead of the layout when calculation failed or the layout is empty.
    ColumnLayout {
        id: statusColumn
        visible: fullRoot.statusMode
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: fullRoot.pad
        anchors.leftMargin: fullRoot.pad
        anchors.rightMargin: fullRoot.pad
        spacing: fullRoot.tokens ? fullRoot.tokens.gap("m") : 8

        readonly property real gapM: fullRoot.tokens ? fullRoot.tokens.gap("m") : 8

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.round(40 * fullRoot.uiScale)
            Layout.preferredHeight: Layout.preferredWidth
            source: Qt.resolvedUrl("../icons/" + "ornament-arch.svg")
            isMask: true
            color: fullRoot.invalid
                ? (fullRoot.tokens ? fullRoot.tokens.mutedColor : "#666666")
                : (fullRoot.tokens ? fullRoot.tokens.ornamentColor : "#0F6B4F")
        }

        Text {
            Layout.fillWidth: true
            text: fullRoot.statusTitle
            font.family: fullRoot.tokens ? fullRoot.tokens.fontFamily : ""
            font.pixelSize: fullRoot.tokens ? fullRoot.tokens.pxL : 22
            font.weight: Font.Medium
            color: fullRoot.tokens ? fullRoot.tokens.textColor : "black"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
        }

        Text {
            Layout.fillWidth: true
            text: fullRoot.statusDetail
            font.family: fullRoot.tokens ? fullRoot.tokens.fontFamily : ""
            font.pixelSize: fullRoot.tokens ? fullRoot.tokens.pxS + 1 : 14
            color: fullRoot.tokens ? fullRoot.tokens.mutedColor : "gray"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            lineHeight: 1.25
            lineHeightMode: Text.ProportionalHeight
            textFormat: Text.PlainText
        }

        QQC2.Button {
            visible: fullRoot.appletMode
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: Math.round((fullRoot.tokens ? fullRoot.tokens.gap("m") : 8) * 0.5)
            text: fullRoot.l10n ? fullRoot.l10n.t("status.openSettings") : "Open settings"
            onClicked: fullRoot.configureRequested()
        }
    }
}
