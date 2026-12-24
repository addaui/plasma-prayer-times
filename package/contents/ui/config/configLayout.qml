import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls
import ".." as Ui
import "../code/LayoutModel.js" as LayoutModel
import "../code/LayoutEdit.js" as LayoutEdit
import "../code/Bands.js" as Bands
import "../code/ElementRegistry.js" as Registry
import "../code/Presets.js" as Presets
import "../code/L10n.js" as L10n
import "../code/PreviewState.js" as PreviewState
import "../code/ThemePresets.js" as ThemePresets

// The layout editor. The preview never scrolls; blocks are arranged next to it,
// and the side panel holds what is selected, new blocks, and ready layouts.
KCM.AbstractKCM {
    id: page

    property string cfg_layoutJson: ""

    // Context for the preview, supplied by the settings window.
    property string cfg_languageMode: "system"
    property string cfg_settingsLanguage: "widget"
    property bool cfg_use24Hour: false
    property string cfg_digitStyle: "auto"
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

    framedView: false

    property var draftLayout: LayoutModel.defaults()
    property string savedJson: "" // what the widget uses, as stored
    property string currentSurface: "panelHorizontal"
    property int selectedSection: -1
    property int selectedIndex: -1 // -1 with a section means the row itself
    property bool internalChange: false
    property bool otherLanguage: false
    property bool fineTuning: false
    property var previewSizes: ({ panelHorizontal: 44, panelVertical: 84, full: 360 })
    readonly property real previewSize: previewSizes[currentSurface]
    readonly property var history: new LayoutEdit.History(80)
    property int historyRevision: 0
    readonly property bool canUndo: historyRevision >= 0 && history.past.length > 0
    readonly property bool canRedo: historyRevision >= 0 && history.future.length > 0

    readonly property string savedNormal: LayoutModel.serialize(LayoutModel.load(savedJson))
    readonly property bool changed: LayoutModel.serialize(draftLayout) !== savedNormal || cfg_themeLayout !== savedThemeLayout
    property bool savedThemeLayout: true

    readonly property var sceneTheme: {
        var theme = ThemePresets.get(cfg_customTheme);
        return cfg_colorSource === "custom" && cfg_backgroundMode === "theme" && cfg_themeLayout && theme.scene ? theme : null;
    }
    readonly property var previewState: PreviewState.make()
    readonly property string widgetLanguage: L10n.resolveLanguage(cfg_languageMode, texts.uiLanguages)
    readonly property string previewLanguage: !otherLanguage ? widgetLanguage : L10n.isRtl(widgetLanguage) ? "en" : "ar"
    readonly property var l10n: L10n.make(previewLanguage, cfg_digitStyle, cfg_use24Hour)
    readonly property var names: L10n.make(texts.lang, "auto", false) // names of blocks and options

    readonly property var currentLayout: draftLayout.surfaces[currentSurface]
    readonly property var currentSections: currentLayout.sections
    readonly property var selectedRow: currentSections[selectedSection] || null
    readonly property var selectedElement: selectedRow && selectedRow.items[selectedIndex] ? selectedRow.items[selectedIndex] : null
    // Where the selected row stands: its band, column, and that column's first row.
    readonly property var selectedPlace: selectedRow ? Bands.find(currentSections, selectedSection) : null
    readonly property bool inColumns: !!selectedPlace && selectedPlace.band.columns.length > 1
    readonly property var selectedColumn: inColumns ? currentSections[selectedPlace.rows[0]] : null
    // Compared as text, so that changing a value does not rebuild the controls.
    readonly property string inspectorSignature: {
        if (!selectedElement) {
            return "[]";
        }
        var keys = [];
        Registry.propsFor(selectedElement.type).forEach(function (p) {
            var overruled = p.key === "emphasis" && page.styleValue("color", "") !== "";
            if (!overruled && Registry.propConditionMet(p.visibleWhen, page.selectedElement.props)) {
                keys.push(p.key);
            }
        });
        return JSON.stringify([selectedElement.type, keys]);
    }
    readonly property var inspectorProps: {
        var parsed = JSON.parse(inspectorSignature);
        return parsed.length === 0 ? [] : Registry.propsFor(parsed[0]).filter(function (p) { return parsed[1].indexOf(p.key) >= 0; });
    }
    readonly property string currentPresetName: LayoutModel.presetForSurface(draftLayout, currentSurface)
    readonly property string savedPresetName: LayoutModel.presetForSurface(LayoutModel.load(savedJson), currentSurface)

    readonly property var surfaces: [
        { id: "panelHorizontal", label: tr("Taskbar") },
        { id: "panelVertical", label: tr("Side panel") },
        { id: "full", label: tr("Popup") }
    ]
    readonly property var presetTexts: ({
        nextPrayer: [tr("Next prayer"), tr("Name, time, countdown and list")],
        minimal: [tr("Minimal"), tr("Only the essentials")],
        allPrayers: [tr("All prayers"), tr("The full timetable")],
        hero: [tr("Large name"), tr("The name leads, everything else is quiet")],
        sideBySide: [tr("Two columns"), tr("Two lines with a tall block beside them")]
    })
    // Start and end are the right and left side in Arabic.
    readonly property var alignModel: [
        { value: "start", text: tr("Start"), icon: texts.isRtl ? "format-justify-right-symbolic" : "format-justify-left-symbolic" },
        { value: "center", text: tr("Middle"), icon: "format-justify-center-symbolic" },
        { value: "end", text: tr("End"), icon: texts.isRtl ? "format-justify-left-symbolic" : "format-justify-right-symbolic" }
    ]
    readonly property var namedGaps: ({ xs: 2, s: 4, m: 8, l: 12 })

    function tr(text, values) {
        return texts.tr(text, values);
    }
    SettingsLanguage {
        id: texts
        settingsMode: page.cfg_settingsLanguage
        widgetMode: page.cfg_languageMode
    }
    Ui.FontBundle { id: bundledFonts }
    Ui.ThemeTokens {
        id: previewTokens
        appearance: ({
            fontFamily: page.cfg_fontFamily,
            fontScale: page.cfg_fontScale,
            colorSource: page.cfg_colorSource,
            customTheme: page.cfg_customTheme,
            themeLayout: false, // this page edits the layout, so always show it
            backgroundMode: page.cfg_backgroundMode,
            backgroundImage: page.cfg_backgroundImage,
            backgroundDim: page.cfg_backgroundDim
        })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: page.previewLanguage
    }
    // Lets the preview select what is clicked in it.
    QtObject {
        id: previewEditor
        readonly property int selectedSection: page.selectedSection
        readonly property int selectedIndex: page.selectedIndex
        function pick(row, index) {
            page.selectItem(row, index);
        }
    }

    Component.onCompleted: {
        savedJson = cfg_layoutJson;
        savedThemeLayout = cfg_themeLayout;
        loadDraft();
    }
    onCfg_layoutJsonChanged: {
        if (!internalChange) {
            loadDraft();
        }
    }
    // The settings window calls this when Apply or OK is pressed.
    function saveConfig() {
        savedJson = cfg_layoutJson;
        savedThemeLayout = cfg_themeLayout;
    }

    // ---- Editing ----

    function loadDraft() {
        draftLayout = LayoutModel.load(cfg_layoutJson);
        history.reset();
        historyRevision++;
        clearSelection();
    }
    function setDraft(json) {
        draftLayout = LayoutModel.load(json);
        internalChange = true;
        // Undoing everything restores the stored text, so Apply turns off again.
        cfg_layoutJson = json === savedNormal ? savedJson : json;
        internalChange = false;
        historyRevision++;
        if (!selectedRow || (selectedIndex >= 0 && !selectedElement)) {
            clearSelection();
        }
    }
    // `key` groups quick repeated changes of one control into one undo step.
    function edit(change, key) {
        var before = LayoutModel.serialize(draftLayout);
        var doc = JSON.parse(before);
        var place = change(doc.surfaces[currentSurface], doc);
        var after = LayoutModel.serialize(doc);
        if (after !== before) {
            history.record(before, key ? [currentSurface, selectedSection, selectedIndex, key].join("/") : "", Date.now());
            setDraft(after);
        }
        return place;
    }
    function undo() {
        var json = history.undo(LayoutModel.serialize(draftLayout));
        if (json !== null) {
            setDraft(json);
        }
    }
    function redo() {
        var json = history.redo(LayoutModel.serialize(draftLayout));
        if (json !== null) {
            setDraft(json);
        }
    }
    function backToSaved() {
        var before = LayoutModel.serialize(draftLayout);
        if (before !== savedNormal) {
            history.record(before, "", Date.now());
            clearSelection();
            setDraft(savedNormal);
        }
        cfg_themeLayout = savedThemeLayout;
    }

    function setSurface(id) {
        if (currentSurface !== id) {
            clearSelection();
            currentSurface = id;
        }
    }
    function clearSelection() {
        selectedSection = -1;
        selectedIndex = -1;
    }
    function selectItem(row, index) {
        selectedSection = row;
        selectedIndex = index;
        sideTabs.currentIndex = 0;
    }
    function selectRow(row) {
        selectItem(row, -1);
    }
    function selectPlace(place) {
        if (place) {
            selectItem(place.row, place.index);
        }
    }
    // A row of its own suits the block: lists, lines and duas use the full width.
    function newRowAlign(type) {
        var manifest = Registry.get(type);
        return manifest && manifest.fillWidth ? "stretch" : currentSurface === "full" ? "start" : "center";
    }
    // From the canvas: a block that moves ({row, index}) or a new one ({type}).
    function drop(what, target) {
        target.align = target.beside !== undefined && !Registry.isText(what.type) && newRowAlign(what.type) !== "stretch" ? "center" : newRowAlign(what.type);
        if (what.row === undefined) {
            addElement(what.type, target);
        } else {
            selectPlace(edit(function (s) { return LayoutEdit.move(s, what.row, what.index, target); }));
        }
    }
    function addElement(type, target) {
        var item = LayoutModel.makeItem(type);
        if (!item) {
            return;
        }
        // Panels are short, so a clicked block joins the last row there.
        var last = currentSections.length - 1;
        var where = target || (currentSurface === "full" || last < 0 ? { row: last + 1, newRow: true, align: newRowAlign(type) } : { row: last });
        selectPlace(edit(function (s) { return LayoutEdit.insert(s, item, where); }));
    }
    function removeItem(row, index) {
        edit(function (s) { LayoutEdit.remove(s, row, index); });
        clearSelection();
    }
    function duplicateItem(row, index) {
        selectPlace(edit(function (s) { return LayoutEdit.duplicate(s, row, index); }));
    }
    // One step through the reading order, crossing rows at their ends.
    function step(delta) {
        var row = selectedSection, index = selectedIndex;
        var inside = index + delta >= 0 && index + delta < selectedRow.items.length;
        var target = inside ? { row: row, index: delta > 0 ? index + 2 : index - 1 }
            : delta > 0 ? (currentSections[row + 1] ? { row: row + 1, index: 0 } : { row: row + 1, newRow: true })
            : (currentSections[row - 1] ? { row: row - 1 } : { row: 0, newRow: true });
        selectPlace(edit(function (s) { return LayoutEdit.move(s, row, index, target); }));
    }
    function setItemProp(key, value) {
        var r = selectedSection, i = selectedIndex;
        edit(function (s) { s.sections[r].items[i].props[key] = value; }, "prop." + key);
    }
    function setItemFit(value) {
        var r = selectedSection, i = selectedIndex;
        edit(function (s) { s.sections[r].items[i].fit = value; });
    }
    function setStyle(key, value) {
        var r = selectedSection, i = selectedIndex;
        edit(function (s) {
            var item = s.sections[r].items[i];
            item.style = item.style || {};
            if (value === undefined) {
                delete item.style[key];
            } else {
                item.style[key] = value;
            }
        }, "style." + key);
    }
    function clearStyle() {
        var r = selectedSection, i = selectedIndex;
        edit(function (s) { delete s.sections[r].items[i].style; });
    }
    function setRowProp(key, value) {
        var r = selectedSection;
        edit(function (s) {
            if (value === undefined) {
                delete s.sections[r][key];
            } else {
                s.sections[r][key] = value;
            }
        }, "row." + key);
    }
    function moveRow(delta) {
        var r = selectedSection;
        selectRow(edit(function (s) { return LayoutEdit.moveRow(s, r, delta); }));
    }
    function moveBeside() {
        var r = selectedSection;
        selectRow(edit(function (s) { return LayoutEdit.moveBeside(s, r); }));
    }
    function leaveColumns() {
        var r = selectedSection, after = selectedPlace.band.last + 1;
        selectRow(edit(function (s) { return LayoutEdit.moveRowTo(s, r, { row: after }); }));
    }
    function setColumnProp(key, value) {
        var r = selectedPlace.rows[0];
        edit(function (s) {
            if (value === undefined) {
                delete s.sections[r][key];
            } else {
                s.sections[r][key] = value;
            }
        }, "column." + key);
    }
    function deleteRow() {
        var r = selectedSection;
        edit(function (s) { s.sections.splice(r, 1); });
        clearSelection();
    }
    function setSurfaceProp(key, value) {
        edit(function (s) {
            if (value === undefined) {
                delete s[key];
            } else {
                s[key] = value;
            }
        }, "surface." + key);
    }
    function applyPreset(name) {
        clearSelection();
        edit(function (s, doc) { doc.surfaces[page.currentSurface] = Presets.get(name)[page.currentSurface]; });
    }

    // ---- Values shown in the controls ----

    function elementLabel(type) {
        var manifest = Registry.get(type);
        return manifest ? names.t(manifest.labelKey) : type;
    }
    function options(list) {
        return list.map(function (o) { return { value: o.value, text: page.names.t(o.labelKey) }; });
    }
    function indexOf(model, value) {
        for (var i = 0; i < model.length; i++) {
            if (model[i].value === value) {
                return i;
            }
        }
        return 0;
    }
    function gapPx(gap) {
        return typeof gap === "number" ? gap : namedGaps[gap] || 4;
    }
    // The size in px at 100% text size, whether stored as a name or a number.
    function sizePx(element, key, value) {
        if (typeof value === "number") {
            return Math.round(value);
        }
        if (key === "thickness") {
            return value === "s" ? 3 : value === "l" ? 7 : 5;
        }
        var icon = ["next.icon", "ornament", "progress"].indexOf(element.type) >= 0;
        var display = element.type === "next.name" && previewTokens.isDisplaySize(value);
        return Math.round((icon ? previewTokens.iconPx(value) : display ? previewTokens.displayPx(value) : previewTokens.fontPx(value)) / previewTokens.scale);
    }
    function styleValue(key, fallback) {
        var style = selectedElement ? selectedElement.style : null;
        return style && style[key] !== undefined ? style[key] : fallback;
    }

    header: ColumnLayout {
        LayoutMirroring.enabled: texts.isRtl
        LayoutMirroring.childrenInherit: true
        spacing: Kirigami.Units.smallSpacing

        Flow {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            Repeater {
                model: page.surfaces
                QQC2.Button {
                    required property var modelData
                    text: modelData.label
                    checkable: true
                    autoExclusive: true
                    checked: page.currentSurface === modelData.id
                    onClicked: page.setSurface(modelData.id)
                }
            }
            Item { width: Kirigami.Units.largeSpacing; height: 1 }
            component Tool: QQC2.ToolButton {
                display: QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: text
            }
            Tool {
                text: page.tr("Undo")
                icon.name: "edit-undo-symbolic"
                enabled: page.canUndo
                onClicked: page.undo()
            }
            Tool {
                text: page.tr("Redo")
                icon.name: "edit-redo-symbolic"
                enabled: page.canRedo
                onClicked: page.redo()
            }
            Tool {
                text: page.tr("Go back to saved")
                icon.name: "document-revert-symbolic"
                enabled: page.changed
                onClicked: page.backToSaved()
            }
            SaveStatus {
                height: undoHeight.height
                language: texts
                changed: page.changed
                Item { id: undoHeight; implicitHeight: Kirigami.Units.gridUnit * 1.8; visible: true }
            }
        }
        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: page.currentSurface === "full" && page.sceneTheme !== null
            text: page.sceneTheme ? page.tr("The {theme} theme draws its own popup, so this layout is not shown right now.",
                { theme: texts.isRtl ? page.sceneTheme.nameAr : page.sceneTheme.name }) : ""
            actions: Kirigami.Action {
                text: page.tr("Use my layout instead")
                onTriggered: page.cfg_themeLayout = false
            }
        }
    }

    Shortcut { sequences: [StandardKey.Undo]; onActivated: page.undo() }
    Shortcut { sequences: [StandardKey.Redo]; onActivated: page.redo() }

    Desk {
        id: body
        anchors.fill: parent
        LayoutMirroring.enabled: texts.isRtl
        LayoutMirroring.childrenInherit: true

        readonly property real gap: Kirigami.Units.largeSpacing
        readonly property real innerW: width - gap * 2
        readonly property real innerH: height - gap * 2
        readonly property bool strip: page.currentSurface === "panelHorizontal"
        readonly property bool narrowPreview: page.currentSurface === "panelVertical"
        readonly property bool threeColumns: !strip && (narrowPreview || width >= Kirigami.Units.gridUnit * 52)
        readonly property real previewW: strip ? innerW : narrowPreview ? Math.round(innerW * 0.24)
            : Math.min(page.previewSize + gap * 4, Math.round(innerW * (threeColumns ? 0.36 : 0.46)))
        readonly property real previewH: strip ? Math.round(Kirigami.Units.gridUnit * 2.4 + 80) : innerH
        readonly property real restX: strip ? gap : gap * 2 + previewW
        readonly property real restW: width - restX - gap
        readonly property real restY: strip ? gap * 2 + previewH : gap
        readonly property real restH: height - restY - gap
        readonly property bool beside: strip || threeColumns
        readonly property real sideW: beside ? Math.round((restW - gap) * 0.47) : restW

        // ---- Pinned preview, on something like a desktop ----
        Pane {
            id: previewPane
            anchors.left: parent.left
            anchors.leftMargin: body.gap
            y: body.gap
            width: body.previewW
            height: body.previewH
            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                anchors.bottomMargin: previewBar.height + Kirigami.Units.smallSpacing * 2
                radius: previewPane.radius - 4
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.tint(Kirigami.Theme.backgroundColor, Qt.alpha(Kirigami.Theme.highlightColor, 0.45)) }
                    GradientStop { position: 1; color: Qt.tint(Kirigami.Theme.backgroundColor, Qt.alpha(Kirigami.Theme.highlightColor, 0.18)) }
                }
            }

            RowLayout {
                id: previewBar
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing
                QQC2.Slider {
                    Layout.fillWidth: true
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 2
                    Layout.maximumWidth: Kirigami.Units.gridUnit * 14
                    from: page.currentSurface === "full" ? 280 : page.currentSurface === "panelVertical" ? 40 : 24
                    to: page.currentSurface === "full" ? 560 : page.currentSurface === "panelVertical" ? 160 : 72
                    value: page.previewSize
                    onMoved: {
                        var sizes = Object.assign({}, page.previewSizes);
                        sizes[page.currentSurface] = Math.round(value);
                        page.previewSizes = sizes;
                    }
                    Accessible.name: page.tr("Preview size")
                    QQC2.ToolTip.visible: hovered || pressed
                    QQC2.ToolTip.text: page.tr("Preview size") + ": " + Math.round(page.previewSize) + " " + page.tr("px")
                }
                QQC2.ToolButton {
                    Layout.alignment: Qt.AlignRight
                    text: page.previewLanguage === "ar" ? "ع" : page.previewLanguage.charAt(0).toUpperCase() + page.previewLanguage.slice(1)
                    checkable: true
                    checked: page.otherLanguage
                    onToggled: page.otherLanguage = checked
                    Accessible.name: page.tr("Preview in the other language")
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: page.tr("Preview in the other language")
                }
            }

            Item {
                id: stage
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: previewBar.top
                anchors.margins: Kirigami.Units.largeSpacing
                anchors.bottomMargin: Kirigami.Units.largeSpacing + Kirigami.Units.smallSpacing

                Ui.FullRepresentation {
                    visible: page.currentSurface === "full"
                    width: page.previewSize
                    height: naturalHeight
                    // Always the whole popup: shrink it when the window is small.
                    scale: Math.min(1, stage.width / width, stage.height / height)
                    anchors.centerIn: parent
                    preview: true
                    editor: previewEditor
                    layout: page.draftLayout.surfaces.full
                    prayerState: page.previewState
                    tokens: previewTokens
                    l10n: page.l10n
                }
                Rectangle {
                    visible: page.currentSurface !== "full"
                    anchors.centerIn: parent
                    width: body.strip ? parent.width : page.previewSize
                    height: body.strip ? page.previewSize : parent.height
                    color: Kirigami.Theme.backgroundColor
                    Kirigami.Theme.colorSet: Kirigami.Theme.Window
                    Kirigami.Theme.inherit: false
                    radius: 6
                    clip: true
                    Ui.PanelStrip {
                        anchors.centerIn: parent
                        width: vertical ? parent.width : implicitWidth
                        height: vertical ? implicitHeight : parent.height
                        surface: page.currentSurface === "full" ? "panelHorizontal" : page.currentSurface
                        layout: page.currentSurface === "full" ? ({ sections: [] }) : page.currentLayout
                        prayerState: page.previewState
                        tokens: previewTokens
                        l10n: page.l10n
                        editor: previewEditor
                        card: page.cfg_panelStyle === "card"
                        art: page.cfg_panelArt
                        padding: page.cfg_panelPadding
                        paddingEdge: page.cfg_panelPaddingEdge
                    }
                }
            }
        }

        // ---- Blocks ----
        Pane {
            id: blocksPane
            anchors.left: parent.left
            anchors.leftMargin: body.restX
            y: body.restY
            width: body.beside ? body.restW - body.sideW - body.gap : body.restW
            height: body.beside ? body.restH : Math.round((body.restH - body.gap) * 0.48)
            BlockCanvas {
                id: canvas
                anchors.fill: parent
                anchors.margins: 2
                page: page
                language: texts
            }
        }

        // ---- Side panel ----
        Pane {
            anchors.right: parent.right
            anchors.rightMargin: body.gap
            y: body.beside ? body.restY : blocksPane.y + blocksPane.height + body.gap
            width: body.sideW
            height: body.height - y - body.gap
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 0

            QQC2.TabBar {
                id: sideTabs
                Layout.fillWidth: true
                QQC2.TabButton {
                    text: page.selectedElement ? page.elementLabel(page.selectedElement.type) : page.selectedRow ? page.tr("Row") : page.tr("Whole layout")
                }
                QQC2.TabButton { text: page.tr("Add") }
                QQC2.TabButton { text: page.tr("Layouts") }
            }
            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: sideTabs.currentIndex

                component Panel: QQC2.ScrollView {
                    id: panel
                    default property alias content: panelColumn.data
                    contentWidth: availableWidth
                    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
                    Item {
                        width: panel.availableWidth
                        implicitHeight: panelColumn.implicitHeight + Kirigami.Units.largeSpacing * 2
                        ColumnLayout {
                            id: panelColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: Kirigami.Units.largeSpacing
                            spacing: Kirigami.Units.largeSpacing
                        }
                    }
                }
                component Hint: QQC2.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    opacity: 0.75
                }
                component Choice: ColumnLayout {
                    id: choice
                    property string label
                    property var model: []
                    property var value
                    signal picked(var value)
                    Layout.fillWidth: true
                    spacing: 0
                    QQC2.Label { text: choice.label }
                    QQC2.ComboBox {
                        Layout.fillWidth: true
                        model: choice.model
                        textRole: "text"
                        valueRole: "value"
                        currentIndex: page.indexOf(choice.model, choice.value)
                        // A choice can rebuild these controls, so the click finishes first.
                        onActivated: {
                            var value = currentValue;
                            Qt.callLater(function () { choice.picked(value); });
                        }
                        Accessible.name: choice.label
                    }
                }
                component IconAction: QQC2.ToolButton {
                    display: QQC2.AbstractButton.IconOnly
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: text
                }

                Panel { // ---- What is selected ----
                    // From what changes most to what changes least
                    Segments {
                        visible: !!page.selectedRow
                        model: [{ value: "layout", text: page.tr("Whole layout") }, { value: "row", text: page.tr("Row") }]
                            .concat(page.selectedElement ? [{ value: "block", text: page.tr("Block") }] : [])
                        value: page.selectedElement ? "block" : "row"
                        onPicked: function (v) {
                            if (v === "layout") {
                                page.clearSelection();
                            } else if (v === "row") {
                                page.selectRow(page.selectedSection);
                            }
                        }
                    }

                    // Whole layout
                    Hint {
                        visible: !page.selectedRow
                        text: page.tr("Click a block to change it, or drag it to another place. Drop it between two rows for a row of its own, or at the side of a row for a column beside it.")
                    }
                    NumberField {
                        visible: !page.selectedRow && page.currentSurface === "full"
                        language: texts
                        label: page.tr("Space around the content")
                        to: 60
                        value: page.currentLayout.padding !== undefined ? page.currentLayout.padding : 18
                        automatic: page.currentLayout.padding === undefined
                        onEdited: function (v) { page.setSurfaceProp("padding", v); }
                        onCleared: page.setSurfaceProp("padding", undefined)
                    }

                    NumberField {
                        visible: !page.selectedRow
                        language: texts
                        label: page.tr("Space between rows")
                        to: 48
                        value: page.currentLayout.spacing !== undefined ? page.currentLayout.spacing : page.currentSurface === "full" ? 8 : 2
                        automatic: page.currentLayout.spacing === undefined
                        onEdited: function (v) { page.setSurfaceProp("spacing", v); }
                        onCleared: page.setSurfaceProp("spacing", undefined)
                    }

                    // A row
                    RowLayout {
                        visible: !!page.selectedRow && !page.selectedElement
                        spacing: 0
                        IconAction { text: page.tr("Move row up"); icon.name: "go-up-symbolic"; enabled: page.selectedSection > 0 || page.inColumns; onClicked: page.moveRow(-1) }
                        IconAction { text: page.tr("Move row down"); icon.name: "go-down-symbolic"; enabled: page.selectedSection < page.currentSections.length - 1 || page.inColumns; onClicked: page.moveRow(1) }
                        IconAction { text: page.tr("Delete row"); icon.name: "edit-delete-symbolic"; onClicked: page.deleteRow() }
                    }
                    QQC2.Button {
                        visible: !!page.selectedRow && !page.selectedElement && page.currentSections.length > 1
                        Layout.fillWidth: true
                        icon.name: page.inColumns ? "view-split-top-bottom-symbolic" : "view-split-left-right-symbolic"
                        text: page.inColumns ? page.tr("Give it the whole width again")
                            : page.selectedSection > 0 ? page.tr("Place beside the row above") : page.tr("Place beside the row below")
                        onClicked: page.inColumns ? page.leaveColumns() : page.moveBeside()
                    }
                    Segments {
                        // Panels have one sensible direction for "automatic"; only the popup changes with its width.
                        readonly property bool popup: page.currentSurface === "full"
                        visible: !!page.selectedRow && !page.selectedElement && page.selectedRow.items.length > 1
                        label: page.tr("Blocks are placed")
                        model: [{ value: "row", text: page.tr("Side by side") }, { value: "column", text: page.tr("Stacked") }]
                            .concat(popup ? [{ value: "auto", text: page.tr("Automatic") }] : [])
                        value: !page.selectedRow ? "row" : page.selectedRow.direction !== "auto" || popup ? page.selectedRow.direction
                            : page.currentSurface === "panelVertical" ? "column" : "row"
                        onPicked: function (v) { page.setRowProp("direction", v); }
                    }
                    Segments {
                        visible: !!page.selectedRow && !page.selectedElement
                        label: page.tr("Where the blocks stand")
                        model: page.alignModel.concat([{ value: "stretch", text: page.tr("Fill the width"), icon: "format-justify-fill-symbolic" }])
                        value: page.selectedRow ? page.selectedRow.align : "center"
                        onPicked: function (v) { page.setRowProp("align", v); }
                    }
                    NumberField {
                        visible: !!page.selectedRow && !page.selectedElement && page.selectedRow.items.length > 1
                        language: texts
                        label: page.tr("Space between blocks")
                        to: 64
                        value: page.gapPx(page.selectedRow ? page.selectedRow.gap : "s")
                        automatic: !page.selectedRow || page.selectedRow.gap === "s"
                        onEdited: function (v) { page.setRowProp("gap", v); }
                        onCleared: page.setRowProp("gap", "s")
                    }
                    NumberField {
                        visible: !!page.selectedRow && !page.selectedElement
                        language: texts
                        label: page.tr("Extra space above this row")
                        from: -24
                        to: 48
                        value: page.selectedRow && page.selectedRow.before ? page.selectedRow.before : 0
                        automatic: !page.selectedRow || !page.selectedRow.before
                        onEdited: function (v) { page.setRowProp("before", v); }
                        onCleared: page.setRowProp("before", undefined)
                    }

                    Kirigami.Heading {
                        visible: page.inColumns && !page.selectedElement
                        level: 4
                        text: page.tr("This column")
                    }
                    Segments {
                        visible: page.inColumns && !page.selectedElement
                        label: page.tr("Height in the row")
                        model: [
                            { value: "start", text: page.tr("Top"), icon: "align-vertical-top-symbolic" },
                            { value: "center", text: page.tr("Middle"), icon: "align-vertical-center-symbolic" },
                            { value: "end", text: page.tr("Bottom"), icon: "align-vertical-bottom-symbolic" }
                        ]
                        value: page.selectedColumn && page.selectedColumn.colAlign ? page.selectedColumn.colAlign : "center"
                        onPicked: function (v) { page.setColumnProp("colAlign", v === "center" ? undefined : v); }
                    }
                    NumberField {
                        visible: page.inColumns && !page.selectedElement
                        language: texts
                        label: page.tr("Column width")
                        from: 10
                        to: 400
                        value: page.selectedColumn && page.selectedColumn.colWidth ? page.selectedColumn.colWidth : 100
                        automatic: !page.selectedColumn || !page.selectedColumn.colWidth
                        onEdited: function (v) { page.setColumnProp("colWidth", v); }
                        onCleared: page.setColumnProp("colWidth", undefined)
                    }
                    NumberField {
                        visible: page.inColumns && !page.selectedElement && page.selectedPlace.col > 0
                        language: texts
                        label: page.tr("Space before this column")
                        to: 80
                        value: page.selectedColumn && page.selectedColumn.colGap !== undefined ? page.selectedColumn.colGap : page.currentSurface === "full" ? 12 : 8
                        automatic: !page.selectedColumn || page.selectedColumn.colGap === undefined
                        onEdited: function (v) { page.setColumnProp("colGap", v); }
                        onCleared: page.setColumnProp("colGap", undefined)
                    }

                    // A block
                    RowLayout {
                        visible: !!page.selectedElement
                        spacing: 0
                        IconAction { text: page.tr("Move earlier"); icon.name: texts.isRtl ? "go-next-symbolic" : "go-previous-symbolic"; onClicked: page.step(-1) }
                        IconAction { text: page.tr("Move later"); icon.name: texts.isRtl ? "go-previous-symbolic" : "go-next-symbolic"; onClicked: page.step(1) }
                        IconAction { text: page.tr("Duplicate"); icon.name: "edit-copy-symbolic"; onClicked: page.duplicateItem(page.selectedSection, page.selectedIndex) }
                        IconAction { text: page.tr("Delete"); icon.name: "edit-delete-symbolic"; onClicked: page.removeItem(page.selectedSection, page.selectedIndex) }
                    }
                    Repeater {
                        model: page.inspectorProps
                        delegate: Loader {
                            id: prop
                            required property var modelData
                            readonly property var value: {
                                var props = page.selectedElement ? page.selectedElement.props : {};
                                return props[modelData.key] !== undefined ? props[modelData.key] : modelData.default;
                            }
                            Layout.fillWidth: true
                            sourceComponent: modelData.type === "size" ? sizeControl : modelData.type === "bool" ? boolControl : modelData.type === "text" ? textControl : enumControl
                            Component {
                                id: sizeControl
                                NumberField {
                                    language: texts
                                    label: page.names.t(prop.modelData.labelKey)
                                    from: prop.modelData.key === "thickness" ? 1 : 6
                                    to: prop.modelData.key === "thickness" ? 24 : 120
                                    value: page.selectedElement ? page.sizePx(page.selectedElement, prop.modelData.key, prop.value) : 0
                                    automatic: typeof prop.value !== "number"
                                    onEdited: function (v) { page.setItemProp(prop.modelData.key, v); }
                                    onCleared: page.setItemProp(prop.modelData.key, prop.modelData.default)
                                }
                            }
                            Component {
                                id: boolControl
                                QQC2.CheckBox {
                                    text: page.names.t(prop.modelData.labelKey)
                                    checked: prop.value === true
                                    onToggled: page.setItemProp(prop.modelData.key, checked)
                                }
                            }
                            Component {
                                id: textControl
                                QQC2.TextField {
                                    placeholderText: page.names.t(prop.modelData.labelKey)
                                    text: prop.value || ""
                                    onTextEdited: page.setItemProp(prop.modelData.key, text)
                                }
                            }
                            Component {
                                id: enumControl
                                Choice {
                                    label: page.names.t(prop.modelData.labelKey)
                                    model: page.options(prop.modelData.options)
                                    value: prop.value
                                    onPicked: function (v) { page.setItemProp(prop.modelData.key, v); }
                                }
                            }
                        }
                    }
                    RowLayout {
                        visible: !!page.selectedElement && Registry.takesColor(page.selectedElement.type)
                        QQC2.CheckBox {
                            text: page.tr("Own color")
                            checked: page.styleValue("color", "") !== ""
                            onToggled: page.setStyle("color", checked ? previewTokens.accentColor.toString() : undefined)
                        }
                        KQuickControls.ColorButton {
                            visible: page.styleValue("color", "") !== ""
                            showAlphaChannel: false
                            color: page.styleValue("color", "#000000")
                            onAccepted: function (color) { page.setStyle("color", color.toString().substring(0, 7)); }
                        }
                    }
                    RowLayout {
                        visible: !!page.selectedElement && Registry.takesAlign(page.selectedElement.type)
                        spacing: 0
                        Segments {
                            label: page.tr("Text position in its box")
                            model: page.alignModel
                            value: page.styleValue("align", "")
                            onPicked: function (v) { page.setStyle("align", v); }
                        }
                        IconAction {
                            Layout.alignment: Qt.AlignBottom
                            text: page.tr("Back to automatic")
                            icon.name: "edit-reset-symbolic"
                            enabled: page.styleValue("align", "") !== ""
                            opacity: enabled ? 1 : 0.25
                            onClicked: page.setStyle("align", undefined)
                        }
                    }
                    QQC2.CheckBox {
                        // A horizontal panel always gives the layout the width it needs.
                        visible: !!page.selectedElement && page.currentSurface !== "panelHorizontal"
                        text: page.tr("Hide it when space is tight")
                        checked: !!page.selectedElement && page.selectedElement.fit === "hideTight"
                        onToggled: page.setItemFit(checked ? "hideTight" : "keep")
                    }
                    QQC2.ToolButton {
                        visible: !!page.selectedElement
                        text: page.tr("Fine-tuning")
                        icon.name: page.fineTuning ? "arrow-down-symbolic" : texts.isRtl ? "arrow-left-symbolic" : "arrow-right-symbolic"
                        onClicked: page.fineTuning = !page.fineTuning
                        Accessible.expandable: true
                        Accessible.expanded: page.fineTuning
                    }
                    NumberField {
                        visible: page.fineTuning && !!page.selectedElement
                        language: texts
                        label: page.tr("Box width")
                        from: 10
                        to: 500
                        value: page.styleValue("width", 120)
                        automatic: page.styleValue("width", undefined) === undefined
                        onEdited: function (v) { page.setStyle("width", v); }
                        onCleared: page.setStyle("width", undefined)
                    }
                    Repeater {
                        model: [
                            { key: "before", label: "Space before", from: -40, to: 80, base: 0 },
                            { key: "after", label: "Space after", from: -40, to: 80, base: 0 },
                            { key: "shift", label: "Move down or up", from: -40, to: 40, base: 0 },
                            { key: "opacity", label: "Opacity", from: 10, to: 100, base: 1, factor: 100, suffix: "%" }
                        ]
                        delegate: NumberField {
                            required property var modelData
                            readonly property int factor: modelData.factor || 1
                            visible: page.fineTuning && !!page.selectedElement
                            language: texts
                            label: page.tr(modelData.label)
                            suffix: modelData.suffix || "px"
                            from: modelData.from
                            to: modelData.to
                            value: Math.round(page.styleValue(modelData.key, modelData.base) * factor)
                            automatic: page.styleValue(modelData.key, undefined) === undefined
                            onEdited: function (v) { page.setStyle(modelData.key, v / factor); }
                            onCleared: page.setStyle(modelData.key, undefined)
                        }
                    }
                    NumberField {
                        visible: page.fineTuning && !!page.selectedElement && (Registry.isText(page.selectedElement.type) || page.selectedElement.type === "dua")
                        language: texts
                        label: page.tr("Text weight")
                        suffix: ""
                        from: 300
                        to: 800
                        value: page.styleValue("weight", 400)
                        automatic: page.styleValue("weight", undefined) === undefined
                        onEdited: function (v) { page.setStyle("weight", v); }
                        onCleared: page.setStyle("weight", undefined)
                    }
                    QQC2.Button {
                        visible: !!page.selectedElement && !!page.selectedElement.style
                        text: page.tr("Reset this block's adjustments")
                        icon.name: "edit-reset-symbolic"
                        onClicked: page.clearStyle()
                    }
                }

                Panel { // ---- New blocks ----
                    Hint { text: page.tr("Drag a block into the layout, or click it to add it below.") }
                    Repeater {
                        model: Registry.groups()
                        delegate: ColumnLayout {
                            id: group
                            required property string modelData
                            Layout.fillWidth: true
                            spacing: Kirigami.Units.smallSpacing
                            QQC2.Label { text: page.names.t("group." + group.modelData); opacity: 0.75 }
                            Flow {
                                Layout.fillWidth: true
                                spacing: Kirigami.Units.smallSpacing
                                Repeater {
                                    model: Registry.list().filter(function (e) { return e.group === group.modelData; })
                                    delegate: QQC2.Button {
                                        id: tile
                                        required property var modelData
                                        text: page.elementLabel(modelData.type)
                                        onClicked: page.addElement(modelData.type)
                                        MouseArea {
                                            id: tileMouse
                                            anchors.fill: parent
                                            preventStealing: true
                                            cursorShape: Qt.PointingHandCursor
                                            property point from
                                            onPressed: function (event) { from = Qt.point(event.x, event.y); }
                                            onPositionChanged: function (event) {
                                                if (!canvas.drag && Math.abs(event.x - from.x) + Math.abs(event.y - from.y) > 8) {
                                                    canvas.begin({ type: tile.modelData.type });
                                                }
                                                canvas.dragTo(tileMouse, event.x, event.y);
                                            }
                                            onReleased: {
                                                if (canvas.drag) {
                                                    canvas.end();
                                                } else {
                                                    page.addElement(tile.modelData.type);
                                                }
                                            }
                                            onCanceled: canvas.cancel()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Panel { // ---- Ready layouts ----
                    Hint { text: page.tr("Choosing a layout replaces the blocks you see. Undo brings them back.") }
                    LayoutCard {
                        visible: page.savedPresetName === "custom"
                        title: page.tr("Your saved layout")
                        layoutData: LayoutModel.load(page.savedJson).surfaces[page.currentSurface]
                        inUse: true
                        current: JSON.stringify(layoutData) === JSON.stringify(page.currentLayout)
                        onChosen: page.edit(function (s, doc) { doc.surfaces[page.currentSurface] = LayoutModel.load(page.savedJson).surfaces[page.currentSurface]; })
                    }
                    Repeater {
                        model: Presets.list()
                        delegate: LayoutCard {
                            required property string modelData
                            title: page.presetTexts[modelData][0]
                            hint: page.presetTexts[modelData][1]
                            layoutData: Presets.get(modelData)[page.currentSurface]
                            inUse: page.savedPresetName === modelData
                            current: page.currentPresetName === modelData
                            onChosen: page.applyPreset(modelData)
                        }
                    }
                }
            }
        }

        }
        // The block being dragged
        Rectangle {
            visible: !!canvas.drag
            readonly property point at: visible ? canvas.mapToItem(body, canvas.pointer.x, canvas.pointer.y) : Qt.point(0, 0)
            x: at.x + 10
            y: at.y + 10
            width: ghostLabel.implicitWidth + 20
            height: ghostLabel.implicitHeight + 10
            radius: Kirigami.Units.cornerRadius
            color: Kirigami.Theme.highlightColor
            opacity: 0.92
            QQC2.Label {
                id: ghostLabel
                anchors.centerIn: parent
                text: canvas.drag ? page.elementLabel(canvas.drag.type) : ""
                color: Kirigami.Theme.highlightedTextColor
            }
        }
    }

    component LayoutCard: QQC2.AbstractButton {
        id: card
        property string title
        property string hint
        property var layoutData: ({ sections: [] })
        property bool inUse: false
        property bool current: false
        signal chosen()
        Layout.fillWidth: true
        implicitHeight: cardRow.implicitHeight + 16
        onClicked: chosen()
        Accessible.name: title
        background: Rectangle {
            radius: Kirigami.Units.cornerRadius
            color: Kirigami.Theme.alternateBackgroundColor
            border.width: card.current ? 2 : 1
            border.color: card.current || card.hovered || card.activeFocus ? Kirigami.Theme.highlightColor
                : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
        }
        contentItem: Item {
            RowLayout {
                id: cardRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 6
                spacing: Kirigami.Units.largeSpacing
                Item {
                    id: thumb
                    Layout.preferredWidth: Math.round(card.width * 0.36)
                    Layout.preferredHeight: page.currentSurface === "panelHorizontal" ? 34 : 92
                    clip: true
                    Ui.SurfaceView {
                        anchors.centerIn: parent
                        width: page.currentSurface === "full" ? 324 : implicitWidth
                        scale: Math.min(1, thumb.width / Math.max(1, width), thumb.height / Math.max(1, implicitHeight))
                        surface: page.currentSurface
                        compact: page.currentSurface !== "full"
                        constraintWidth: page.currentSurface === "full" ? 324 : 200
                        layout: card.layoutData
                        prayerState: page.previewState
                        tokens: systemTokens
                        l10n: page.l10n
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    QQC2.Label { Layout.fillWidth: true; text: card.title; font.bold: true; wrapMode: Text.WordWrap }
                    QQC2.Label { Layout.fillWidth: true; visible: text.length > 0; text: card.hint; wrapMode: Text.WordWrap; opacity: 0.75; font: Kirigami.Theme.smallFont }
                    QQC2.Label {
                        visible: card.inUse || card.current
                        text: card.inUse && card.current ? page.tr("In use") + " ✓" : card.inUse ? page.tr("In use") : page.tr("Selected")
                        color: card.inUse ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.highlightColor
                        font: Kirigami.Theme.smallFont
                    }
                }
            }
        }
    }
    Ui.ThemeTokens { // cards sit on the settings background, not on a theme's
        id: systemTokens
        appearance: ({ colorSource: "system" })
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: page.previewLanguage
    }
}
