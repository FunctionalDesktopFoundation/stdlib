import QtQuick


Item {
    id: root
    clip: false


    property var compute

    property var watch

    property var result: undefined

    property bool trackState: true


    default property alias content: contentContainer.data

    property var _stateHandle: -1
    property bool _init: false

    function recompute() {
        if (typeof root.compute === "function") {
            root.result = root.compute()
        } else {
            root.result = root.compute
        }
    }

    function setupStateTracking() {
        if (!root.trackState) return
        try {
            if (typeof State !== "undefined" && State.bind) {
                root._stateHandle = State.bind("*", function() {
                    root.recompute()
                })
            }
        } catch(e) {}
    }

    onComputeChanged: { if (root._init) recompute() }
    onWatchChanged: { if (root._init) recompute() }

    Item {
        id: contentContainer
        anchors.fill: parent
        property var result: root.result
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
