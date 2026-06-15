import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF

Item {
    id: root

    property var tabs: []
    property string activeTab: ""
    property alias currentTab: root.activeTab
    property color bgColor: Theme.palette.surface
    property color highlightColor: Theme.palette.accentContainer
    property color textColor: Theme.palette.textDim
    property color activeTextColor: Theme.palette.onSurface

    signal tabSelected(string tabId, int index)

    implicitHeight: 52

    readonly property real _scale: Theme.responsiveScale(width)

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
        radius: 0

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.palette.border
            z: 2
        }

        RowLayout {
            id: row
            anchors.fill: parent
            anchors.leftMargin: Theme.spSm
            anchors.rightMargin: Theme.spSm
            spacing: Theme.spSm
            z: 1

            Repeater {
                id: repeater
                model: root.tabs

                delegate: Item {
                    id: tabDelegate
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitHeight: row.height
                    z: 1

                    readonly property string tabId: modelData.id || modelData.route || modelData.label || ""
                    readonly property bool isActive: tabId === root.activeTab

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0

                        FIcon {
                            icon: modelData.icon || ""
                            pixelSize: Theme.fsXl * root._scale
                            color: tabDelegate.isActive ? root.activeTextColor : root.textColor
                            Layout.alignment: Qt.AlignHCenter
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }

                        Text {
                            text: modelData.label || ""
                            font.family: Theme.fontSans
                            font.pixelSize: Theme.fsXs * root._scale
                            font.weight: tabDelegate.isActive ? Theme.fontWeightSubheader : Theme.fontWeightText
                            color: tabDelegate.isActive ? root.activeTextColor : root.textColor
                            Layout.alignment: Qt.AlignHCenter
                            visible: modelData.label !== undefined
                            Behavior on color { ColorAnimation { duration: 150 } }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.activeTab = tabDelegate.tabId
                            root.tabSelected(tabDelegate.tabId, index)
                        }
                    }

                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label || ""
                }
            }
        }

        Rectangle {
            id: pill
            height: parent.height
            radius: 0
            color: root.highlightColor
            visible: root.activeTab !== "" && root.tabs.length > 0 && pill.targetWidth > 0
            z: 0

            property real targetX: 0
            property real targetWidth: 0

            x: targetX
            width: targetWidth

            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 120 } }

            function trackActive() {
                if (row.width <= 0 || row.height <= 0) {
                    Qt.callLater(function() { pill.trackActive() })
                    return
                }
                for (var i = 0; i < root.tabs.length && i < repeater.count; i++) {
                    var it = repeater.itemAt(i)
                    if (!it) continue
                    var tabId = root.tabs[i].id || root.tabs[i].route || root.tabs[i].label || ""
                    if (tabId === root.activeTab) {
                        var pos = it.mapToItem(pill.parent, 0, 0)
                        pill.targetX = pos.x
                        pill.targetWidth = it.width
                        pill.opacity = 1
                        if (!it.isActive) root.activeTab = tabId
                        return
                    }
                }
                pill.opacity = 0
            }
        }

        Connections {
            target: root
            function onActiveTabChanged() { pill.trackActive() }
        }

        Connections {
            target: row
            function onWidthChanged() { Qt.callLater(function() { pill.trackActive() }) }
            function onHeightChanged() { Qt.callLater(function() { pill.trackActive() }) }
        }

        Connections {
            target: repeater
            function onCountChanged() { Qt.callLater(function() { pill.trackActive() }) }
        }

        Component.onCompleted: Qt.callLater(function() { pill.trackActive() })
    }
}
