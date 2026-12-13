import QtQuick 2.0
import Sailfish.Silica 1.0
import "../../qml/pages" as Pages
import "../../qml/logic.js" as Logic

Item {
    id: app
    width: 720; height: 1600
    property string activatedDescriptionUrl: ""
    property string iconStyle: "sailfish"
    property string densitySetting: "compact"
    property string textSetting: "medium"
    property string iconSetting: "large"
    readonly property var appearance: Logic.appearanceScales(densitySetting,textSetting,iconSetting)
    readonly property real textScale: appearance.text
    readonly property real iconScale: appearance.icons
    readonly property real densityScale: appearance.density
    readonly property real uiPaddingSmall: Theme.paddingSmall*densityScale
    readonly property real uiPaddingMedium: Theme.paddingMedium*densityScale
    readonly property real uiPaddingLarge: Theme.paddingLarge*densityScale
    readonly property real minimumTouchSize: Theme.itemSizeSmall
    readonly property real smallRowHeight: Math.max(minimumTouchSize,Theme.itemSizeSmall*densityScale)
    readonly property real iconActionSize: Math.max(smallRowHeight,Theme.iconSizeSmall*iconScale+2*uiPaddingSmall)
    readonly property string themeMetrics: Theme.fontFamily+" / "+Theme.fontSizeExtraSmall
    property QtObject backend: QtObject { property bool privateSession:false }
    property color textInk: Theme.primaryColor
    property color textMuted: Theme.secondaryColor
    function surface(selected) { return Theme.rgba(Theme.primaryColor,selected ? 0.20 : 0.08) }
    Rectangle { anchors.fill:parent; color:Theme.darkPrimaryColor }
    Column {
        id: content
        x: Theme.horizontalPageMargin
        width: parent.width-2*x
        spacing: app.uiPaddingMedium
        Pages.TubeFeedHeading { width:parent.width; caption:"Latest from YouTube" }
        Pages.TubeCreatorHeading { width:parent.width; channel:"Saturday Night Live UK"; followed:true }
        Pages.TubeButtonGroup {
            width:parent.width
            Pages.TubeButton { text:"Following"; glyph:"unfollow" }
            Pages.TubeButton { text:"Playlists"; glyph:"playlists" }
        }
        Pages.TubeButtonGroup {
            width:parent.width; preferredColumns:3
            Repeater { model:["Compact","Balanced","Comfortable"]; Pages.TubeButton { text:modelData; compact:true } }
        }
        Pages.TubeButtonGroup {
            width:parent.width; preferredColumns:3
            Repeater { model:["Small","Medium","Large"]; Pages.TubeButton { text:modelData; compact:true } }
        }
        Pages.TubeButtonGroup {
            width:parent.width
            Pages.TubeButton { text:"Silica"; compact:true }
            Pages.TubeButton { text:"TubeFish original"; compact:true }
        }
        Pages.TubeButtonGroup {
            width:parent.width
            Pages.TubeButton { text:"Find channels"; glyph:"search"; compact:true }
            Pages.TubeButton { text:"Import"; glyph:"import"; compact:true }
        }
        Pages.TubeButtonGroup {
            width:parent.width
            Repeater { model:["Relevance","Upload date","View count","Rating","Any time","Today","This week","This month","This year","Under 4 minutes","4–20 minutes","Over 20 minutes","Reset","Apply"]; Pages.TubeButton { text:modelData; compact:true } }
        }
        Pages.TubeButton { text:"YouTube"; glyph:"youtube"; trailingGlyph:"disclosure"; width:Math.min(implicitWidth,parent.width) }
        Pages.TubeButtonGroup {
            width:parent.width; preferredColumns:5; spacing:0
            Repeater {
                model:[{text:"Save",glyph:"watch-later"},{text:"Download",glyph:"download"},{text:"Playlist",glyph:"add-playlist"},{text:"Captions",glyph:"captions"},{text:"More",glyph:"more"}]
                Pages.TubeIconAction { label:modelData.text; glyph:modelData.glyph }
            }
        }
        Pages.TubeButtonGroup {
            width:parent.width
            Repeater {
                model:["Add to playlist","Add to queue","Download videos","Download audio","Mark watched","Mark unwatched"]
                Pages.TubeIconAction { label:modelData; glyph:"download" }
            }
        }

        Grid {
            id: collections
            width:parent.width; spacing:app.uiPaddingMedium
            columns:width>=2*Math.max(downloads.minimumWidth,saved.minimumWidth)+spacing ? 2 : 1
            Pages.TubeCollectionCard { id:downloads; width:(collections.width-(collections.columns-1)*collections.spacing)/collections.columns; title:"Downloads"; subtitle:"1 offline item" }
            Pages.TubeCollectionCard { id:saved; width:(collections.width-(collections.columns-1)*collections.spacing)/collections.columns; title:"Watch later"; subtitle:"3 saved videos" }
        }

        Pages.TubeDescription {
            id: description
            width:parent.width
            expanded:true
            description:"Read https://example.org/page?one=1&two=2 for more."
            onExternalLinkRequested:app.activatedDescriptionUrl=url
        }

    }
    function checkLayout() {
        var failures=[], buttons=0
        if(!(Theme.fontSizeExtraSmall>0) || !(Theme.iconSizeSmall>0) || !Theme.fontFamily.length)failures.push("Theme was not initialized")
        function visit(item) {
            if(item.objectName === "collectionTitle" && (item.truncated || item.contentWidth>item.width+1 || item.lineCount!==1))failures.push("Clipped collection title: "+item.text)
            if(item.groupControl === true) {
                buttons++
                var labels=[]
                for(var i=0;i<item.children.length;i++) {
                    var child=item.children[i]
                    if(child.objectName === "buttonBody")for(var j=0;j<child.children.length;j++)if(child.children[j].objectName === "buttonLabel")labels.push(child.children[j])
                    for(var k=0;k<child.children.length;k++)if(child.children[k].objectName === "actionLabel")labels.push(child.children[k])
                }
                for(var n=0;n<labels.length;n++) {
                    var label=labels[n]
                    if(label.truncated || label.contentWidth>label.width+1)failures.push("Truncated: "+label.text)
                    if(label.text.indexOf(" ")<0 && label.lineCount!==1)failures.push("Split word: "+label.text)
                    if(label.height>item.height+1)failures.push("Short button: "+label.text)
                }
                if(item.x < -1 || item.x+item.width>item.parent.width+1)failures.push("Outside parent: "+(item.text || item.label))
                if(item.height+1<minimumTouchSize)failures.push("Small touch target")
            }
            for(var c=0;c<item.children.length;c++)visit(item.children[c])
        }
        visit(content)
        description.linkActivated("tubefish-description:"+encodeURIComponent("https://example.org/page?one=1&two=2"))
        if(activatedDescriptionUrl!=="https://example.org/page?one=1&two=2")failures.push("Description link activation failed")
        if(buttons<30)failures.push("Missing fixture controls: "+buttons)
        return failures
    }
}
