import QtQuick 2.0
import Sailfish.Silica 1.0
FocusScope {
    id: sheet
    default property alias sheetContent: content.data
    property string title: ""
    property bool originalArtwork: false
    readonly property real keyboardInset: Qt.inputMethod.visible && Qt.inputMethod.keyboardRectangle.height > 0
        ? Math.max(0, height - mapFromItem(null, 0, Qt.inputMethod.keyboardRectangle.y).y) : 0
    signal dismissed()
    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: { event.accepted=true; dismissed() }
    Keys.onBackPressed: { event.accepted=true; dismissed() }
    MouseArea { anchors.fill:parent; onClicked:sheet.dismissed() }
    Rectangle { anchors.fill:parent; color:"#66000000" }
    Rectangle {
        id: panel
        anchors { left:parent.left; right:parent.right; bottom:parent.bottom; bottomMargin:Math.max(sheet.keyboardInset, app.bottomSafeInset) }
        height:Math.min(Math.max(0,sheet.height-Math.max(sheet.keyboardInset, app.bottomSafeInset)-app.topSafeInset)*0.86, header.height+content.height+2*app.uiPaddingMedium)
        radius:app.uiPaddingLarge
        color:app.editorial ? app.uiSurface : Theme.overlayBackgroundColor
        // Block outside taps on panel margins.
        MouseArea { anchors.fill:parent }
        Item {
            id:header; width:parent.width; height:Theme.itemSizeMedium
            Rectangle { anchors { top:parent.top; horizontalCenter:parent.horizontalCenter; topMargin:app.uiPaddingSmall }
 width:Theme.iconSizeMedium; height:Math.max(2,Theme.pixelRatio*2); radius:height/2; color:app.textMuted }
            Label { anchors { left:parent.left; leftMargin:Theme.horizontalPageMargin; right:close.left; verticalCenter:parent.verticalCenter }
 text:sheet.title; elide:Text.ElideRight; font.pixelSize:Theme.fontSizeMedium*app.textScale; font.weight:Font.DemiBold; color:app.textInk; textFormat:Text.PlainText }
            TubeIconAction { id:close; anchors { right:parent.right; rightMargin:app.uiPaddingSmall; verticalCenter:parent.verticalCenter }
 glyph:"close"; originalArtwork:sheet.originalArtwork; label:qsTr("Close"); showLabel:false; onClicked:sheet.dismissed() }
        }
        SilicaFlickable {
            anchors { top:header.bottom; bottom:parent.bottom; left:parent.left; right:parent.right }
            clip:true; contentHeight:content.height+app.uiPaddingMedium
            Column { id:content; width:parent.width; spacing:app.uiPaddingSmall }
            VerticalScrollDecorator {}
        }
    }
}
