import QtQuick

Item {
    id: root

    property var target: null
    property string signal_: "toggled"
    property int timeout: 300
    property real areaFraction: 0.125

    signal triggered()

    property int _lastTap: 0
    property int _tapCount: 0

    TapHandler {
        id: tapHandler
        gesturePolicy: TapHandler.DragThreshold
        onTapped: {
            var pos = point.position
            var h = parent.height
            if (pos.y > h * (1 - root.areaFraction)) {
                root._tapCount++
                if (root._tapCount >= 2) {
                    root._tapCount = 0
                    if (root.target) {
                        if (typeof root.target[root.signal_] === "function")
                            root.target[root.signal_]()
                        else
                            root.target[root.signal_] = !root.target[root.signal_]
                    }
                    root.triggered()
                }
                Qt.callLater(function() {
                    root._tapCount = 0
                })
                root._lastTap = Date.now()
            }
        }
    }
}
