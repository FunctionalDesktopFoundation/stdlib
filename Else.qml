import QtQuick

Item {
    id: root
    default property alias content: contentArea.data
    Item { id: contentArea; anchors.fill: parent; clip: true }
}
