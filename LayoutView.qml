import QtQuick
import QtQuick.Controls
import FDF

Rectangle {
    id: root

    property alias contentItem: contentArea.data
    default property alias content: contentArea.data

    property bool isWindows: false

    color: Theme.palette.surface
    clip: true
    topLeftRadius: root.isWindows ? 0 : Theme.rWindow
    bottomLeftRadius: root.isWindows ? 0 : Theme.rWindow
    topRightRadius: root.isWindows ? Theme.rWindow : 0
    bottomRightRadius: root.isWindows ? Theme.rWindow : 0

    Item {
        id: contentArea
        anchors.fill: parent
        clip: true
    }
}
