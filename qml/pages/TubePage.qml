import QtQuick 2.0
import Sailfish.Silica 1.0

// The system ambience shows through by default. Honour a saved plain-surface choice.
Page {
    Rectangle {
        anchors.fill: parent
        z: -100
        visible: app.backend.uiCanvas === "editorial"
        color: app.uiCanvas
    }
}
