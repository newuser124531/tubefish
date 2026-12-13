import QtQuick 2.0
import Sailfish.Silica 1.0
Item {
    id: mark
    property bool checked: false
    width:Theme.itemSizeSmall*0.65; height:Theme.itemSizeSmall
    Rectangle {
        anchors.centerIn:parent; width:Theme.iconSizeSmall*0.78; height:width; radius:width/2
        color:mark.checked ? Theme.highlightColor : "transparent"
        border.width:Math.max(1,Theme.pixelRatio); border.color:mark.checked ? Theme.highlightColor : Theme.secondaryColor
        TubeNavIcon { anchors.centerIn:parent; visible:mark.checked; kind:"check"; width:parent.width*0.75; ink:Theme.overlayBackgroundColor }
    }
}
