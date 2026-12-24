import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import ".." as Ui
import "../code/L10n.js" as L10n
import "../code/LayoutModel.js" as LayoutModel
import "../code/PreviewState.js" as PreviewState
import "../code/ThemePresets.js" as ThemePresets

// Theme, background and text. The preview is pinned beside the choices and
// shows the user's own popup layout.
KCM.AbstractKCM {
    id: page

    property string cfg_fontFamily: ""
    property real cfg_fontScale: 1.0
    property string cfg_colorSource: "system"
    property string cfg_customTheme: "sahar"
    property bool cfg_themeLayout: true
    property string cfg_backgroundMode: "theme"
    property string cfg_backgroundImage: ""
    property real cfg_backgroundDim: 0.45
    property string cfg_panelStyle: "system"
    property bool cfg_panelArt: true
    property int cfg_panelPadding: 14
    property int cfg_panelPaddingEdge: 2

    // Read-only context for the preview, supplied by the settings window.
    property string cfg_languageMode: "system"
    property string cfg_settingsLanguage: "widget"
    property bool cfg_use24Hour: false
    property string cfg_digitStyle: "auto"
    property string cfg_layoutJson: ""

    framedView: false

    readonly property var appearance: ({
        fontFamily: cfg_fontFamily,
        fontScale: cfg_fontScale,
        colorSource: cfg_colorSource,
        customTheme: cfg_customTheme,
        themeLayout: cfg_themeLayout,
        backgroundMode: cfg_backgroundMode,
        backgroundImage: cfg_backgroundImage,
        backgroundDim: cfg_backgroundDim,
        panelStyle: cfg_panelStyle,
        panelArt: cfg_panelArt,
        panelPadding: cfg_panelPadding,
        panelPaddingEdge: cfg_panelPaddingEdge
    })
    property var saved: ({})
    readonly property bool changed: JSON.stringify(saved) !== JSON.stringify(appearance)
    Component.onCompleted: saved = appearance
    function saveConfig() { // called by the settings window on Apply
        saved = appearance;
    }
    function backToSaved() {
        var old = saved;
        for (var key in old) {
            page["cfg_" + key] = old[key];
        }
    }

    readonly property bool custom: cfg_colorSource === "custom"
    readonly property var theme: ThemePresets.get(cfg_customTheme)
    readonly property var fontModel: [{ value: "", text: tr("Built-in: Reem Kufi and naskh") }].concat(
        Qt.fontFamilies().slice().sort(function (a, b) { return a.localeCompare(b); }).map(function (f) { return { value: f, text: f }; }))
    readonly property bool chosenFontMissing: cfg_fontFamily.length > 0 && Qt.fontFamilies().indexOf(cfg_fontFamily) < 0
    readonly property string previewLanguage: L10n.resolveLanguage(cfg_languageMode, texts.uiLanguages)
    readonly property var previewState: PreviewState.make()
    readonly property var backgroundModel: [
        { value: "theme", text: tr("Theme background") },
        { value: "plain", text: tr("Solid color") },
        { value: "image", text: tr("Image") }
    ]

    function tr(text, values) {
        return texts.tr(text, values);
    }
    function indexForValue(model, value) {
        for (var i = 0; i < model.length; i++) {
            if (model[i].value === value) {
                return i;
            }
        }
        return 0;
    }
    function pick(id) {
        cfg_colorSource = id === "system" ? "system" : "custom";
        if (id !== "system") {
            cfg_customTheme = id;
        }
    }

    SettingsLanguage {
        id: texts
        settingsMode: page.cfg_settingsLanguage
        widgetMode: page.cfg_languageMode
    }
    Ui.FontBundle { id: bundledFonts }
    Ui.ThemeTokens {
        id: previewTokens
        appearance: page.appearance
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: page.previewLanguage
    }
    FileDialog {
        id: imageDialog
        title: page.tr("Choose background image")
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.svg)"]
        onAccepted: page.cfg_backgroundImage = selectedFile.toString()
    }

    Desk {
        id: body
        anchors.fill: parent
        LayoutMirroring.enabled: texts.isRtl
        LayoutMirroring.childrenInherit: true

        readonly property real gap: Kirigami.Units.largeSpacing
        Pane {
            id: previewPane
            anchors.left: parent.left
            anchors.leftMargin: body.gap
            y: body.gap
            width: Math.min(Math.round(parent.width * 0.48), 420)
            height: parent.height - body.gap * 2
            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                anchors.bottomMargin: statusBar.height + Kirigami.Units.largeSpacing * 2
                radius: previewPane.radius - 4
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.tint(Kirigami.Theme.backgroundColor, Qt.alpha(Kirigami.Theme.highlightColor, 0.45)) }
                    GradientStop { position: 1; color: Qt.tint(Kirigami.Theme.backgroundColor, Qt.alpha(Kirigami.Theme.highlightColor, 0.18)) }
                }
            }

            RowLayout {
                id: statusBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Kirigami.Units.largeSpacing
                SaveStatus {
                    language: texts
                    changed: page.changed
                }
                Item { Layout.fillWidth: true }
                QQC2.ToolButton {
                    icon.name: "document-revert-symbolic"
                    text: page.tr("Go back to saved")
                    display: QQC2.AbstractButton.IconOnly
                    enabled: page.changed
                    onClicked: page.backToSaved()
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: text
                }
            }
            Rectangle { // a piece of the panel
                id: panelBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: statusBar.top
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                radius: previewPane.radius - 4
                anchors.bottomMargin: Kirigami.Units.largeSpacing
                height: 44
                clip: true
                Kirigami.Theme.colorSet: Kirigami.Theme.Window
                Kirigami.Theme.inherit: false
                color: Kirigami.Theme.backgroundColor
                Ui.PanelStrip {
                    anchors.centerIn: parent
                    width: implicitWidth
                    height: parent.height
                    scale: Math.min(1, (parent.width - 8) / Math.max(1, width))
                    layout: LayoutModel.load(page.cfg_layoutJson).surfaces.panelHorizontal
                    prayerState: page.previewState
                    tokens: previewTokens
                    l10n: L10n.make(page.previewLanguage, page.cfg_digitStyle, page.cfg_use24Hour)
                    card: page.cfg_panelStyle === "card"
                    art: page.cfg_panelArt
                    padding: page.cfg_panelPadding
                    paddingEdge: page.cfg_panelPaddingEdge
                }
            }
            Item {
                id: stage
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: panelBar.top
                anchors.margins: Kirigami.Units.largeSpacing
                Ui.FullRepresentation {
                    anchors.centerIn: parent
                    width: Math.max(minWidth, Math.min(360, naturalWidth))
                    height: naturalHeight
                    scale: Math.min(1, stage.width / width, stage.height / height)
                    preview: true
                    layout: LayoutModel.load(page.cfg_layoutJson).surfaces.full
                    prayerState: page.previewState
                    tokens: previewTokens
                    l10n: L10n.make(page.previewLanguage, page.cfg_digitStyle, page.cfg_use24Hour)
                }
            }
        }

        Pane {
            anchors.left: previewPane.right
            anchors.leftMargin: body.gap
            anchors.right: parent.right
            anchors.rightMargin: body.gap
            y: body.gap
            height: parent.height - body.gap * 2
        QQC2.ScrollView {
            id: scroll
            anchors.fill: parent
            anchors.margins: 2
            contentWidth: availableWidth
            QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

            Item {
                width: scroll.availableWidth
                implicitHeight: form.implicitHeight + Kirigami.Units.largeSpacing * 2

                component Note: QQC2.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.75
                    font: Kirigami.Theme.smallFont
                }
                ColumnLayout {
                    id: form
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Kirigami.Units.largeSpacing
                    anchors.rightMargin: Kirigami.Units.largeSpacing * 2 // room for the scroll bar
                    spacing: Kirigami.Units.largeSpacing

                    Kirigami.Heading { level: 3; text: page.tr("Colors") }
                    ThemeCard { themeId: "system"; title: page.tr("Same as the system") }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: Kirigami.Units.largeSpacing
                        columnSpacing: Kirigami.Units.largeSpacing
                        Repeater {
                            model: ThemePresets.list()
                            ThemeCard {
                                required property var modelData
                                themeId: modelData.id
                                theme: modelData
                                title: texts.isRtl ? modelData.nameAr : modelData.name
                            }
                        }
                    }
                    QQC2.CheckBox {
                        id: ownDesign
                        Layout.fillWidth: true
                        visible: page.custom && !!page.theme.scene
                        enabled: page.cfg_backgroundMode === "theme"
                        text: page.tr("Use this theme's own popup design")
                        checked: page.cfg_themeLayout
                        onToggled: page.cfg_themeLayout = checked
                    }
                    Note {
                        visible: ownDesign.visible
                        text: page.tr("Turn this off to keep the theme's colors with the popup you made on the Layout page. The theme's own design needs the theme background.")
                    }

                    Kirigami.Heading { level: 3; text: page.tr("Text") }
                    QQC2.Label { text: page.tr("Font") }
                    QQC2.ComboBox {
                        Layout.fillWidth: true
                        model: page.fontModel
                        textRole: "text"
                        valueRole: "value"
                        currentIndex: page.indexForValue(page.fontModel, page.cfg_fontFamily)
                        onActivated: page.cfg_fontFamily = currentValue
                        Accessible.name: page.tr("Font")
                    }
                    QQC2.Label {
                        visible: page.chosenFontMissing
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Kirigami.Theme.negativeTextColor
                        text: page.tr("This font is not installed, so the built-in fonts are used.")
                    }
                    NumberField {
                        language: texts
                        label: page.tr("Text size")
                        suffix: "%"
                        from: 80
                        to: 135
                        value: Math.round(page.cfg_fontScale * 100)
                        automatic: Math.abs(page.cfg_fontScale - 1) < 0.001
                        onEdited: function (v) { page.cfg_fontScale = v / 100; }
                        onCleared: page.cfg_fontScale = 1
                    }

                    Kirigami.Heading { level: 3; visible: page.custom; text: page.tr("Popup background") }
                    QQC2.ComboBox {
                        visible: page.custom
                        Layout.fillWidth: true
                        model: page.backgroundModel
                        textRole: "text"
                        valueRole: "value"
                        currentIndex: page.indexForValue(page.backgroundModel, page.cfg_backgroundMode)
                        onActivated: page.cfg_backgroundMode = currentValue
                        Accessible.name: page.tr("Popup background")
                    }
                    RowLayout {
                        visible: page.custom && page.cfg_backgroundMode === "image"
                        QQC2.TextField {
                            Layout.fillWidth: true
                            text: page.cfg_backgroundImage
                            placeholderText: page.tr("Path or URL to an image")
                            onEditingFinished: page.cfg_backgroundImage = text
                        }
                        QQC2.Button { text: page.tr("Browse…"); onClicked: imageDialog.open() }
                    }
                    NumberField {
                        visible: page.custom && page.cfg_backgroundMode === "image"
                        language: texts
                        label: page.tr("Dim the image")
                        suffix: "%"
                        to: 85
                        value: Math.round(page.cfg_backgroundDim * 100)
                        automatic: Math.abs(page.cfg_backgroundDim - 0.45) < 0.001
                        onEdited: function (v) { page.cfg_backgroundDim = v / 100; }
                        onCleared: page.cfg_backgroundDim = 0.45
                    }

                    Kirigami.Heading { level: 3; text: page.tr("Taskbar") }
                    Segments {
                        model: [{ value: "system", text: page.tr("Like the panel") }, { value: "card", text: page.tr("Card") }]
                        value: page.cfg_panelStyle
                        onPicked: function (v) { page.cfg_panelStyle = v; }
                    }
                    Note {
                        text: page.cfg_panelStyle === "card" ? page.tr("A rounded card in the colors of the theme above. Its colors follow the time of day.")
                            : page.tr("The text stands directly on the panel.")
                    }
                    NumberField {
                        visible: page.cfg_panelStyle === "card"
                        language: texts
                        label: page.tr("Padding at both ends")
                        from: 4
                        to: 40
                        value: page.cfg_panelPadding
                        automatic: page.cfg_panelPadding === 14
                        onEdited: function (v) { page.cfg_panelPadding = v; }
                        onCleared: page.cfg_panelPadding = 14
                    }
                    NumberField {
                        visible: page.cfg_panelStyle === "card"
                        language: texts
                        label: page.tr("Padding along the long edges")
                        to: 10
                        value: page.cfg_panelPaddingEdge
                        automatic: page.cfg_panelPaddingEdge === 2
                        onEdited: function (v) { page.cfg_panelPaddingEdge = v; }
                        onCleared: page.cfg_panelPaddingEdge = 2
                    }
                    QQC2.CheckBox {
                        Layout.fillWidth: true
                        visible: page.cfg_panelStyle === "card" && page.custom && page.theme.scene !== "fajr"
                        text: page.tr("Show the theme's small picture")
                        checked: page.cfg_panelArt
                        onToggled: page.cfg_panelArt = checked
                    }
                }
            }
        }
        }
    }

    component ThemeCard: QQC2.AbstractButton {
        id: card
        property string themeId
        property var theme: null // null = the system's colors
        property string title
        readonly property bool current: page.custom ? page.theme.id === themeId : themeId === "system"
        readonly property bool inUse: page.saved.colorSource === "custom"
            ? ThemePresets.get(page.saved.customTheme).id === themeId : themeId === "system"
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: cardColumn.implicitHeight + 12
        onClicked: page.pick(themeId)
        Accessible.name: title
        background: Rectangle {
            radius: Kirigami.Units.cornerRadius + 2
            color: Kirigami.Theme.alternateBackgroundColor
            border.width: card.current ? 2 : 1
            border.color: card.current || card.hovered || card.activeFocus ? Kirigami.Theme.highlightColor
                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
        }
        contentItem: Item {
            ColumnLayout {
                id: cardColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: card.theme ? 4 : 6
                spacing: 4
                Loader {
                    active: card.theme !== null
                    visible: active
                    Layout.fillWidth: true
                    Layout.preferredHeight: Kirigami.Units.gridUnit * 3.4
                    sourceComponent: Ui.ThemeSwatch {
                        theme: card.theme
                        prayerState: page.previewState
                        displayFamily: bundledFonts.displayFamily
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 4
                    Layout.rightMargin: 4
                    QQC2.Label { Layout.fillWidth: true; text: card.title; elide: Text.ElideRight }
                    QQC2.Label {
                        visible: card.inUse || card.current
                        text: card.inUse ? page.tr("In use") : page.tr("Selected")
                        color: card.inUse ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.highlightColor
                        font: Kirigami.Theme.smallFont
                    }
                }
            }
        }
    }
}
