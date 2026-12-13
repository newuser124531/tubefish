import QtQuick 2.0
import Sailfish.Silica 1.0
BackgroundItem {
    id: control
    property string text: ""
    property string description: ""
    property bool checked: false
    width: parent ? parent.width : 0
    height: Math.max(app.minimumTouchSize, Theme.itemSizeMedium*app.densityScale, words.height + 2*app.uiPaddingMedium, track.height + 2*app.uiPaddingSmall)
    Accessible.name: text
    Accessible.role: Accessible.CheckBox
    Accessible.checked: checked
    opacity: enabled ? 1 : 0.48
    Rectangle {
        anchors { left:parent.left; right:parent.right; top:parent.top; bottom:parent.bottom; leftMargin:Theme.horizontalPageMargin; rightMargin:Theme.horizontalPageMargin; topMargin:app.uiPaddingSmall/3; bottomMargin:app.uiPaddingSmall/3 }
        radius:app.uiPaddingMedium; color:app.surface(control.highlighted)
    }
    Rectangle {
        id:track
        anchors { right:parent.right; rightMargin:Theme.horizontalPageMargin+app.uiPaddingMedium; verticalCenter:parent.verticalCenter }
        width:Theme.iconSizeMedium*1.18*app.iconScale; height:Theme.iconSizeSmall*0.82*app.iconScale; radius:height/2
        color:control.checked ? Theme.highlightColor : (app.editorial ? app.uiSurfaceRaised : Theme.rgba(Theme.primaryColor,0.25))
        border.width:Math.max(1,Theme.pixelRatio); border.color:control.checked ? Theme.highlightColor : app.textMuted
        Rectangle {
            width:parent.height-2*Math.max(2,Theme.pixelRatio*2); height:width; radius:width/2
            y:(parent.height-height)/2; x:control.checked ? parent.width-width-y : y
            color:control.checked ? (app.uiDark ? Theme.darkPrimaryColor : Theme.lightPrimaryColor) : app.textMuted
            Behavior on x { NumberAnimation { duration:120 } }
        }
    }
    Column {
        id:words
        anchors { left:parent.left; leftMargin:Theme.horizontalPageMargin+app.uiPaddingMedium; right:track.left; rightMargin:app.uiPaddingMedium; verticalCenter:parent.verticalCenter }
        spacing:app.uiPaddingSmall/2
        Label { width:parent.width; text:control.text; wrapMode:Text.Wrap; color:control.highlighted ? Theme.highlightColor : app.textInk; font.pixelSize:Theme.fontSizeSmall*app.textScale; font.weight:Font.Medium }
        Label { width:parent.width; text:control.description; visible:text.length>0; wrapMode:Text.Wrap; color:control.highlighted ? Theme.secondaryHighlightColor : app.textMuted; font.pixelSize:Theme.fontSizeExtraSmall*app.textScale }
    }
}
