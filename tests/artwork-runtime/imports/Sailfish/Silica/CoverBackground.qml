import QtQuick 2.0
Item {
    id:cover
    property int status:Cover.Inactive
    property bool transparent:true
    readonly property Item coverActionArea:Item { parent:cover; width:cover.width; height:64; y:cover.height-height }
}
