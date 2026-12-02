import QtQuick
import "../config"

Text {
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
    color: Tokens.fg
    font.family: Tokens.body
    font.pixelSize: 14
    elide: Text.ElideRight
}
