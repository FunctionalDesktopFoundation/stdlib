import QtQuick

Item {
    id: root
    property bool condition: false
    default property alias content: contentArea.data
    Item { id: contentArea; anchors.fill: parent; clip: true }
}
