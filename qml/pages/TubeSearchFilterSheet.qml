import QtQuick 2.0
import Sailfish.Silica 1.0
TubeSheet {
    id: sheet
    title: qsTr("Search filters")
    property int sortCode: 0
    property int dateCode: 0
    property int lengthCode: 0
    property string shortsMode: "all"
    property var applied: null
    onDismissed: app.closeSheet()
    Repeater {
        model: [
            {title:qsTr("Sort by"), key:"sortCode", choices:[{code:0,name:qsTr("Relevance")},{code:2,name:qsTr("Upload date")},{code:3,name:qsTr("View count")},{code:1,name:qsTr("Rating")}]},
            {title:qsTr("Uploaded"), key:"dateCode", choices:[{code:0,name:qsTr("Any time")},{code:2,name:qsTr("Today")},{code:3,name:qsTr("This week")},{code:4,name:qsTr("This month")},{code:5,name:qsTr("This year")}]},
            {title:qsTr("Length"), key:"lengthCode", choices:[{code:0,name:qsTr("Any")},{code:1,name:qsTr("Under 4 minutes")},{code:3,name:qsTr("4–20 minutes")},{code:2,name:qsTr("Over 20 minutes")}]}
        ]
        TubeFilterSelector {
            property var option:modelData
            label:option.title
            choices:option.choices
            selectedCode:sheet[option.key]
            onChosen:sheet[option.key]=code
        }
    }
    TubeFilterSelector {
        objectName:"shortsSelector"
        visible:!app.backend.hideShorts
        label:qsTr("Show")
        choices:[{code:"all",name:qsTr("All videos")},{code:"only",name:qsTr("Shorts only")}]
        selectedCode:sheet.shortsMode
        onChosen:sheet.shortsMode=code
    }
    Row {
        x:Theme.horizontalPageMargin; width:parent.width-2*x
        spacing:app.uiPaddingSmall
        BackgroundItem {
            objectName:"resetFilters"
            width:(parent.width-parent.spacing)/2; height:apply.height
            Label { anchors.centerIn:parent; text:qsTr("Reset"); color:parent.highlighted ? Theme.highlightColor : app.textInk; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale }
            onClicked:{sheet.sortCode=0;sheet.dateCode=0;sheet.lengthCode=0;sheet.shortsMode="all"}
        }
        TubeButton { id:apply; objectName:"applyFilters"; width:(parent.width-parent.spacing)/2; emphasized:true; text:qsTr("Apply"); onClicked:{var callback=sheet.applied; if(callback)callback(sheet.sortCode,sheet.dateCode,sheet.lengthCode,app.backend.hideShorts ? "all" : sheet.shortsMode); app.closeSheet()} }
    }
}
