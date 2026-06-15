import QtQuick
import QtQuick.Controls

Item {
    id: root

    property var states: []
    property int currentIndex: -1
    property string currentState: ""
    property string transition: "fade"
    property real duration: 200
    property Easing.Type easing: Easing.InOutCubic
    property bool expandable: false
    property string expandTarget: "content"
    property real expandedWidth: 400
    property real expandedHeight: 400
    property string expandedState: ""

    clip: true

    signal stateChanged(int index, string state)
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

    onStatesChanged: initStates()
    onCurrentIndexChanged: switchTo(currentIndex)
    onCurrentStateChanged: {
        var idx = findState(currentState)
        if (idx >= 0) currentIndex = idx
    }

    function findState(name) {
        for (var i = 0; i < root.states.length; i++) {
            var s = root.states[i]
            if (typeof s === "string" && s === name) return i
            if (s.state === name) return i
            if (s.name === name) return i
        }
        return -1
    }

    function push(state, transitionOverride) {
        var idx = findState(state)
        if (idx < 0) return
        root.currentIndex = idx
        root.currentState = typeof root.states[idx] === "string" ? root.states[idx] : (root.states[idx].state || root.states[idx].name || "")
    }

    function goBack() {
        if (root.currentIndex > 0) {
            root.currentIndex--
            root.currentState = typeof root.states[root.currentIndex] === "string" ? root.states[root.currentIndex] : (root.states[root.currentIndex].state || root.states[root.currentIndex].name || "")
        }
    }

    function goForward() {
        if (root.currentIndex < root.states.length - 1) {
            root.currentIndex++
            root.currentState = typeof root.states[root.currentIndex] === "string" ? root.states[root.currentIndex] : (root.states[root.currentIndex].state || root.states[root.currentIndex].name || "")
        }
    }

    function initStates() {
        for (var i = 0; i < root.states.length; i++) {
            var s = root.states[i]
            var name = typeof s === "string" ? s : (s.state || s.name || "state" + i)
            if (i === root.currentIndex) {
                root.currentState = name
            }
        }
    }

    property Item _currentItem: null
    property Item _nextItem: null
    property bool _animating: false
    property int _prevIndex: -1

    function switchTo(index) {
        if (index < 0 || index >= root.states.length) return
        if (index === _prevIndex && _currentItem) return
        _prevIndex = root.currentIndex
        var entry = root.states[index]
        var compSrc = typeof entry === "string" ? null : (entry.component || null)

        if (!compSrc && _currentItem) {
            if (_currentItem.state !== root.currentState) {
                _currentItem.state = root.currentState
            }
            root.stateChanged(index, root.currentState)
            return
        }

        if (compSrc) {
            var comp = compSrc
            if (typeof comp === "string") {
                comp = Qt.createComponent(comp)
            }
            if (comp.status === Component.Ready || comp.status === Component.Loading) {
                if (_nextItem) { _nextItem.destroy(); _nextItem = null }
                _nextItem = createViewItem(comp, {
                    opacity: 0,
                    visible: false
                })
                if (_nextItem) {
                    root.stateChanged(index, root.currentState)
                    runTransition()
                }
            }
        }
    }

    function runTransition() {
        if (!_nextItem) return
        _nextItem.visible = true
        root._animating = true

        if (root.expandable) {
            if (root.Expandable) {
                root.expand(root.expandTarget)
            }
        }

        switch (root.transition) {
            case "fade":
                fadeAnim.restart()
                break
            case "slideLeft":
                slideLeftAnim.restart()
                break
            case "slideRight":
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
        }
        _currentItem = _nextItem
        _currentItem.opacity = 1
        _currentItem.visible = true
        _nextItem = null
        root._animating = false
        root.transitionFinished()
        if (root.expandable && root.expandedState) {
            root.state = root.expandedState
        }
    }

    ParallelAnimation {
        id: fadeAnim
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "opacity"; to: 1; duration: root.duration; easing.type: root.easing }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideLeftAnim
        NumberAnimation { target: _currentItem; property: "x"; to: -root.width; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "x"; from: root.width; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "opacity"; from: 0; to: 1; duration: root.duration; easing.type: root.easing }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideRightAnim
        NumberAnimation { target: _currentItem; property: "x"; to: root.width; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "x"; from: -root.width; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "opacity"; from: 0; to: 1; duration: root.duration; easing.type: root.easing }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideUpAnim
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "y"; from: root.height; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "opacity"; from: 0; to: 1; duration: root.duration; easing.type: root.easing }
        onFinished: finishTransition()
    }

    ParallelAnimation {
        id: slideDownAnim
        NumberAnimation { target: _currentItem; property: "opacity"; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "y"; from: -root.height; to: 0; duration: root.duration; easing.type: root.easing }
        NumberAnimation { target: _nextItem; property: "opacity"; from: 0; to: 1; duration: root.duration; easing.type: root.easing }
        onFinished: finishTransition()
    }

    Component.onCompleted: {
        initStates()
        if (root.currentIndex >= 0 && root.currentIndex < root.states.length) {
            var entry = root.states[root.currentIndex]
            var compSrc = typeof entry === "string" ? null : (entry.component || null)
            if (compSrc) {
                var comp = typeof compSrc === "string" ? Qt.createComponent(compSrc) : compSrc
                if (comp.status === Component.Ready) {
                _currentItem = createViewItem(comp, {
                    opacity: 1,
                    visible: true
                })
                }
            }
        }
    }
}
