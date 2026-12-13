import QtQuick 2.0
import Sailfish.Silica 1.0
import "../logic.js" as Logic
TubeSheet {
    id:sheet
    property string collection:"downloads"
    property var initial:({})
    property string key:"added"
    property bool ascending:false
    property string selectedFilter:""
    title:qsTr("Sort and filter")
    onDismissed:app.closeSheet()
    Component.onCompleted:{ var p=Logic.collectionPrefs(initial,collection); key=p.key; ascending=p.ascending; selectedFilter=p.filter; search.text=p.query }
    SectionHeader { text:qsTr("Sort by") }
    TubeButtonGroup {
        x:Theme.horizontalPageMargin; width:parent.width-2*x
        TubeButton { compact:true; text:qsTr("Date added"); emphasized:sheet.key==="added"; onClicked:sheet.key="added" }
        TubeButton { compact:true; text:qsTr("Name"); emphasized:sheet.key==="name"; onClicked:sheet.key="name" }
    }
    TubeButtonGroup {
        x:Theme.horizontalPageMargin; width:parent.width-2*x
        TubeButton { compact:true; text:qsTr("Ascending"); emphasized:sheet.ascending; onClicked:sheet.ascending=true }
        TubeButton { compact:true; text:qsTr("Descending"); emphasized:!sheet.ascending; onClicked:sheet.ascending=false }
    }
    SectionHeader { text:qsTr("Filter") }
    SearchField { id:search; width:parent.width; placeholderText:qsTr("Filter by name"); EnterKey.onClicked:focus=false }
    Repeater {
        model:sheet.collection==="following" ? ["","youtube","peertube","dailymotion","archive"] : sheet.collection==="downloads" ? ["","video","audio"] : sheet.collection==="playlists" ? ["","local","youtube"] : []
        TubeActionRow { x:Theme.horizontalPageMargin; width:parent.width-2*x; flat:true; glyph:sheet.selectedFilter===modelData ? "check" : "filter"; title:modelData==="" ? qsTr("All") : modelData==="video" ? qsTr("Video") : modelData==="audio" ? qsTr("Audio") : modelData==="local" ? qsTr("Local") : Logic.providerName(modelData); onClicked:sheet.selectedFilter=modelData }
    }
    TubeButtonGroup {
        x:Theme.horizontalPageMargin; width:parent.width-2*x
        TubeButton { text:qsTr("Reset"); onClicked:{ var p=Logic.collectionPrefs({},sheet.collection); sheet.key=p.key; sheet.ascending=p.ascending; sheet.selectedFilter=""; search.text="" } }
        TubeButton { emphasized:true; text:qsTr("Apply"); onClicked:{app.backend.setCollectionView(sheet.collection,{key:sheet.key,ascending:sheet.ascending,filter:sheet.selectedFilter,query:search.text});app.closeSheet()} }
    }
}
