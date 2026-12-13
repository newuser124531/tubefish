import QtQuick 2.0
Item {
    property real minimumValue: 0
    property real maximumValue: 1
    property real value: 0
    property real leftMargin: 0
    property real rightMargin: 0
    property bool handleVisible: true
    property bool down: false
    signal released()
    height: 64
}
