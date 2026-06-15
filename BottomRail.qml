import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF

Item {
    id: root

    property var tabs: []
    property int activeIndex: 0
    property string variant: "default"

    signal tabSelected(int index)

    implicitHeight: 52
    implicitWidth: parent ? parent.width : 200

    readonly property real _scale: Theme.responsiveScale(width)

    Rectangle {
        anchors.fill: parent
        color: Theme.palette.surface
        radius: 0

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: Theme.palette.border
            z: 2
        }

        RowLayout {
            id: row
            anchors.fill: parent
            spacing: 0

            Repeater {
                id: repeater
                model: root.tabs
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "transparent"

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0

                        FIcon {
                            icon: modelData.icon || ""
                            pixelSize: (Theme.fsXl + 2) * root._scale
                            color: root.activeIndex === index ? Theme.palette.onSurface : Theme.palette.onSurfaceDim
                            Layout.alignment: Qt.AlignHCenter
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                        Text {
                            text: modelData.label || ""
                            font.family: Theme.fontSans
                            font.pixelSize: Theme.fsXs * root._scale
                            font.weight: root.activeIndex === index ? Theme.fontWeightSubheader : Theme.fontWeightText
                            color: root.activeIndex === index ? Theme.palette.textBright : Theme.palette.textDim
                            Layout.alignment: Qt.AlignHCenter
                            visible: modelData.label !== undefined
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { root.activeIndex = index; root.tabSelected(index) }
                    }

                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label || ""
                }
            }
        }


        Rectangle {
            id: highlight
            height: parent.height
            radius: 0
            color: Theme.palette.surfaceActive
            z: -1

            Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 150 } }

            Component.onCompleted: {
                updatePosition()
            }

            function updatePosition() {
                if (repeater.count > 0 && repeater.itemAt(root.activeIndex)) {
                    var item = repeater.itemAt(root.activeIndex)
                    highlight.x = item.x
                    highlight.width = item.width
                }
            }
        }

        Connections {
            target: root
            function onActiveIndexChanged() {
                highlight.updatePosition()
            }
        }

        Connections {
            target: repeater
            function onCountChanged() {
                Qt.callLater(function() { highlight.updatePosition() })
            }
        }
    }
}
