import QtQuick 2.0
import Sailfish.Silica 1.0
TubeSheet {
    id: sheet
    title: qsTr("Search filters")
    property int sortCode: 0
    property int dateCode: 0
    property int lengthCode: 0
    property var applied: null
    onDismissed: app.closeSheet()
    Repeater {
        model: [
            {title:qsTr("Sort by"), key:"sortCode", choices:[{code:0,name:qsTr("Relevance")},{code:2,name:qsTr("Upload date")},{code:3,name:qsTr("View count")},{code:1,name:qsTr("Rating")}]},
            {title:qsTr("Uploaded"), key:"dateCode", choices:[{code:0,name:qsTr("Any time")},{code:2,name:qsTr("Today")},{code:3,name:qsTr("This week")},{code:4,name:qsTr("This month")},{code:5,name:qsTr("This year")}]},
            {title:qsTr("Length"), key:"lengthCode", choices:[{code:0,name:qsTr("Any")},{code:1,name:qsTr("Under 4 minutes")},{code:3,name:qsTr("4–20 minutes")},{code:2,name:qsTr("Over 20 minutes")}]}
        ]
        Column {
            id: group
            width:parent.width; spacing:Theme.paddingSmall
            property var option:modelData
            Label { x:Theme.horizontalPageMargin; text:group.option.title; color:app.textInk; font.weight:Font.Medium; font.pixelSize:Theme.fontSizeSmall * app.textScale }
            Flow {
                x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall
                Repeater {
                    model:group.option.choices
                    TubeButton {
                        width:(parent.width-parent.spacing)/2; compact:true; text:modelData.name
                        emphasized:sheet[group.option.key]===modelData.code
                        onClicked:sheet[group.option.key]=modelData.code
                    }
                }
            }
        }
    }
    Row {
        x:Theme.horizontalPageMargin; width:parent.width-2*x; spacing:Theme.paddingSmall
        TubeButton { width:(parent.width-parent.spacing)/2; text:qsTr("Reset"); onClicked:{sheet.sortCode=0;sheet.dateCode=0;sheet.lengthCode=0} }
        TubeButton { width:(parent.width-parent.spacing)/2; emphasized:true; text:qsTr("Apply"); onClicked:{var callback=sheet.applied; if(callback)callback(sheet.sortCode,sheet.dateCode,sheet.lengthCode); app.closeSheet()} }
    }
}
