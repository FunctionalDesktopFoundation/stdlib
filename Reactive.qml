import QtQuick


Item {
    id: root
    clip: false

    property var deps: []
    property var compute
    property var output: undefined
    default property alias content: contentContainer.data

    property var _snap: []
    property bool _init: false
    property var _stateHandle: -1
    property int _checkSeq: 0

    function snap() {
        root._snap = []
        if (!root.deps || !root.deps.length) return
        for (var i = 0; i < root.deps.length; i++) {
            try { root._snap.push(JSON.stringify(root.deps[i])) } catch(e) { root._snap.push(root.deps[i]) }
        }
    }

    function changed() {
        if (!root.deps || root.deps.length !== root._snap.length) return true
        for (var i = 0; i < root.deps.length; i++) {
            var cur
            try { cur = JSON.stringify(root.deps[i]) } catch(e) { cur = root.deps[i] }
            if (cur !== root._snap[i]) return true
        }
        return false
    }

    function recompute() {
        if (!changed() && root._init) return
        snap()
        if (typeof root.compute === "function")
            root.output = root.compute()
        else
            root.output = root.compute
    }

    function setupStateTracking() {
        try {
            if (typeof State !== "undefined" && State.bind) {
                root._stateHandle = State.bind("*", function() { root.recompute() })
            }
        } catch(e) {}
    }

    onDepsChanged: { if (root._init) recompute() }
    onComputeChanged: { if (root._init) recompute() }

    Item {
        id: contentContainer
        anchors.fill: parent
        property var output: root.output
    }

    Component.onCompleted: {
        root._init = true
        setupStateTracking()
        recompute()
    }

    Component.onDestruction: {
        if (root._stateHandle >= 0) {
            try { State.unbind(root._stateHandle) } catch(e) {}
        }
    }
}
