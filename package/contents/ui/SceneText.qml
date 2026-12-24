import QtQuick

// Text in the widget's text face, sized in design units by its scene.
Text {
    property Item scene
    property real size: 18
    font.family: scene && scene.tokens ? scene.tokens.fontFamily : ""
    font.pixelSize: scene ? scene.px(size) : size
    horizontalAlignment: Text.AlignLeft // mirrored for RTL by the scene
    textFormat: Text.PlainText
    wrapMode: Text.NoWrap
}
