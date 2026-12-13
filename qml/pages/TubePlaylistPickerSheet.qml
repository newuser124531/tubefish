import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic
TubeSheet {
    id:picker
    title:qsTr("Add to playlist")
    property var videos:[]
    property var savedCallback:null
    property bool working:false
    property bool createNew:false
    property string errorText:""
    readonly property var matching: app.backend.playlists.filter(function(p){return p.kind === "local" && String(p.title || "").toLowerCase().indexOf(search.text.toLowerCase().trim()) >= 0})
    onDismissed:if(!working)app.closeSheet()
    Component.onCompleted:app.backend.loadPlaylists()
    function addItems(id) {
        if(app.backend.privateSession || !id || !videos.length)return
        errorText=""; working=true
        var notify=savedCallback, rows=videos.slice()
        app.backend.bulkLibrary("add_playlist",rows,id,function(result){
            if(!picker)return
            picker.working=false
            if(result && result.ok){if(typeof notify==="function")notify();app.closeSheet()}
            else picker.errorText=qsTr("Couldn’t add these videos. Try again.")
        })
    }
    SearchField { id:search; width:parent.width; placeholderText:qsTr("Find a playlist"); enabled:!picker.working; EnterKey.onClicked:{focus=false;Qt.inputMethod.hide()} }
    TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:picker.createNew ? "close" : "plus"; flat:true; title:picker.createNew ? qsTr("Cancel new playlist") : qsTr("New playlist"); enabled:!picker.working; onClicked:picker.createNew=!picker.createNew }
    TextField { id:name; width:parent.width; visible:picker.createNew; placeholderText:qsTr("Playlist name"); label:qsTr("Name"); enabled:!picker.working }
    TubeButton { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:picker.createNew; emphasized:true; text:qsTr("Create and add"); enabled:!picker.working && name.text.trim().length>0; onClicked:{
        if(app.backend.privateSession)return
        picker.errorText=""; picker.working=true
        app.backend.createPlaylist(name.text.trim(),function(r){if(!picker)return;picker.working=false;if(r && r.id && !app.backend.privateSession)picker.addItems(r.id);else picker.errorText=qsTr("Couldn’t create the playlist. Try again.")})
    } }
    Repeater {
        model:picker.matching
        TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; glyph:"playlists"; title:modelData.title; subtitle:qsTr("%1 videos").arg(modelData.count || 0); flat:true; enabled:!picker.working && !app.backend.privateSession; onClicked:picker.addItems(modelData.id) }
    }
    Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:picker.matching.length===0; text:search.text.trim().length ? qsTr("No matching playlists") : qsTr("Create a playlist to save these videos."); color:app.textMuted; wrapMode:Text.Wrap; font.pixelSize:Theme.fontSizeSmall*app.textScale }
    Label { x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:picker.errorText.length>0; text:picker.errorText; color:Theme.errorColor; wrapMode:Text.Wrap; font.pixelSize:Theme.fontSizeSmall*app.textScale }
    BusyIndicator { anchors.horizontalCenter:parent.horizontalCenter; running:picker.working; visible:running; size:BusyIndicatorSize.Small }
}
