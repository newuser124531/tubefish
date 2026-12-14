import QtQuick 2.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages

ApplicationWindow {
    id: app
    width: 720; height: 1600
    property bool editorial: false
    property int topSafeInset: 0
    property int bottomSafeInset: 0
    property real textScale: 1
    property real iconScale: 1
    property real densityScale: 1
    property real uiPaddingSmall: Theme.paddingSmall
    property real uiPaddingMedium: Theme.paddingMedium
    property real uiPaddingLarge: Theme.paddingLarge
    property real minimumTouchSize: Theme.itemSizeSmall
    property real iconActionSize: Theme.itemSizeSmall
    property color textInk: Theme.primaryColor
    property color textMuted: Theme.secondaryColor
    property var appliedSearch: null
    property var appliedCollection: null
    property int dismissals: 0
    property real collapsedHeight: 0
    property QtObject backend: QtObject {
        property bool hideShorts: true
        function setCollectionView(key, value) { app.appliedCollection = value }
    }
    function surface(selected) { return Theme.rgba(Theme.primaryColor, selected ? 0.2 : 0.08) }
    function closeSheet() { dismissals++ }
    Pages.TubeSearchFilterSheet {
        id: search
        applied: function(s,d,l,h) { app.appliedSearch = [s,d,l,h] }
    }
    Pages.TubeFilterSheet { id: collection; visible: false }
    function named(item, name) {
        if (item.objectName === name) return item
        for (var i=0;item.children && i<item.children.length;i++) {
            var result=named(item.children[i],name)
            if (result) return result
        }
        return null
    }
    function selectors(item) {
        var result=[]
        function visit(child) {
            if(child.objectName === "filterSelector" || child.objectName === "shortsSelector") result.push(child)
            for(var i=0;child.children && i<child.children.length;i++) visit(child.children[i])
        }
        visit(item)
        return result
    }
    function checkState() {
        var failures=[], rows=selectors(search), shorts=named(search,"shortsSelector")
        if(rows.length!==4 || shorts.visible) failures.push("Shorts row visible with Hide Shorts")
        app.backend.hideShorts=false
        if(!shorts.visible || shorts.height<minimumTouchSize) failures.push("Shorts row missing or collapsed")
        search.sortCode=2; search.dateCode=3; search.lengthCode=1; shorts.chosen("only")
        if(appliedSearch!==null || rows[0].value!=="Upload date" || shorts.value!=="Shorts only") failures.push("Draft selection or label failed")
        named(search,"resetFilters").clicked(null)
        if(search.sortCode || search.dateCode || search.lengthCode || search.shortsMode!=="all" || rows[0].value!=="Relevance" || shorts.value!=="All videos") failures.push("Reset did not update selectors")
        if(appliedSearch!==null) failures.push("Reset submitted a search")
        search.sortCode=2; search.shortsMode="only"
        named(search,"applyFilters").clicked(null)
        if(JSON.stringify(appliedSearch)!==JSON.stringify([2,0,0,"only"])) failures.push("Apply lost search selections")
        app.backend.hideShorts=true
        named(search,"applyFilters").clicked(null)
        if(appliedSearch[3]!=="all") failures.push("Hide Shorts did not override draft")
        appliedSearch=null; search.dismissed()
        if(appliedSearch!==null) failures.push("Dismiss submitted a search")
        collection.key="name"; collection.ascending=true; collection.selectedFilter="audio"
        if(appliedCollection!==null) failures.push("Collection draft saved early")
        named(collection,"resetFilters").clicked(null)
        if(collection.key!=="added" || collection.ascending || collection.selectedFilter!=="") failures.push("Collection reset changed defaults")
        collection.key="name"; collection.ascending=true; collection.selectedFilter="audio"
        named(collection,"applyFilters").clicked(null)
        if(appliedCollection.key!=="name" || !appliedCollection.ascending || appliedCollection.filter!=="audio") failures.push("Collection apply lost selections")
        search.sortCode=0; app.backend.hideShorts=false
        return failures
    }
    function openUploaded() {
        var row=selectors(search)[1]
        collapsedHeight=row.height
        row.clicked(null)
    }
    function checkExpanded() {
        var row=selectors(search)[1]
        return row.menu.height>0 && row.height>collapsedHeight ? [] : ["Selector menu did not expand inline"]
    }
}
