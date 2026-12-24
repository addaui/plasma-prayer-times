import QtQuick
import org.kde.kirigami as Kirigami

// The surface the panes lie on: a step darker than the window, lit from above.
Rectangle {
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false
    readonly property color base: Kirigami.Theme.backgroundColor
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.tint(base, Qt.alpha(Kirigami.Theme.highlightColor, 0.07)) }
        GradientStop { position: 1; color: Qt.tint(Qt.darker(base, 1.07), Qt.alpha(Kirigami.Theme.highlightColor, 0.16)) }
    }
}
