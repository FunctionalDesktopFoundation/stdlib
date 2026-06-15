import QtQuick
import QtQuick.Controls

Item {
    id: root

    property string state: "collapsed"
    property int orientation: Qt.Vertical
    property int expandedWidth: 400
    property int expandedHeight: 300
    property int collapsedWidth: 0
    property int collapsedHeight: 0
    property real duration: 250
    property Easing.Type easing: Easing.OutCubic
    property bool clipContent: true

    property bool _animating: false
    property real _animProgress: 0
    property real _targetW: collapsedWidth
    property real _targetH: collapsedHeight

    signal aboutToAnimate()
    signal animationFinished()

    default property alias content: contentContainer.data

    function expand(mode) {
        if (mode === "fill") root.state = "fill"
        else if (mode === "fixed") root.state = "fixed"
        else if (mode === "content") root.state = "content"
        else root.state = "expanded"
        root.visible = true
    }

    function collapse() {
        root.state = "collapsed"
    }

    function toggle(mode) {
        if (root.state === "collapsed") expand(mode || "content")
        else collapse()
    }

    implicitWidth: orientation === Qt.Vertical ? parent ? parent.width : 200 : root._animating ? _animW : _targetW
    implicitHeight: orientation === Qt.Horizontal ? parent ? parent.height : 200 : root._animating ? _animH : _targetH

    readonly property real _animW: orientation === Qt.Vertical ? (parent ? parent.width : 200) : _computeAnim()
    readonly property real _animH: orientation === Qt.Horizontal ? (parent ? parent.height : 200) : _computeAnim()

    function _computeAnim() {
        return _startVal + (_endVal - _startVal) * _animProgress
    }

    property real _startVal: 0
    property real _endVal: 0

    function _updateTargets() {
        switch (root.state) {
            case "collapsed":
                _targetW = collapsedWidth
                _targetH = collapsedHeight
                break
            case "content":
                _targetW = contentContainer.implicitWidth
                _targetH = contentContainer.implicitHeight
                break
            case "fill":
                _targetW = parent ? parent.width : expandedWidth
                _targetH = parent ? parent.height : expandedHeight
                break
            case "fixed":
                _targetW = expandedWidth
                _targetH = expandedHeight
                break
            default:
                _targetW = expandedWidth
                _targetH = expandedHeight
        }
    }

    function _getCurrentSize() {
        var w = root.width
        var h = root.height
        if (w === 0 && _targetW > 0) w = collapsedWidth || 0
        if (h === 0 && _targetH > 0) h = collapsedHeight || 0
        if (w === 0) w = collapsedWidth || 16
        if (h === 0) h = collapsedHeight || 16
        return {w: w, h: h}
    }

    function _startAnimation() {
        _updateTargets()
        var cur = _getCurrentSize()
        root._startVal = orientation === Qt.Vertical ? cur.h : cur.w
        root._endVal = orientation === Qt.Vertical ? _targetH : _targetW
        var other = orientation === Qt.Vertical ? _targetW : _targetH
        if (other > 0) {
            if (orientation === Qt.Vertical)
                root.width = other
            else
                root.height = other
        }
        if (root.state === "collapsed" && root._startVal <= 0) {
            root.visible = false
            return
        }
        root.visible = true
        root._animating = true
        root._animProgress = 0
        root.aboutToAnimate()
        anim.restart()
    }

    NumberAnimation {
        id: anim
        target: root
        property: "_animProgress"
        from: 0; to: 1
        duration: root.duration
        easing.type: root.easing
        onFinished: {
            root._animating = false
            root._animProgress = 1
            if (orientation === Qt.Vertical) {
                root.height = root._targetH
                root.width = root._targetW > 0 ? root._targetW : (parent ? parent.width : expandedWidth)
            } else {
                root.width = root._targetW
                root.height = root._targetH > 0 ? root._targetH : (parent ? parent.height : expandedHeight)
            }
            if (root.state === "collapsed" && root._targetH <= 0 && root._targetW <= 0)
                root.visible = false
            root.animationFinished()
        }
    }

    Binding {
        target: root
        property: "height"
        value: orientation === Qt.Vertical
            ? (root._animating ? root._computeAnim() : root._targetH)
            : (root._targetH > 0 ? root._targetH : (parent ? parent.height : expandedHeight))
        when: root._animating || !root._animating
    }

    Binding {
        target: root
        property: "width"
        value: orientation === Qt.Horizontal
            ? (root._animating ? root._computeAnim() : root._targetW)
            : (root._targetW > 0 ? root._targetW : (parent ? parent.width : expandedWidth))
        when: root._animating || !root._animating
    }

    onStateChanged: {
        root._startAnimation()
    }

    Item {
        id: contentContainer
        anchors.fill: parent
        clip: root.clipContent
        opacity: root.state === "collapsed" ? 0 : 1
        visible: root.state !== "collapsed" || root._animating

        Behavior on opacity {
            NumberAnimation { duration: root.duration * 0.6; easing.type: Easing.OutCubic }
        }
    }

    Component.onCompleted: {
        _updateTargets()
        if (root.state === "collapsed") {
            root.width = collapsedWidth || 0
            root.height = collapsedHeight || 0
            root.visible = false
        }
    }
}
