import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import ".." as Ui
import "../code/LayoutModel.js" as LayoutModel
import "../code/ElementRegistry.js" as Registry
import "../code/Presets.js" as Presets
import "../code/L10n.js" as L10n
import "../code/PreviewState.js" as PreviewState
import "../code/ThemePresets.js" as ThemePresets

KCM.SimpleKCM {
    id: page

    property string cfg_layoutJson: ""

    // Context for the live preview (supplied by the config dialog where available).
    property string cfg_languageMode: "system"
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

    property var draftLayout: LayoutModel.defaults()
    property string currentSurface: "panelHorizontal"
    property string previewLanguageMode: "auto"
    property real previewWidth: 320
    property int activeSection: 0
    property int pendingSection: -1
    property int selectedSection: -1
    property int selectedIndex: -1
    property bool internalChange: false

    // The theme that replaces the popup layout with its own design, if any.
    readonly property var sceneTheme: {
        var theme = ThemePresets.get(cfg_customTheme);
        return cfg_colorSource === "custom" && cfg_backgroundMode === "theme" && cfg_themeLayout && theme.scene ? theme : null;
    }
    readonly property var previewState: PreviewState.make()
    readonly property var uiLanguages: {
        var loc = Qt.locale();
        if (loc && loc.uiLanguages && loc.uiLanguages.length > 0) {
            return loc.uiLanguages;
        }
        return [loc && loc.name ? loc.name : "en"];
    }
    readonly property string widgetLanguageResolved: L10n.resolveLanguage(cfg_languageMode, uiLanguages)
    readonly property string previewLanguage: previewLanguageMode === "auto" ? widgetLanguageResolved : previewLanguageMode
    readonly property var l10n: L10n.make(previewLanguage, cfg_digitStyle, cfg_use24Hour)

    readonly property var previewAppearance: ({
        fontFamily: cfg_fontFamily,
        fontScale: cfg_fontScale,
        colorSource: cfg_colorSource,
        customTheme: cfg_customTheme,
        themeLayout: false, // this page edits the layout, so always show it
        backgroundMode: cfg_backgroundMode,
        backgroundImage: cfg_backgroundImage,
        backgroundDim: cfg_backgroundDim
    })

    readonly property var currentLayout: draftLayout && draftLayout.surfaces ? draftLayout.surfaces[currentSurface] : ({ "sections": [] })
    readonly property var currentSections: currentLayout && currentLayout.sections ? currentLayout.sections : []
    readonly property var selectedElement: {
        if (selectedSection < 0 || selectedIndex < 0 || !currentSections[selectedSection]) {
            return null;
        }
        var items = currentSections[selectedSection].items;
        return items && items[selectedIndex] !== undefined ? items[selectedIndex] : null;
    }
    readonly property var selectedManifest: selectedElement ? Registry.get(selectedElement.type) : null
    readonly property var inspectorProps: {
        var element = selectedElement;
        if (!element) {
            return [];
        }
        var manifest = Registry.get(element.type);
        if (!manifest) {
            return [];
        }
        var out = [];
        for (var i = 0; i < manifest.props.length; i++) {
            var p = manifest.props[i];
            if (!Registry.propConditionMet(p.visibleWhen, element.props)) {
                continue;
            }
            out.push({ key: p.key, labelKey: p.labelKey, type: p.type, options: p.options, default: p.default });
        }
        return out;
    }

    readonly property var surfaceModel: [
        { id: "panelHorizontal", label: "Horizontal panel" },
        { id: "panelVertical", label: "Vertical panel" },
        { id: "full", label: "Popup & desktop" }
    ]
    readonly property var presetIds: ["custom"].concat(Presets.list())
    readonly property var presetLabels: ["Custom", "Next Prayer", "Minimal", "All Prayers", "Hero"]
    readonly property int presetIndex: {
        var name = LayoutModel.presetForSurface(draftLayout, currentSurface);
        var idx = presetIds.indexOf(name);
        return idx >= 0 ? idx : 0;
    }
    readonly property string currentPresetName: LayoutModel.presetForSurface(draftLayout, currentSurface)
    readonly property var sectionChoices: {
        var out = [];
        for (var i = 0; i < page.currentSections.length; i++) {
            out.push("Section " + (i + 1));
        }
        return out;
    }
    readonly property int minPreviewWidth: currentSurface === "panelVertical" ? 60 : 220
    readonly property int maxPreviewWidth: currentSurface === "panelVertical" ? 160 : 560

    readonly property var directionModel: [
        { value: "row", text: l10n.t("opt.row") },
        { value: "column", text: l10n.t("opt.column") },
        { value: "auto", text: l10n.t("opt.auto") }
    ]
    readonly property var alignModel: [
        { value: "start", text: l10n.t("opt.start") },
        { value: "center", text: l10n.t("opt.center") },
        { value: "end", text: l10n.t("opt.end") },
        { value: "stretch", text: l10n.t("opt.stretch") }
    ]
    readonly property var gapModel: [
        { value: "xs", text: "XS" },
        { value: "s", text: "S" },
        { value: "m", text: "M" },
        { value: "l", text: "L" }
    ]
    readonly property var fitModel: [
        { value: "keep", text: l10n.t("opt.keep") },
        { value: "hideTight", text: l10n.t("opt.hideTight") }
    ]
    readonly property var previewLanguageModel: [
        { value: "auto", text: "Widget language" },
        { value: "ar", text: "العربية" },
        { value: "en", text: "English" }
    ]

    Ui.FontBundle {
        id: bundledFonts
    }

    Ui.ThemeTokens {
        id: previewTokens
        appearance: page.previewAppearance
        bundledFamily: bundledFonts.family
        bundledArabicFamily: bundledFonts.arabicFamily
        bundledDisplayFamily: bundledFonts.displayFamily
        language: page.previewLanguage
    }

    Component.onCompleted: page.loadDraft()

    onCfg_layoutJsonChanged: {
        if (!internalChange && cfg_layoutJson !== JSON.stringify(draftLayout)) {
            loadDraft();
        }
    }

    function presetTitle(name) {
        switch (name) {
        case "nextPrayer": return "Next Prayer";
        case "minimal": return "Minimal";
        case "allPrayers": return "All Prayers";
        case "hero": return "Hero";
        default: return name;
        }
    }

    function presetHint(name) {
        switch (name) {
        case "nextPrayer": return "Name, time and countdown, the sun path and the full list";
        case "minimal": return "Name, time, countdown and the sun path, without the list";
        case "allPrayers": return "Dates and the full timetable";
        case "hero": return "Large centered prayer name, the sun path and the full list";
        default: return "";
        }
    }

    function resetPreset() {
        applyPreset(currentPresetName === "custom" ? "nextPrayer" : currentPresetName);
    }

    function openAddSheet(sectionIndex) {
        pendingSection = sectionIndex;
        addElementSheet.open();
    }

    function moveItemToSection(fromSection, itemIndex, toSection) {
        if (toSection === fromSection || !page.currentSections[toSection] || !page.currentSections[fromSection]) {
            return;
        }
        mutateDraft(function (doc) {
            var sections = doc.surfaces[page.currentSurface].sections;
            var moved = sections[fromSection].items.splice(itemIndex, 1)[0];
            if (!moved) {
                return;
            }
            sections[toSection].items.push(moved);
            page.activeSection = toSection;
            page.selectedSection = toSection;
            page.selectedIndex = sections[toSection].items.length - 1;
        });
    }

    function indexForValue(model, value) {
        if (!model) {
            return 0;
        }
        for (var i = 0; i < model.length; i++) {
            if (model[i].value === value) {
                return i;
            }
        }
        return 0;
    }

    function loadDraft() {
        draftLayout = LayoutModel.load(cfg_layoutJson);
        clearSelection();
        if (activeSection >= currentSections.length) {
            activeSection = 0;
        }
    }

    function commitDraft() {
        internalChange = true;
        cfg_layoutJson = JSON.stringify(draftLayout);
        internalChange = false;
        reconcileSelection();
    }

    function reconcileSelection() {
        if (!currentSections[selectedSection] || selectedIndex >= currentSections[selectedSection].items.length) {
            clearSelection();
        }
        if (activeSection >= currentSections.length) {
            activeSection = Math.max(0, currentSections.length - 1);
        }
    }

    function clearSelection() {
        selectedSection = -1;
        selectedIndex = -1;
        if (inspectorSheet.opened) {
            inspectorSheet.close();
        }
    }

    function selectItem(sectionIndex, itemIndex) {
        activeSection = sectionIndex;
        selectedSection = sectionIndex;
        selectedIndex = itemIndex;
        inspectorSheet.open();
    }

    function setSurface(id) {
        if (currentSurface === id) {
            return;
        }
        currentSurface = id;
        previewWidth = id === "full" ? 360 : id === "panelVertical" ? 84 : 320;
        clearSelection();
        activeSection = 0;
    }

    function mutateDraft(mutator) {
        var doc = LayoutModel.clone(page.draftLayout);
        mutator(doc);
        page.draftLayout = doc;
        page.commitDraft();
    }

    function applyPreset(name) {
        clearSelection();
        draftLayout = LayoutModel.applyPreset(draftLayout, currentSurface, name);
        previewWidth = currentSurface === "full" ? 360 : currentSurface === "panelVertical" ? 84 : 320;
        activeSection = 0;
        commitDraft();
    }

    function addSection() {
        mutateDraft(function (doc) {
            var sections = doc.surfaces[page.currentSurface].sections;
            sections.push({ direction: "row", align: "center", gap: "s", items: [] });
            page.activeSection = sections.length - 1;
        });
        clearSelection();
    }

    function moveSection(index, delta) {
        var target = index + delta;
        if (target < 0 || target >= page.currentSections.length) {
            return;
        }
        clearSelection();
        mutateDraft(function (doc) {
            var sections = doc.surfaces[page.currentSurface].sections;
            var tmp = sections[index];
            sections[index] = sections[target];
            sections[target] = tmp;
            page.activeSection = target;
        });
    }

    function deleteSection(index) {
        clearSelection();
        mutateDraft(function (doc) {
            doc.surfaces[page.currentSurface].sections.splice(index, 1);
        });
    }

    function setSectionProp(sectionIndex, key, value) {
        clearSelection();
        mutateDraft(function (doc) {
            doc.surfaces[page.currentSurface].sections[sectionIndex][key] = value;
        });
    }

    function elementsForGroup(group) {
        var out = [];
        var all = Registry.list();
        for (var i = 0; i < all.length; i++) {
            if (all[i].group === group) {
                out.push(all[i]);
            }
        }
        return out;
    }

    function elementLabel(type) {
        var manifest = Registry.get(type);
        return manifest ? page.l10n.t(manifest.labelKey) : type;
    }

    function optionsModel(prop) {
        var out = [];
        if (!prop || !prop.options) {
            return out;
        }
        for (var i = 0; i < prop.options.length; i++) {
            var o = prop.options[i];
            out.push({ value: o.value, text: page.l10n.t(o.labelKey) });
        }
        return out;
    }

    function addElementToSection(type, sectionIndex) {
        var item = LayoutModel.makeItem(type);
        if (!item) {
            return;
        }
        clearSelection();
        mutateDraft(function (doc) {
            var sections = doc.surfaces[page.currentSurface].sections;
            if (sections.length === 0) {
                sections.push({ direction: "row", align: "center", gap: "s", items: [] });
                page.activeSection = 0;
            }
            var target = Math.max(0, Math.min(sectionIndex >= 0 ? sectionIndex : page.activeSection, sections.length - 1));
            sections[target].items.push(LayoutModel.clone(item));
            page.activeSection = target;
            page.selectedSection = target;
            page.selectedIndex = sections[target].items.length - 1;
        });
    }

    function addElement(type) {
        addElementToSection(type, activeSection);
    }

    function handleDrop(sectionIndex, text) {
        if (!text) {
            return;
        }
        if (text.indexOf("add:") === 0) {
            addElementToSection(text.substring(4), sectionIndex);
            return;
        }
        if (text.indexOf("move:") === 0) {
            var parts = text.split(":");
            var fromSection = parseInt(parts[1], 10);
            var fromIndex = parseInt(parts[2], 10);
            if (!isFinite(fromSection) || !isFinite(fromIndex)) {
                return;
            }
            clearSelection();
            mutateDraft(function (doc) {
                var sections = doc.surfaces[page.currentSurface].sections;
                var source = sections[fromSection];
                if (!source || !source.items[fromIndex]) {
                    return;
                }
                var moved = source.items.splice(fromIndex, 1)[0];
                if (!sections[sectionIndex]) {
                    return;
                }
                sections[sectionIndex].items.push(moved);
                page.activeSection = sectionIndex;
                page.selectedSection = sectionIndex;
                page.selectedIndex = sections[sectionIndex].items.length - 1;
            });
        }
    }

    function removeItem(sectionIndex, itemIndex) {
        if (selectedSection === sectionIndex) {
            if (selectedIndex === itemIndex) {
                clearSelection();
            } else if (selectedIndex > itemIndex) {
                selectedIndex -= 1;
            }
        }
        mutateDraft(function (doc) {
            var section = doc.surfaces[page.currentSurface].sections[sectionIndex];
            if (section) {
                section.items.splice(itemIndex, 1);
            }
        });
    }

    function moveItem(sectionIndex, itemIndex, delta) {
        var target = itemIndex + delta;
        var items = page.currentSections[sectionIndex] ? page.currentSections[sectionIndex].items : [];
        if (target < 0 || target >= items.length) {
            return;
        }
        activeSection = sectionIndex;
        mutateDraft(function (doc) {
            var list = doc.surfaces[page.currentSurface].sections[sectionIndex].items;
            var tmp = list[itemIndex];
            list[itemIndex] = list[target];
            list[target] = tmp;
            page.selectedSection = sectionIndex;
            page.selectedIndex = target;
        });
    }

    function setItemProp(sectionIndex, itemIndex, key, value) {
        mutateDraft(function (doc) {
            var section = doc.surfaces[page.currentSurface].sections[sectionIndex];
            if (section && section.items[itemIndex]) {
                section.items[itemIndex].props[key] = value;
            }
        });
    }

    function setItemFit(sectionIndex, itemIndex, value) {
        mutateDraft(function (doc) {
            var section = doc.surfaces[page.currentSurface].sections[sectionIndex];
            if (section && section.items[itemIndex]) {
                section.items[itemIndex].fit = value === "hideTight" ? "hideTight" : "keep";
            }
        });
    }

    ColumnLayout {
        id: mainColumn
        width: parent ? parent.width : implicitWidth
        spacing: Kirigami.Units.largeSpacing

        QQC2.ButtonGroup { id: surfaceButtonGroup; exclusive: true }

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: page.surfaceModel
                QQC2.Button {
                    required property var modelData
                    text: modelData.label
                    checkable: true
                    checked: page.currentSurface === modelData.id
                    QQC2.ButtonGroup.group: surfaceButtonGroup
                    onClicked: page.setSurface(modelData.id)
                }
            }
            Item { Layout.fillWidth: true }
        }

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: page.currentSurface === "full" && page.sceneTheme !== null
            type: Kirigami.MessageType.Information
            text: page.sceneTheme ? "The " + page.sceneTheme.name + " theme draws its own popup, so this layout is not shown right now. To use it, turn off \"Use this theme's own design\" on the Appearance page." : ""
        }

        Flow {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                spacing: 2
                QQC2.Label { text: "Preview:" }
                QQC2.ComboBox {
                    id: previewLanguageCombo
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 9
                    model: page.previewLanguageModel
                    textRole: "text"
                    valueRole: "value"
                    currentIndex: page.indexForValue(page.previewLanguageModel, page.previewLanguageMode)
                    onActivated: page.previewLanguageMode = currentValue
                }
            }

            RowLayout {
                spacing: 2
                QQC2.Label { text: "Width:" }
                QQC2.Slider {
                    id: previewWidthSlider
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 9
                    from: page.minPreviewWidth
                    to: page.maxPreviewWidth
                    stepSize: 1
                    onMoved: page.previewWidth = Math.round(value)
                }
                QQC2.Label {
                    text: Math.round(page.previewWidth) + " px"
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 3
                    opacity: 0.75
                }
            }
        }

        Binding {
            target: previewWidthSlider
            property: "value"
            value: page.previewWidth
        }

        // Live preview using the same renderer as the applet.
        Item {
            id: previewHost
            Layout.fillWidth: true
            Layout.preferredHeight: fullPreview.visible ? fullPreview.height : panelFrame.height

            Ui.FullRepresentation {
                id: fullPreview
                visible: page.currentSurface === "full"
                x: 0
                y: 0
                width: page.previewWidth
                height: naturalHeight
                preview: true
                layout: page.currentLayout
                prayerState: page.previewState
                tokens: previewTokens
                l10n: page.l10n
            }

            Rectangle {
                id: panelFrame
                visible: page.currentSurface !== "full"
                width: page.previewWidth
                height: page.currentSurface === "panelVertical"
                    ? Math.max(120, panelSurface.implicitHeight + 20)
                    : Math.max(46, panelSurface.implicitHeight + 18)
                radius: 12
                color: previewTokens.custom ? previewTokens.cardColor : Kirigami.Theme.backgroundColor
                border.width: 1
                border.color: previewTokens.borderColor
                clip: true

                Ui.SurfaceView {
                    id: panelSurface
                    anchors.centerIn: parent
                    width: implicitWidth
                    constraintWidth: panelFrame.width
                    surface: page.currentSurface
                    layout: page.currentLayout
                    prayerState: page.previewState
                    tokens: previewTokens
                    l10n: page.l10n
                    compact: true
                }
            }
        }

        // Presets gallery
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                QQC2.Label {
                    text: "Start from a preset"
                    font.bold: true
                }
                QQC2.Label {
                    visible: page.currentPresetName === "custom"
                    text: "Customised"
                    color: Kirigami.Theme.highlightColor
                    font: Kirigami.Theme.smallFont
                }
                Item { Layout.fillWidth: true }
                QQC2.Button {
                    visible: page.currentPresetName === "custom"
                    text: "Reset to Next Prayer"
                    icon.name: "document-revert-symbolic"
                    onClicked: page.resetPreset()
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Repeater {
                    model: Presets.list()
                    delegate: QQC2.Button {
                        id: presetButton
                        required property string modelData
                        text: page.presetTitle(presetButton.modelData)
                        checkable: true
                        checked: page.currentPresetName === presetButton.modelData
                        onClicked: page.applyPreset(presetButton.modelData)
                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.text: page.presetHint(presetButton.modelData)
                    }
                }
            }

            QQC2.Label {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: page.currentPresetName === "custom"
                    ? "This surface has been changed from the preset. Pick a preset to start over, or keep editing below."
                    : page.presetHint(page.currentPresetName) + "."
                font: Kirigami.Theme.smallFont
                opacity: 0.72
                wrapMode: Text.WordWrap
            }
        }

        // Structure board
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            QQC2.Label {
                text: "Structure"
                font.bold: true
            }
            QQC2.Label {
                text: "Click an element to edit it. Drag chips between sections or use the arrows."
                font: Kirigami.Theme.smallFont
                opacity: 0.72
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                elide: Text.ElideRight
            }
            QQC2.Button {
                icon.name: "list-add-symbolic"
                text: "Add section"
                onClicked: page.addSection()
            }
        }

        QQC2.Label {
            visible: page.currentSections.length === 0
            text: "This surface has no sections yet. Add a section, then click or drag elements into it."
            opacity: 0.75
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        Repeater {
            model: page.currentSections
            delegate: Rectangle {
                id: sectionBox
                required property var modelData
                required property int index
                readonly property var sectionItems: modelData && modelData.items ? modelData.items : []
                Layout.fillWidth: true
                implicitHeight: sectionColumn.implicitHeight + 16
                radius: 8
                color: Kirigami.Theme.alternateBackgroundColor
                border.width: dropArea.containsDrag || page.activeSection === index ? 2 : 1
                border.color: dropArea.containsDrag
                    ? Kirigami.Theme.highlightColor
                    : (page.activeSection === index ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor)

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: Kirigami.Theme.highlightColor
                    opacity: dropArea.containsDrag ? 0.10 : 0.0
                    Behavior on opacity {
                        NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: page.activeSection = sectionBox.index
                }

                DropArea {
                    id: dropArea
                    anchors.fill: parent
                    onEntered: page.activeSection = sectionBox.index
                    onDropped: function (drop) {
                        page.handleDrop(sectionBox.index, drop.text);
                    }
                }

                ColumnLayout {
                    id: sectionColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        QQC2.Label {
                            text: "Section " + (sectionBox.index + 1)
                            font.bold: true
                        }
                        QQC2.Label {
                            visible: dropArea.containsDrag
                            text: "Drop here"
                            color: Kirigami.Theme.highlightColor
                            font.bold: true
                        }
                        QQC2.Label {
                            visible: sectionBox.sectionItems.length === 0 && !dropArea.containsDrag
                            text: "No elements yet"
                            opacity: 0.6
                            font: Kirigami.Theme.smallFont
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            elide: Text.ElideRight
                        }
                        Item {
                            visible: sectionBox.sectionItems.length > 0
                            Layout.fillWidth: true
                        }

                        QQC2.Button {
                            icon.name: "list-add-symbolic"
                            text: "Add element"
                            onClicked: page.openAddSheet(sectionBox.index)
                        }
                        QQC2.ToolButton {
                            icon.name: "go-up-symbolic"
                            enabled: sectionBox.index > 0
                            onClicked: page.moveSection(sectionBox.index, -1)
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.text: "Move section up"
                        }
                        QQC2.ToolButton {
                            icon.name: "go-down-symbolic"
                            enabled: sectionBox.index < page.currentSections.length - 1
                            onClicked: page.moveSection(sectionBox.index, 1)
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.text: "Move section down"
                        }
                        QQC2.ToolButton {
                            icon.name: "edit-delete-symbolic"
                            onClicked: page.deleteSection(sectionBox.index)
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.text: "Delete section"
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        RowLayout {
                            spacing: 2
                            QQC2.Label {
                                text: page.l10n.t("prop.direction")
                                font: Kirigami.Theme.smallFont
                                opacity: 0.72
                            }
                            QQC2.ComboBox {
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                                model: page.directionModel
                                textRole: "text"
                                valueRole: "value"
                                currentIndex: page.indexForValue(page.directionModel, sectionBox.modelData.direction)
                                onActivated: page.setSectionProp(sectionBox.index, "direction", currentValue)
                            }
                        }
                        RowLayout {
                            spacing: 2
                            QQC2.Label {
                                text: page.l10n.t("prop.align")
                                font: Kirigami.Theme.smallFont
                                opacity: 0.72
                            }
                            QQC2.ComboBox {
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 7
                                model: page.alignModel
                                textRole: "text"
                                valueRole: "value"
                                currentIndex: page.indexForValue(page.alignModel, sectionBox.modelData.align)
                                onActivated: page.setSectionProp(sectionBox.index, "align", currentValue)
                            }
                        }
                        RowLayout {
                            spacing: 2
                            QQC2.Label {
                                text: page.l10n.t("prop.gap")
                                font: Kirigami.Theme.smallFont
                                opacity: 0.72
                            }
                            QQC2.ComboBox {
                                Layout.preferredWidth: Kirigami.Units.gridUnit * 4
                                model: page.gapModel
                                textRole: "text"
                                valueRole: "value"
                                currentIndex: page.indexForValue(page.gapModel, sectionBox.modelData.gap)
                                onActivated: page.setSectionProp(sectionBox.index, "gap", currentValue)
                            }
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        visible: sectionBox.sectionItems.length > 0

                        Repeater {
                            model: sectionBox.sectionItems
                            delegate: Rectangle {
                                id: itemChip
                                required property var modelData
                                required property int index
                                readonly property bool selected: page.selectedSection === sectionBox.index && page.selectedIndex === index
                                width: chipRow.implicitWidth + 8
                                height: Kirigami.Units.gridUnit * 2.25
                                radius: 6
                                color: selected ? Kirigami.Theme.backgroundColor : Kirigami.Theme.alternateBackgroundColor
                                border.width: selected ? 2 : 1
                                border.color: selected ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor

                                Drag.active: chipMouse.drag.active
                                Drag.source: itemChip
                                Drag.hotSpot.x: width / 2
                                Drag.hotSpot.y: height / 2
                                Drag.mimeData: ({ "text/plain": "move:" + sectionBox.index + ":" + itemChip.index })

                                MouseArea {
                                    id: chipMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    drag.target: itemChip
                                    drag.axis: Drag.XAndYAxis
                                    onClicked: page.selectItem(sectionBox.index, itemChip.index)
                                    onReleased: {
                                        itemChip.x = 0;
                                        itemChip.y = 0;
                                    }
                                }

                                RowLayout {
                                    id: chipRow
                                    anchors.centerIn: parent
                                    spacing: 0

                                    QQC2.ToolButton {
                                        icon.name: "go-previous-symbolic"
                                        flat: true
                                        implicitWidth: 24
                                        implicitHeight: 24
                                        enabled: itemChip.index > 0
                                        onClicked: page.moveItem(sectionBox.index, itemChip.index, -1)
                                        QQC2.ToolTip.visible: hovered
                                        QQC2.ToolTip.text: "Move earlier"
                                    }
                                    QQC2.Label {
                                        text: page.elementLabel(itemChip.modelData.type)
                                        font: Kirigami.Theme.defaultFont
                                        color: Kirigami.Theme.textColor
                                        leftPadding: 2
                                        rightPadding: 2
                                    }
                                    QQC2.ToolButton {
                                        icon.name: "go-next-symbolic"
                                        flat: true
                                        implicitWidth: 24
                                        implicitHeight: 24
                                        enabled: itemChip.index < sectionBox.sectionItems.length - 1
                                        onClicked: page.moveItem(sectionBox.index, itemChip.index, 1)
                                        QQC2.ToolTip.visible: hovered
                                        QQC2.ToolTip.text: "Move later"
                                    }
                                    QQC2.ToolButton {
                                        icon.name: "list-remove-symbolic"
                                        flat: true
                                        implicitWidth: 24
                                        implicitHeight: 24
                                        onClicked: page.removeItem(sectionBox.index, itemChip.index)
                                        QQC2.ToolTip.visible: hovered
                                        QQC2.ToolTip.text: "Remove element"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

    }

    Kirigami.OverlaySheet {
        id: addElementSheet
        title: page.pendingSection >= 0 ? "Add element to Section " + (page.pendingSection + 1) : "Add element"
        onClosed: page.pendingSection = -1

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: Registry.groups()
                delegate: ColumnLayout {
                    id: addGroup
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 2

                    QQC2.Label {
                        text: page.l10n.t("group." + addGroup.modelData)
                        font: Kirigami.Theme.smallFont
                        opacity: 0.72
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing
                        Repeater {
                            model: page.elementsForGroup(addGroup.modelData)
                            delegate: QQC2.Button {
                                id: addButton
                                required property var modelData
                                text: page.l10n.t(addButton.modelData.labelKey)
                                onClicked: {
                                    page.addElementToSection(addButton.modelData.type, page.pendingSection);
                                    addElementSheet.close();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Kirigami.OverlaySheet {
        id: inspectorSheet
        title: "Edit " + page.elementLabel(page.selectedElement ? page.selectedElement.type : "")
        onClosed: {
            if (page.selectedSection !== -1 || page.selectedIndex !== -1) {
                page.selectedSection = -1;
                page.selectedIndex = -1;
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                visible: page.currentSections.length > 1
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                QQC2.Label {
                    text: "Section:"
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 8
                }
                QQC2.ComboBox {
                    Layout.fillWidth: true
                    model: page.sectionChoices
                    currentIndex: page.selectedSection
                    onActivated: page.moveItemToSection(page.selectedSection, page.selectedIndex, currentValue)
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                QQC2.Label {
                    text: page.l10n.t("prop.fit")
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 8
                }
                QQC2.ComboBox {
                    Layout.fillWidth: true
                    model: page.fitModel
                    textRole: "text"
                    valueRole: "value"
                    currentIndex: page.indexForValue(page.fitModel, page.selectedElement ? page.selectedElement.fit : "keep")
                    onActivated: page.setItemFit(page.selectedSection, page.selectedIndex, currentValue)
                }
            }

            Repeater {
                model: page.inspectorProps
                delegate: ColumnLayout {
                    id: propRow
                    required property var modelData
                    readonly property var propData: modelData
                    Layout.fillWidth: true
                    spacing: 2

                    QQC2.Label {
                        visible: propRow.propData.type !== "bool"
                        text: page.l10n.t(propRow.propData.labelKey)
                        font: Kirigami.Theme.smallFont
                        opacity: 0.8
                    }

                    QQC2.ComboBox {
                        visible: propRow.propData.type === "enum"
                        Layout.fillWidth: true
                        model: page.optionsModel(propRow.propData)
                        textRole: "text"
                        valueRole: "value"
                        currentIndex: page.indexForValue(
                            page.optionsModel(propRow.propData),
                            page.selectedElement && page.selectedElement.props ? page.selectedElement.props[propRow.propData.key] : propRow.propData.default
                        )
                        onActivated: page.setItemProp(page.selectedSection, page.selectedIndex, propRow.propData.key, currentValue)
                    }

                    QQC2.CheckBox {
                        visible: propRow.propData.type === "bool"
                        text: page.l10n.t(propRow.propData.labelKey)
                        checked: page.selectedElement && page.selectedElement.props
                            ? page.selectedElement.props[propRow.propData.key] === true
                            : propRow.propData.default === true
                        onClicked: page.setItemProp(page.selectedSection, page.selectedIndex, propRow.propData.key, checked)
                    }

                    QQC2.TextField {
                        visible: propRow.propData.type === "text"
                        Layout.fillWidth: true
                        text: page.selectedElement && page.selectedElement.props
                            ? (page.selectedElement.props[propRow.propData.key] || "")
                            : ""
                        placeholderText: page.l10n.t("prop.text")
                        onEditingFinished: page.setItemProp(page.selectedSection, page.selectedIndex, propRow.propData.key, text)
                    }
                }
            }
        }
    }
}
