import QtQuick 2.0
import Sailfish.Silica 1.0

// Equal cells, with fewer columns when complete labels need more room.
Item {
    id: group
    default property alias controls: grid.data
    property int preferredColumns: 2
    property real spacing: app.uiPaddingSmall
    property int revision: 0
    property bool balanceRows: false
    readonly property int controlCount: {
        var changed=revision, count=0
        for(var i=0;i<grid.children.length;i++)if(grid.children[i].groupControl === true)count++
        return count
    }
    readonly property real minimumCellWidth: {
        var changed=revision, result=app.minimumTouchSize
        for(var i=0;i<grid.children.length;i++) {
            var child=grid.children[i]
            if(child.groupControl === true)result=Math.max(result,child.implicitWidth)
        }
        return result
    }
    readonly property int columns: {
        var fit=Math.max(1,Math.min(preferredColumns,Math.floor((width+spacing)/(minimumCellWidth+spacing))))
        return balanceRows && controlCount>fit ? Math.ceil(controlCount/Math.ceil(controlCount/fit)) : fit
    }
    readonly property real cellWidth: Math.max(1,(width-(columns-1)*spacing)/columns)
    readonly property real cellHeight: {
        var changed=revision, result=app.minimumTouchSize
        for(var i=0;i<grid.children.length;i++) {
            var child=grid.children[i]
            if(child.groupControl === true)result=Math.max(result,child.implicitHeight)
        }
        return result
    }
    height: grid.height
    Grid {
        id: grid
        readonly property bool buttonGroup: true
        readonly property real cellWidth: group.cellWidth
        readonly property real cellHeight: group.cellHeight
        width: parent.width
        columns: group.columns
        spacing: group.spacing
        onChildrenChanged: group.revision++
    }
}
