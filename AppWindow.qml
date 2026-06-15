import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import FDF
import stdlib

Window {
    id: root

    property string appTitle: "App"
    property string appIcon: ""
    property bool frameless: true
    property bool showTrafficLights: true
    property bool showTitleBar: true
    property bool minimizeEnabled: true
    property bool zoomEnabled: true
    property int defaultWidth: 600
    property int defaultHeight: 480
    property int minWidth_: 320
    property int minHeight_: 240
    property bool closeOnEscape: true

    property string layout: "mac"

    property bool sidebarVisible: true
    property int sidebarWidth: 260
    property var sidebarComponent: null
    property var sidebarData: []

    property alias titleBarHeight: titleBar.implicitHeight
    property alias titleBar: titleBar
    property var pages: []
    property int currentPage: 0

    readonly property var _currentPageObj: root.currentPage >= 0 && root.currentPage < root.pages.length ? root.pages[root.currentPage] : ({})
    property var _currRightPane: _currentPageObj.rightPane || null
    property var _currBottomPane: _currentPageObj.bottomPane || null
    property int rightPaneWidth: _currentPageObj.rightPaneWidth || 200
    property int bottomPaneHeight: _currentPageObj.bottomPaneHeight || 160

    property real _rightPaneAnimW: 0

    signal closeRequested()
    signal minimizeRequested()
    signal zoomRequested()

    default property alias content: contentArea.data

    readonly property bool isWindows: root.layout === "windows"

    flags: frameless ? (Qt.FramelessWindowHint | Qt.Window | Qt.WindowStaysOnTopHint) : Qt.Window
    width: defaultWidth
    height: defaultHeight
    minimumWidth: minWidth_
    minimumHeight: minHeight_
    color: "transparent"
    visible: false

    Shortcut { sequence: "Escape"; enabled: closeOnEscape; onActivated: root.closeWindow() }
    Shortcut { sequence: "F11"; onActivated: root.toggleLayout() }
    Shortcut { sequence: "Ctrl+B"; onActivated: root.toggleSidebar() }
    Shortcut { sequence: "Ctrl+T"; onActivated: Theme.toggleTheme() }
    Shortcut { sequence: "Ctrl++"; onActivated: root.zoomIn() }
    Shortcut { sequence: "Ctrl+="; onActivated: root.zoomIn() }
    Shortcut { sequence: "Ctrl+-"; onActivated: root.zoomOut() }
    Shortcut { sequence: "Ctrl+0"; onActivated: root.zoomReset() }

    property bool _closing: false
    function closeWindow() {
        if (_closing) return
        _closing = true
        closeRequested()
        closeAnim.start()
    }

    function show() { root.visible = true }
    function hide_() { root.visible = false }
    function toggle() { root.visible = !root.visible }

    property real _zoom: 1.0
    property real _zoomMin: 0.5
    property real _zoomMax: 2.0
    property real _zoomStep: 0.1

    function zoomIn() {
        root._zoom = Math.min(root._zoomMax, root._zoom + root._zoomStep)
        root._applyZoom()
    }
    function zoomOut() {
        root._zoom = Math.max(root._zoomMin, root._zoom - root._zoomStep)
        root._applyZoom()
    }
    function zoomReset() {
        root._zoom = 1.0
        root._applyZoom()
    }
    function _applyZoom() {
        Theme.fontScale = root._zoom
        Theme.spacingScale = root._zoom
        Theme.cornerScale = root._zoom
    }

    function toggleLayout() {
        root.layout = root.isWindows ? "mac" : "windows"
    }

    function toggleSidebar() {
        root.sidebarVisible = !root.sidebarVisible
    }

    function centerOnScreen() {
        root.x = (Screen.desktopAvailableWidth - root.width) / 2
        root.y = (Screen.desktopAvailableHeight - root.height) / 2
    }

    NumberAnimation {
        id: closeAnim
        target: contentContainer
        property: "opacity"
        to: 0
        duration: 140
        onFinished: Qt.quit()
    }

    readonly property bool _mobile: root.width < 600
    property bool _wasMobile: false
    property bool _ready: false
    property real _lastMouseX: 0

    function _handleResize() {
        if (!root._ready) return

        var nowMobile = root._mobile
        var wasMobile = root._wasMobile
        var wasOpen = mobileDrawer.visible && mobileDrawer.opened

        if (nowMobile === wasMobile) {
            Hooks.runResizeHooks(root.width, root.height)
            return
        }

        if (wasOpen) {
            mobileDrawer.close()
        }

        root.sidebarVisible = nowMobile ? false : true

        root._wasMobile = nowMobile
        Hooks.runMobileHooks(nowMobile)
        Hooks.runResizeHooks(root.width, root.height)
    }

    function _updateSidebarWidth(delta) {
        root.sidebarWidth = Math.max(120, Math.min(400, root.sidebarWidth + delta))
    }

    onWidthChanged: root._handleResize()
    onHeightChanged: Hooks.runResizeHooks(root.width, root.height)

    Rectangle {
        id: contentContainer
        anchors.fill: parent
        radius: Theme.rWindow
        topLeftRadius: root.sidebarVisible && !root.isWindows ? 0 : Theme.rWindow
        topRightRadius: root.sidebarVisible && root.isWindows ? 0 : Theme.rWindow
        bottomLeftRadius: root.sidebarVisible && !root.isWindows ? 0 : Theme.rWindow
        bottomRightRadius: root.sidebarVisible && root.isWindows ? 0 : Theme.rWindow
        color: Theme.palette.surface
        clip: true

        Behavior on opacity { NumberAnimation { duration: 120 } }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

                Rectangle {
                    id: titleBar
                    Layout.fillWidth: true
                    implicitHeight: showTitleBar ? Math.round(Theme.spacingScale * 36) : 0
                    color: "transparent"
                    visible: showTitleBar

                    Component { id: textIconComp; Text {
                        text: root.appIcon
                        font.pixelSize: Theme.fsLg
                        font.family: Theme.fontMono
                        color: Theme.palette.textBright
                    } }

                    Component { id: imageIconComp; Image {
                        source: root.appIcon
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        width: 20; height: 20
                    } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: root._mobile ? 0 : Theme.spLg
                        anchors.rightMargin: Theme.spLg
                        spacing: Theme.spMd
                        layoutDirection: root.isWindows ? Qt.RightToLeft : Qt.LeftToRight

                        Loader {
                            source: showTrafficLights && !root._mobile ? Qt.resolvedUrl("../FDF/TrafficLights.qml") : ""
                            active: showTrafficLights && !root._mobile
                            visible: active
                            onLoaded: {
                                item.showMinimize = root.minimizeEnabled
                                item.showZoom = root.zoomEnabled
                                item.targetWindow = root
                                item.closeClicked.connect(root.closeWindow)
                                item.minimizeClicked.connect(root.minimizeRequested)
                                item.zoomClicked.connect(root.zoomRequested)
                            }
                        }

                        FIcon {
                            visible: root._mobile
                            icon: "\uf0c9"
                            pixelSize: Theme.fsLg
                            color: Theme.palette.textBright
                            Layout.alignment: Qt.AlignVCenter
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -8
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.toggleSidebar()
                            }
                        }

                        Loader {
                            active: root.appIcon !== ""
                            sourceComponent: (root.appIcon.indexOf("://") > -1 || root.appIcon.indexOf("/") > -1 || root.appIcon.indexOf(".") > -1) ? imageIconComp : textIconComp
                            Layout.alignment: Qt.AlignVCenter
                            Layout.preferredWidth: item ? (item.implicitWidth || item.width || 20) : 0
                            Layout.preferredHeight: item ? (item.implicitHeight || item.height || 20) : 0
                        }

                        Text {
                            text: appTitle
                            font.pixelSize: Theme.fsMd
                            font.family: Theme.fontSans
                            font.weight: Theme.fontWeightHeader
                            color: Theme.palette.textBright
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            horizontalAlignment: root.isWindows ? Text.AlignHCenter : Text.AlignLeft
                        }

                        Item { Layout.fillWidth: !root.isWindows }
                    }

                    DragHandler {
                        enabled: showTitleBar
                        target: null
                        onActiveChanged: { if (active) root.startSystemMove() }
                    }
                }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0
                layoutDirection: root.isWindows ? Qt.RightToLeft : Qt.LeftToRight

                Rectangle {
                    id: sidebarArea
                    visible: !root._mobile && root.sidebarVisible && root.sidebarComponent
                    Layout.preferredWidth: root.sidebarWidth
                    Layout.fillHeight: true
                    color: Theme.palette.surface

                    Loader {
                        anchors.fill: parent
                        sourceComponent: root.sidebarComponent
                        active: root.sidebarComponent !== null
                    }

                    MouseArea {
                        id: resizeHandle
                        anchors {
                            left: root.isWindows ? parent.left : parent.right
                            top: parent.top; bottom: parent.bottom
                        }
                        width: 4
                        cursorShape: Qt.SizeHorCursor
                        onMouseXChanged: {
                            if (pressed) {
                                var delta = root.isWindows ? -mouseX : mouseX
                                root.sidebarWidth = Math.max(120, Math.min(400, root.sidebarWidth + delta))
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        Item {
                            id: contentArea
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: false
                        }

                        Rectangle {
                            id: rightPaneWrap
                            Layout.preferredWidth: root._rightPaneAnimW
                            Layout.fillHeight: true
                            radius: Theme.rWindow
                            color: Theme.palette.surfaceHigh
                            clip: true
                            opacity: root._currRightPane !== null ? 1.0 : 0.0
                            Behavior on opacity { NumberAnimation { duration: Theme.animNorm; easing.type: Easing.OutCubic } }

                            Loader {
                                id: rightPaneLoader
                                anchors.fill: parent
                                anchors.margins: Theme.spLg
                                sourceComponent: root._currRightPane
                                active: root._currRightPane !== null
                            }
                        }
                    }

                }
            }

            Rectangle {
                id: bottomPaneWrap
                Layout.fillWidth: true
                Layout.preferredHeight: root._currBottomPane !== null ? root.bottomPaneHeight : 0
                radius: Theme.rWindow
                color: Theme.palette.surfaceHigh
                clip: true
                opacity: root._currBottomPane !== null ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animNorm; easing.type: Easing.OutCubic } }

                Loader {
                    id: bottomPaneLoader
                    anchors.fill: parent
                    anchors.margins: Theme.spLg
                    sourceComponent: root._currBottomPane
                    active: root._currBottomPane !== null
                }
            }

            NumberAnimation {
                id: rightPaneAnimW
                target: root; property: "_rightPaneAnimW"
                to: root._currRightPane !== null ? root.rightPaneWidth : 0
                duration: Theme.animNorm; easing.type: Easing.OutCubic
            }
        }
    }

    Connections {
        target: root
        function onCurrentPageChanged() {
            rightPaneAnimW.restart()
        }
    }

    Item {
        anchors.fill: parent
        z: 50

        MouseArea {
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            height: 4
            cursorShape: Qt.SizeVerCursor
            onMouseXChanged: {}
            onMouseYChanged: {}
            onPressed: { root.startSystemResize(Qt.TopEdge) }
        }
        MouseArea {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: 4
            cursorShape: Qt.SizeVerCursor
            onPressed: { root.startSystemResize(Qt.BottomEdge) }
        }
        MouseArea {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            width: 4
            cursorShape: Qt.SizeHorCursor
            onPressed: { root.startSystemResize(Qt.LeftEdge) }
        }
        MouseArea {
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
            width: 4
            cursorShape: Qt.SizeHorCursor
            onPressed: { root.startSystemResize(Qt.RightEdge) }
        }
        MouseArea {
            anchors.top: parent.top; anchors.left: parent.left
            width: 10; height: 10
            cursorShape: Qt.SizeFDiagCursor
            onPressed: { root.startSystemResize(Qt.TopLeftCorner) }
        }
        MouseArea {
            anchors.top: parent.top; anchors.right: parent.right
            width: 10; height: 10
            cursorShape: Qt.SizeBDiagCursor
            onPressed: { root.startSystemResize(Qt.TopRightCorner) }
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.left: parent.left
            width: 10; height: 10
            cursorShape: Qt.SizeBDiagCursor
            onPressed: { root.startSystemResize(Qt.BottomLeftCorner) }
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.right: parent.right
            width: 10; height: 10
            cursorShape: Qt.SizeFDiagCursor
            onPressed: { root.startSystemResize(Qt.BottomRightCorner) }
        }
    }

    Drawer {
            id: mobileDrawer
            width: Math.min(root.sidebarWidth, root.width * 0.85)
            height: root.height
            edge: Qt.LeftEdge
            dim: true
            visible: root._mobile && root.sidebarComponent !== null
            z: 100

            background: Rectangle { color: Theme.palette.surface }

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.spMd
                    Layout.rightMargin: Theme.spSm
                    Layout.leftMargin: Theme.spSm
                    spacing: Theme.spSm

                    Label {
                        text: appTitle
                        variant: "heading"
                        Layout.fillWidth: true
                        Layout.leftMargin: Theme.spMd
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        implicitWidth: 28; implicitHeight: 28; radius: 4
                        color: tapClose.containsMouse ? Theme.palette.surfaceHover : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }
                        FIcon {
                            anchors.centerIn: parent
                            icon: "\uf00d"
                            pixelSize: Theme.fsLg
                            color: Theme.palette.textDim
                        }
                        TapHandler {
                            id: tapClose
                            onTapped: mobileDrawer.close()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.palette.border
                    Layout.topMargin: Theme.spMd
                    Layout.bottomMargin: Theme.spMd
                }

                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceComponent: root.sidebarComponent
                    active: root.sidebarComponent !== null
                }
            }

            onOpened: {
                if (root._mobile)
                    root.sidebarVisible = true
            }
            onClosed: {
                if (root._mobile)
                    root.sidebarVisible = false
            }
        }

    Connections {
        target: root
        function onSidebarVisibleChanged() {
            if (!root.sidebarComponent) return
            if (root._mobile) {
                if (root.sidebarVisible) mobileDrawer.open()
                else mobileDrawer.close()
            }
        }
    }

    Component.onCompleted: {
        root._wasMobile = root._mobile
        root._ready = true
        if (x === 0 && y === 0)
            centerOnScreen()
        Hooks.runMobileHooks(root._mobile)
        Hooks.runResizeHooks(root.width, root.height)
        visible = true
    }
}
