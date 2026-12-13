import QtQuick 2.0

// Geometry/colour inputs only; the host does not implement Sailfish's icon provider.
Image {
    property color color: Theme.primaryColor
    property color highlightColor: Theme.highlightColor
    property bool highlighted: false
}
