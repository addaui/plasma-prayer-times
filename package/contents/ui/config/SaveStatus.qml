import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Says whether the page shows what the widget uses, or a change not applied yet.
RowLayout {
    id: root
    property QtObject language
    property bool changed: false
    spacing: Kirigami.Units.smallSpacing

    Kirigami.Icon {
        Layout.preferredWidth: Kirigami.Units.iconSizes.small
        Layout.preferredHeight: Kirigami.Units.iconSizes.small
        source: root.changed ? "document-edit-symbolic" : "checkmark-symbolic"
        color: label.color
        isMask: true
    }
    QQC2.Label {
        id: label
        text: root.changed ? root.language.tr("Not applied yet") : root.language.tr("Saved")
        color: root.changed ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.positiveTextColor
        HoverHandler { id: hover }
        QQC2.ToolTip.visible: hover.hovered
        QQC2.ToolTip.text: root.changed
            ? root.language.tr("You are looking at a change. Press Apply to use it in the widget.")
            : root.language.tr("These settings are what the widget uses now.")
    }
}
