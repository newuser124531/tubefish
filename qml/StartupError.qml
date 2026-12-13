import QtQuick 2.0

Rectangle {
    color: "#202124"
    Text {
        anchors.centerIn: parent
        width: parent.width * 0.84
        text: qsTr("TubeFish could not start.\n\nClose the app and check for an update in Harpoon.")
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        color: "white"
        font.pixelSize: Math.max(16, Math.min(parent.width, parent.height) * 0.052)
    }
}
