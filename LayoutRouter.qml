import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF

Item {
    id: root

    property var views: []
    property string currentView: ""
    property string transition: "fade"
    property real duration: 200
    property bool showBreadcrumbs: false
    property bool clipContent: true

    property var _viewMap: ({})
    property var _history: []
    property Item _currentItem: null
    property Item _nextItem: null
    property bool _animating: false

    clip: root.clipContent

    signal viewChanged(string viewId, var view)
    signal transitionFinished()

    function createViewItem(comp, props) {
        var item = comp.createObject(root, props)
        if (item) {
            item.anchors.fill = undefined
            item.anchors.centerIn = undefined
            item.anchors.horizontalCenter = undefined
            item.anchors.verticalCenter = undefined
            item.anchors.left = undefined
            item.anchors.right = undefined
            item.anchors.top = undefined
            item.anchors.bottom = undefined
            item.width = Qt.binding(function() { return root.width })
            item.height = Qt.binding(function() { return root.height })
        }
        return item
    }

    function push(viewId) {
        if (!_viewMap[viewId]) return
        _history.push(root.currentView)
        navigateTo(viewId, "slideLeft")
    }

    function pop() {
        if (_history.length === 0) return
        var prev = _history.pop()
        navigateTo(prev, "slideRight")
    }

    function replace(viewId) {
        navigateTo(viewId, root.transition)
    }

    function navigateTo(viewId, transitionType) {
        var entry = _viewMap[viewId]
        if (!entry || viewId === root.currentView) return
        root.currentView = viewId

        if (_currentItem) {
            if (entry.component) {
                _nextItem = createViewItem(entry.component, {
                    opacity: 0,
                    visible: false,
                    clip: root.clipContent
                })
                runTransition(transitionType || root.transition)
            }
        } else {
            _currentItem = createViewItem(entry.component, {
                opacity: 1,
                visible: true,
                clip: root.clipContent
            })
            _currentItem.z = 1
            root.viewChanged(viewId, entry)
        }
    }

    function runTransition(type) {
        if (!_nextItem) return
        _nextItem.visible = true
        _nextItem.z = 2
        if (_currentItem) _currentItem.z = 1
        root._animating = true

        switch (type) {
            case "fade":
                fadeAnim.restart()
                break
            case "slideLeft":
                _nextItem.x = root.width
                slideLeftAnim.restart()
                break
            case "slideRight":
                _nextItem.x = -root.width
                slideRightAnim.restart()
                break
            case "slideUp":
                _nextItem.y = root.height
                slideUpAnim.restart()
                break
            case "slideDown":
                _nextItem.y = -root.height
                slideDownAnim.restart()
                break
            default:
                finishTransition()
        }
    }

    function finishTransition() {
        if (_currentItem && _currentItem !== _nextItem) {
            _currentItem.visible = false
            _currentItem.opacity = 0
            _currentItem.z = 1
        }
        _currentItem = _nextItem
        if (_currentItem) {
            _currentItem.opacity = 1
            _currentItem.visible = true
            _currentItem.x = 0
            _currentItem.y = 0
            _currentItem.z = 1
        }
        _nextItem = null
        root._animating = false
        root.viewChanged(root.currentView, _viewMap[root.currentView])
        root.transitionFinished()
    }

    ParallelAnimation {
        id: fadeAnim
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration * 0.5 }
        NumberAnimation { target: _nextItem; property: "opacity"; to: 1; duration: root.duration * 0.8 }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideLeftAnim
        NumberAnimation { target: _currentItem; property: "x"; to: -root.width; duration: root.duration }
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration * 0.5 }
        NumberAnimation { target: _nextItem; property: "x"; from: root.width; to: 0; duration: root.duration }
        NumberAnimation { target: _nextItem; property: "opacity"; from: 0.8; to: 1; duration: root.duration * 0.8 }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideRightAnim
        NumberAnimation { target: _currentItem; property: "x"; to: root.width; duration: root.duration }
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration * 0.5 }
        NumberAnimation { target: _nextItem; property: "x"; from: -root.width; to: 0; duration: root.duration }
        NumberAnimation { target: _nextItem; property: "opacity"; from: 0.8; to: 1; duration: root.duration * 0.8 }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideUpAnim
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration * 0.4 }
        NumberAnimation { target: _nextItem; property: "y"; to: 0; duration: root.duration }
        NumberAnimation { target: _nextItem; property: "opacity"; to: 1; duration: root.duration }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideDownAnim
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration * 0.4 }
        NumberAnimation { target: _nextItem; property: "y"; to: 0; duration: root.duration }
        NumberAnimation { target: _nextItem; property: "opacity"; to: 1; duration: root.duration }
        onFinished: finishTransition()
    }

    onViewsChanged: {
        _viewMap = {}
        for (var i = 0; i < root.views.length; i++) {
            var v = root.views[i]
            _viewMap[v.id] = v
        }
        var initialView = _history.length > 0 ? _history[0] : (root.views.length > 0 ? root.views[0].id : "")
        if (initialView && !_currentItem) {
            var entry = _viewMap[initialView]
            if (entry && entry.component) {
                _currentItem = createViewItem(entry.component, {
                    opacity: 1,
                    visible: true,
                    clip: root.clipContent
                })
                root.currentView = initialView
            }
        }
    }

    Component.onCompleted: {
        if (root.views.length > 0 && !_currentItem) {
            var firstId = root.views[0].id
            var entry = _viewMap[firstId]
            if (entry && entry.component) {
                _currentItem = createViewItem(entry.component, {
                    opacity: 1,
                    visible: true,
                    clip: root.clipContent
                })
                root.currentView = firstId
            }
        }
    }
}
