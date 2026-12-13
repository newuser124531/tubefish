import QtQuick 2.0
import Sailfish.Silica 1.0

// All ordinary pages use the same ambience-derived, opaque editorial canvas.
Page {
    Rectangle {
        anchors.fill: parent
        z: -100
        visible: app.backend.uiCanvas === "editorial"
        color: app.uiCanvas
    }
}
