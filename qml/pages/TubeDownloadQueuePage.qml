import QtQuick 2.6
import Sailfish.Silica 1.0
import "../logic.js" as Logic
TubePage {
    id: page

    TubeSelection {
        id: bulkSelection
        mode: "jobs"
        available: app.backend.downloadQueue.filter(function(r){return r.state!=="running"}).length
        getRows: function(){return app.backend.downloadQueue.filter(function(r){return r.state!=="running"})}
    }
    TubeSelectionBar {
        id: selectionBar
        selection: bulkSelection
        z: 5
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:app.browseBottom }
    }
    Connections { target:app.backend; onPrivateSessionChanged: if (app.backend.privateSession) bulkSelection.clear() }
    readonly property string tubeSection: "library"
    allowedOrientations: Orientation.All
    SilicaListView {
        id: view; anchors { fill: parent; bottomMargin: app.browseBottom + selectionBar.height }
        model: app.backend.downloadQueue
        header: Column {
            width: view.width; spacing: Theme.paddingMedium
            TubeHeader { selection:bulkSelection; title: qsTr("Download queue") }
            TubeButton { width:Math.min(implicitWidth,parent.width-2*Theme.horizontalPageMargin); anchors.horizontalCenter: parent.horizontalCenter; glyph:app.backend.queuePaused ? "play" : "pause"; text: app.backend.queuePaused ? qsTr("Resume queue") : qsTr("Pause after current")
                onClicked: app.backend.queueAction("", app.backend.queuePaused ? "resume_all" : "pause_all") }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; wrapMode: Text.Wrap; color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall * app.textScale
                text: app.backend.installing || app.backend.ffmpegInstalling ? qsTr("Preparing download tools…") : !app.backend.ready || !app.backend.ffmpegReady ? qsTr("Waiting for playback tools") : qsTr("One download at a time") }
        }
        delegate: ListItem {
            id: job; width: view.width; contentHeight: row.height + 2 * Theme.paddingMedium
            openMenuOnPressAndHold: false
            readonly property real selectionInset: bulkSelection.active ? Theme.itemSizeSmall*0.65 : 0
            onPressAndHold: if (!app.backend.privateSession && modelData.state!=="running") bulkSelection.begin(modelData)
            TubeSelectionMark { z:3; visible:bulkSelection.active && modelData.state!=="running"; checked:bulkSelection.contains(modelData); anchors { left:parent.left; verticalCenter:parent.verticalCenter } }
            menu: ContextMenu {
                MenuItem { text: qsTr("Pause item"); visible: modelData.state === "queued"; onClicked: app.backend.queueAction(modelData.key,"pause") }
                MenuItem { text: qsTr("Retry / resume"); visible: modelData.state === "failed" || modelData.state === "paused" || modelData.state === "interrupted"; onClicked: app.backend.queueAction(modelData.key,"retry") }
                MenuItem { text: qsTr("Remove"); visible: modelData.state !== "running"; onClicked: app.backend.queueAction(modelData.key,"remove") }
            }
            Rectangle { anchors.fill:parent; radius:Theme.paddingMedium; color:Theme.rgba(Theme.highlightColor,bulkSelection.contains(modelData) ? 0.17 : 0); visible:bulkSelection.active }
            TubeIconAction { id: toggle; anchors { right:parent.right; rightMargin:Theme.paddingSmall; verticalCenter:parent.verticalCenter } visible:!bulkSelection.active; width:visible ? Theme.itemSizeSmall : 0; glyph:"more"; label:qsTr("Transfer actions"); showLabel:false; onClicked:job.openMenu() }
            onClicked:if(bulkSelection.active && modelData.state!=="running")bulkSelection.toggle(modelData)
            Column {
                id: row; x: Theme.horizontalPageMargin+job.selectionInset; y: Theme.paddingMedium; width: parent.width-2*x-toggle.width; spacing: Theme.paddingSmall
                Label { width: parent.width; text: modelData.title; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; color: Theme.primaryColor }
                Label { width: parent.width; text: (modelData.kind === "audio" ? qsTr("Audio") : qsTr("Video")) + " · " + ({queued:qsTr("Queued"),running:qsTr("Downloading"),paused:qsTr("Paused"),failed:qsTr("Failed"),interrupted:qsTr("Interrupted")}[modelData.state] || modelData.state); font.pixelSize: Theme.fontSizeSmall * app.textScale; color: Theme.secondaryColor }
                ProgressBar { width: parent.width; visible: modelData.state === "running"; minimumValue:0; maximumValue:100; value: app.backend.queueProgress[modelData.id+":"+modelData.kind] || 0; valueText: Math.round(value) + "%" }
                Label { width: parent.width; visible: !!modelData.error; text: modelData.error || ""; color: Theme.errorColor; wrapMode: Text.Wrap; font.pixelSize: Theme.fontSizeSmall * app.textScale }
                TubeButton { width:Math.min(implicitWidth,parent.width); glyph:modelData.state === "paused" ? "resume" : "retry"; visible: modelData.state === "failed" || modelData.state === "paused" || modelData.state === "interrupted"; text: qsTr("Retry / resume"); onClicked: app.backend.queueAction(modelData.key,"retry") }
            }
        }
        VerticalScrollDecorator {}
    }
}
