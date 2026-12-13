import QtQuick 2.0

// Move the existing render items between page, mini-player and cover. Their logical
// owner and media source stay unchanged; only the visible presentation changes.
QtObject {
    id: presentation
    property Item gstItem
    property Item mediaItem
    property Item ownerSurface
    property Item coverSurface
    property bool foreground: true
    property bool coverVisible: false
    property bool hasPlayback: false
    property bool hasVideo: false
    property bool usingGst: true
    readonly property bool coverActive: !foreground && coverVisible && hasPlayback && hasVideo && coverSurface !== null
    readonly property Item targetSurface: coverActive ? coverSurface : ownerSurface
    readonly property bool decoderWanted: hasPlayback && hasVideo && (foreground || coverActive)

    function place(item, surface, show) {
        if (!item || !surface) return
        if (item.parent !== surface) {
            item.anchors.fill = undefined
            item.parent = surface
            item.anchors.fill = surface
        }
        item.visible = show
    }
    function refresh() {
        if (!gstItem || !mediaItem || !targetSurface || !freeze || !repaint) return
        place(gstItem,targetSurface,hasVideo && usingGst)
        place(mediaItem,targetSurface,hasVideo && !usingGst)
        if (usingGst && decoderWanted) {
            freeze.stop()
            gstItem.setVideoActive(true)
            repaint.restart()
        } else if (usingGst && hasPlayback) freeze.restart()
        else freeze.stop()
    }
    onTargetSurfaceChanged: refresh()
    onDecoderWantedChanged: refresh()
    onUsingGstChanged: refresh()
    onHasVideoChanged: refresh()
    Component.onCompleted: refresh()
    property Timer freeze: Timer {
        interval:800
        onTriggered: if(presentation.gstItem && presentation.usingGst && presentation.hasPlayback && !presentation.decoderWanted) presentation.gstItem.setVideoActive(false)
    }
    property Timer repaint: Timer {
        interval:250
        onTriggered: if(presentation.gstItem && presentation.usingGst && presentation.decoderWanted) presentation.gstItem.requestRepaint()
    }
}
