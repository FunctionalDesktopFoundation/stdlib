import QtQuick

Item {
    id: root

    property var views: []
    property string currentView: ""
    property string transition: "slide"
    property int duration: 200
    property bool clipContent: true

    clip: root.clipContent

    property var _wrappers: ({})
    property string _currentId: ""
    property bool _animating: false

    NumberAnimation {
        id: slideAnimA
        property: "x"
        duration: root.duration
        easing.type: Easing.InOutCubic
    }

    NumberAnimation {
        id: slideAnimB
        property: "x"
        duration: root.duration
        easing.type: Easing.InOutCubic
    }

    onCurrentViewChanged: {
        if (root.currentView !== root._currentId && !root._animating) {
            switchTo(root.currentView)
        }
    }

    onViewsChanged: {
        destroyAll()
        root._currentId = ""
        root._animating = false
        if (root.currentView !== "") {
            showView(root.currentView)
        } else if (root.views.length > 0) {
            showView(root.views[0].id)
        }
    }

    Component.onCompleted: {
        if (root.currentView !== "") {
            showView(root.currentView)
        } else if (root.views.length > 0) {
            showView(root.views[0].id)
        }
    }

    function findView(id) {
        for (var i = 0; i < root.views.length; i++) {
            if (root.views[i].id === id) return root.views[i]
        }
        return null
    }

    function getWrapper(id) {
        if (root._wrappers[id]) return root._wrappers[id]

        var v = findView(id)
        if (!v || !v.component) return null

        var wrapper = Qt.createQmlObject("import QtQuick; Item {}", root)
        wrapper.width = Qt.binding(function() { return root.width })
        wrapper.height = Qt.binding(function() { return root.height })
        wrapper.visible = false
        wrapper.clip = true

        var item = v.component.createObject(wrapper)
        item.anchors.fill = wrapper

        root._wrappers[id] = wrapper
        return wrapper
    }

    function destroyAll() {
        for (var k in root._wrappers) {
            if (root._wrappers[k]) {
                root._wrappers[k].destroy()
            }
        }
        root._wrappers = ({})
    }

    function showView(id) {
        var wrapper = getWrapper(id)
        if (!wrapper) return

        if (root._currentId && root._wrappers[root._currentId]) {
            root._wrappers[root._currentId].visible = false
        }

        wrapper.visible = true
        wrapper.x = 0
        wrapper.y = 0
        wrapper.z = 0
        root._currentId = id
    }

    function switchTo(targetId) {
        if (targetId === "" || targetId === root._currentId || root._animating) return

        var inWrapper = getWrapper(targetId)
        if (!inWrapper) return

        var outWrapper = root._wrappers[root._currentId] || null

        if (!outWrapper || root.transition !== "slide" || root.duration <= 0) {
            if (outWrapper) outWrapper.visible = false
            showView(targetId)
            return
        }

        var w = root.width
        if (w <= 0) {
            if (outWrapper) outWrapper.visible = false
            showView(targetId)
            return
        }

        var inIdx = -1, outIdx = -1
        for (var i = 0; i < root.views.length; i++) {
            if (root.views[i].id === targetId) inIdx = i
            if (root.views[i].id === root._currentId) outIdx = i
        }
        var forward = outIdx < 0 || inIdx >= outIdx

        root._animating = true
        inWrapper.visible = true
        outWrapper.visible = true

        if (forward) {

            inWrapper.z = 1
            outWrapper.z = 0
            inWrapper.x = w
            runSlide(inWrapper, w, 0, outWrapper, 0, -w, function() {
                outWrapper.visible = false
                outWrapper.x = 0
                inWrapper.z = 0
                root._currentId = targetId
                root._animating = false
            })
        } else {

            inWrapper.z = 0
            outWrapper.z = 1
            outWrapper.x = 0
            inWrapper.x = -w
            runSlide(outWrapper, 0, w, inWrapper, -w, 0, function() {
                outWrapper.visible = false
                outWrapper.x = 0
                outWrapper.z = 0
                root._currentId = targetId
                root._animating = false
            })
        }
    }

    property var _slideConn: null

    function runSlide(primary, primaryFrom, primaryTo, secondary, secondaryFrom, secondaryTo, onDone) {
        slideAnimA.stop()
        slideAnimA.target = primary
        slideAnimA.from = primaryFrom
        slideAnimA.to = primaryTo
        slideAnimA.start()

        slideAnimB.stop()
        slideAnimB.target = secondary
        slideAnimB.from = secondaryFrom
        slideAnimB.to = secondaryTo
        slideAnimB.start()

        if (_slideConn) _slideConn.destroy()
        _slideConn = Qt.createQmlObject("import QtQuick; Connections {}", root)
        slideAnimA.finished.connect(function() {
            onDone()
            _slideConn.destroy()
            _slideConn = null
        })
    }
}
