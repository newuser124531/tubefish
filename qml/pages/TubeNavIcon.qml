import QtQuick 2.0
import Sailfish.Silica 1.0

// Raster assets survive the Qt 5.6 scene-graph reset without relying on Canvas repaint.
Image {
    property string kind: "home"
    property color ink: Theme.primaryColor
    width: Theme.iconSizeSmall * app.iconScale
    height: width
    source: Qt.resolvedUrl("tube-icons/" + kind + ((0.299*ink.r+0.587*ink.g+0.114*ink.b) > 0.45 ? "-light.png" : "-dark.png"))
    fillMode: Image.PreserveAspectFit
    smooth: true
}
