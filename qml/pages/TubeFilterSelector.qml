import QtQuick 2.0
import Sailfish.Silica 1.0

ComboBox {
    id: selector
    objectName: "filterSelector"
    width: parent.width
    property var choices: []
    property var selectedCode: 0
    signal chosen(var code)

    function selectionIndex() {
        for (var i = 0; i < choices.length; i++)
            if (choices[i].code === selectedCode) return i
        return 0
    }
    currentIndex: selectionIndex()
    // Native menu selection updates currentIndex; keep later Reset changes in sync.
    onSelectedCodeChanged: currentIndex = selectionIndex()
    onChoicesChanged: currentIndex = selectionIndex()
    menu: ContextMenu {
        Repeater {
            model: selector.choices
            MenuItem {
                objectName: "filterChoice"
                text: modelData.name
                onClicked: selector.chosen(modelData.code)
            }
        }
    }
}
