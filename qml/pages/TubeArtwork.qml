import QtQuick 2.0
import Sailfish.Silica 1.0

// Ordinary image nodes avoid per-thumbnail offscreen surfaces on the device GPU.
// A small inset keeps the image inside the rounded backing without a shader mask.
Rectangle {
    id: artwork
    property string source: ""
    property string glyph: "play"
    property real cornerRadius: Theme.paddingSmall
    readonly property bool ready: image.status === Image.Ready
    color: app.surface(false)
    radius: Math.max(0, Math.min(cornerRadius, width / 2, height / 2))
    clip: true
    TubeNavIcon {
        anchors.centerIn: parent
        kind: artwork.glyph
        width: Math.min(Theme.iconSizeMedium * app.iconScale, artwork.width * 0.45)
        opacity: 0.55
        visible: !artwork.ready
    }
    Image {
        id: image
        objectName: "artworkImage"
        anchors.fill: parent
        anchors.margins: Math.min(Math.floor(Math.min(artwork.width, artwork.height) / 2),
                                 Math.ceil(artwork.radius * 0.30))
        source: artwork.source
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(Math.max(1, Math.min(512, Math.ceil(width))),
                            Math.max(1, Math.min(512, Math.ceil(height))))
    }
}
