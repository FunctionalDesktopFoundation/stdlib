import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF
import stdlib

Item {
    id: root

    property string layout: "mac"
    property bool sidebarVisible: true
    property int sidebarWidth: 260
    property var sidebarComponent: null
    property var viewComponent: null
    property var bottomRailComponent: null
    property bool islandSidebar: false
    property int _sidebarAnimDuration: 200
    readonly property bool isWindows: layout === "windows"
    readonly property bool isMobile: _ready && parent ? parent.width < 500 : false
    property bool _ready: false

    Component.onCompleted: { Qt.callLater(function() { root._ready = true }) }
    property bool _mobileSidebarOpen: false
    property bool _dragging: false
    property real _dragStartY: 0

    signal toggleLayout()
    signal toggleSidebar()

    Shortcut { sequence: "F11"; onActivated: root._toggleLayout() }
    Shortcut { sequence: "Ctrl+B"; onActivated: root._toggleSidebar() }
    Shortcut { sequence: "Ctrl+T"; onActivated: Theme.toggleTheme() }

    function _toggleLayout() { root.toggleLayout() }
    function _toggleSidebar() {
        if (root.isMobile) {
            root._mobileSidebarOpen = !root._mobileSidebarOpen
        } else {
            root.toggleSidebar()
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0
        layoutDirection: root.isWindows ? Qt.RightToLeft : Qt.LeftToRight

        Rectangle {
            id: sidebarArea
            visible: root.sidebarVisible && root.sidebarComponent !== null && !root.isMobile
            Layout.preferredWidth: root.sidebarWidth
            Layout.minimumWidth: 120
            Layout.maximumWidth: 400
            Layout.fillHeight: true
            color: Theme.palette.surface
            clip: true
            radius: root.islandSidebar ? Theme.rWindow : 0

            Behavior on Layout.preferredWidth { NumberAnimation { duration: root._sidebarAnimDuration; easing.type: Easing.OutCubic } }

            Rectangle {
                visible: root.islandSidebar
                anchors.fill: parent
                radius: Theme.rWindow
                color: "transparent"
            }

            MouseArea {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 4; cursorShape: Qt.SizeHorCursor
                onMouseXChanged: {
                    if (pressed) {
                        root.sidebarWidth = Math.max(120, Math.min(400, root.sidebarWidth + mouseX))
                    }
                }
            }

            Loader {
                anchors.fill: parent
                anchors.margins: root.islandSidebar ? Theme.spXs : 0
                sourceComponent: root.sidebarComponent
                active: root.sidebarComponent !== null
            }
        }

        Rectangle {
            id: viewArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.palette.surfaceHigh
            clip: true


            topLeftRadius: root.isMobile ? 0 : (!root.isWindows ? Theme.rWindow : 0)
            bottomLeftRadius: root.isMobile ? Theme.rWindow : (!root.isWindows ? Theme.rWindow : 0)
            topRightRadius: root.isMobile ? 0 : (root.isWindows ? Theme.rWindow : 0)
            bottomRightRadius: root.isMobile ? Theme.rWindow : (root.isWindows ? Theme.rWindow : 0)

            ColumnLayout {
                anchors.fill: parent
                anchors.bottomMargin: root.isMobile ? 28 : 0
                spacing: 0

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Loader {
                        anchors.fill: parent
                        anchors.margins: Theme.spLg
                        sourceComponent: root.viewComponent
                        active: root.viewComponent !== null
                    }

                    DragHandler {
                        id: swipeHandler
                        target: null
                        yAxis { enabled: root.isMobile; minimum: -root.height * 3; maximum: root.height * 3 }
                        onCentroidChanged: {
                            if (active && root.isMobile) {
                                var dy = centroid.position.y
                                if (dy < -50) root._mobileSidebarOpen = true
                                else if (dy > 50) root._mobileSidebarOpen = false
                            }
                        }
                    }
                }

                Loader {
                    Layout.fillWidth: true
                    visible: root.bottomRailComponent !== null
                    sourceComponent: root.bottomRailComponent
                    active: root.bottomRailComponent !== null
                }
            }


            Rectangle {
                id: mobileHandle
                visible: root.isMobile
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 28
                color: Theme.palette.surface
                topLeftRadius: Theme.rWindow
                topRightRadius: Theme.rWindow

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32; height: 3; radius: 1.5
                    color: Theme.palette.textDim
                    opacity: 0.5
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root._mobileSidebarOpen = !root._mobileSidebarOpen
                    }
                    onPressed: {
                        root._dragging = true
                        root._dragStartY = mouseY
                    }
                    onReleased: { root._dragging = false }
                    onPositionChanged: {
                        if (root._dragging && root.isMobile) {
                            var dy = mouseY - root._dragStartY
                            if (dy < -25) {
                                root._mobileSidebarOpen = true
                                root._dragging = false
                            } else if (dy > 25) {
                                root._mobileSidebarOpen = false
                                root._dragging = false
                            }
                        }
                    }
                }
            }
        }
    }


    Rectangle {
        id: mobileOverlay
        anchors.fill: parent
        color: Theme.palette.overlayModal
        visible: root._mobileSidebarOpen || mobileSlide.y < mobileSidebar.height - 1
        opacity: root._mobileSidebarOpen ? 1 : 0
        z: 40
        Behavior on opacity {
            enabled: root._ready
            NumberAnimation { duration: 200 }
        }
        MouseArea { anchors.fill: parent; onClicked: root._mobileSidebarOpen = false }
    }


    Rectangle {
        id: mobileSidebar
        visible: root._mobileSidebarOpen || mobileSlide.y < mobileSidebar.height - 1
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Math.min(parent.height * 0.7, 400)
        color: Theme.palette.surface
        radius: Theme.rWindow
        z: 50
        clip: true


        transform: Translate {
            id: mobileSlide
            y: root._mobileSidebarOpen ? 0 : mobileSidebar.height
            Behavior on y {
                enabled: root._ready
                NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
            }
        }

        Behavior on height {
            enabled: root._ready
            NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
        }


        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top; anchors.topMargin: Theme.spSm
            width: 32; height: 3; radius: 1.5
            color: Theme.palette.textDim
            opacity: 0.5
        }

        Loader {
            anchors.fill: parent
            anchors.margins: Theme.spLg
            anchors.topMargin: Theme.sp3xl
            sourceComponent: root.sidebarComponent
            active: root.sidebarComponent !== null
        }
    }
}
