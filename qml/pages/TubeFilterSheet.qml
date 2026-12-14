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
    TubeFilterSelector {
        label:qsTr("Sort by")
        choices:[{code:"added",name:qsTr("Date added")},{code:"name",name:qsTr("Name")}]
        selectedCode:sheet.key
        onChosen:sheet.key=code
    }
    TubeFilterSelector {
        label:qsTr("Order")
        choices:[{code:false,name:qsTr("Descending")},{code:true,name:qsTr("Ascending")}]
        selectedCode:sheet.ascending
        onChosen:sheet.ascending=code
    }
    SearchField { id:search; width:parent.width; placeholderText:qsTr("Filter by name"); EnterKey.onClicked:focus=false }
    TubeFilterSelector {
        label:sheet.collection==="following" ? qsTr("Source") : qsTr("Type")
        choices:{
            var keys=sheet.collection==="following" ? ["","youtube","peertube","dailymotion","archive"] : sheet.collection==="downloads" ? ["","video","audio"] : sheet.collection==="playlists" ? ["","local","youtube"] : []
            return keys.map(function(key){return {code:key,name:key==="" ? qsTr("All") : key==="video" ? qsTr("Video") : key==="audio" ? qsTr("Audio") : key==="local" ? qsTr("Local") : Logic.providerName(key)}})
        }
        visible:choices.length>0
        selectedCode:sheet.selectedFilter
        onChosen:sheet.selectedFilter=code
    }
    Row {
        x:Theme.horizontalPageMargin; width:parent.width-2*x
        spacing:app.uiPaddingSmall
        BackgroundItem {
            objectName:"resetFilters"
            width:(parent.width-parent.spacing)/2; height:apply.height
            Label { anchors.centerIn:parent; text:qsTr("Reset"); color:parent.highlighted ? Theme.highlightColor : app.textInk; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale }
            onClicked:{var p=Logic.collectionPrefs({},sheet.collection); sheet.key=p.key; sheet.ascending=p.ascending; sheet.selectedFilter=""; search.text=""}
        }
        TubeButton { id:apply; objectName:"applyFilters"; width:(parent.width-parent.spacing)/2; emphasized:true; text:qsTr("Apply"); onClicked:{app.backend.setCollectionView(sheet.collection,{key:sheet.key,ascending:sheet.ascending,filter:sheet.selectedFilter,query:search.text});app.closeSheet()} }
    }
}
