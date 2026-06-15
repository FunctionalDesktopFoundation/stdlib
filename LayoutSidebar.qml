import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF


Rectangle {
    id: root

    color: Theme.palette.surface
    clip: true

    implicitHeight: contentColumn.implicitHeight + Theme.spLg * 2


    default property alias content: contentColumn.data

    ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        anchors.margins: Theme.spLg
        spacing: Theme.spSm
    }
}
