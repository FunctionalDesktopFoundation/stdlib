pragma Singleton
import QtQuick

QtObject {
    id: root

    property var _data: ({})
    property var _bindings: ({})
    property var _watches: ({})
    property int _nextId: 1

    function set(key, value) {
        _data[key] = value
        stateChanged(key, value)
    }

    function get(key, defaultValue) {
        return _data.hasOwnProperty(key) ? _data[key] : defaultValue
    }

    function has(key) {
        return _data.hasOwnProperty(key)
    }

    function remove(key) {
        delete _data[key]
        stateChanged(key, undefined)
    }

    function bind(key, callback) {
        if (!callback) return -1
        var id = root._nextId++
        var conn = stateChangedConnect(key, callback)
        root._bindings[id] = {key: key, connection: conn}
        return id
    }

    function unbind(handleId) {
        var entry = root._bindings[handleId]
        if (!entry) return false
        if (entry.connection) entry.connection.disconnect()
        delete root._bindings[handleId]
        return true
    }

    function stateChangedConnect(key, callback) {
        var handler = function(k, v) {
            if ((key === "*" || k === key) && callback) callback(v, k)
        }
        stateChanged.connect(handler)
        return { disconnect: function() { stateChanged.disconnect(handler) } }
    }

    function watch(key, target) {
        if (!target) return -1
        var id = root._nextId++
        var handler = function(k) {
            if (k === key && target) {
                if (target.sourceComponent !== undefined) {
                    var comp = target.sourceComponent
                    target.sourceComponent = undefined
                    Qt.callLater(function() { target.sourceComponent = comp })
                }
            }
        }
        stateChanged.connect(handler)
        root._watches[id] = {key: key, target: target, handler: handler}
        return id
    }

    function unwatch(handleId) {
        var entry = root._watches[handleId]
        if (!entry) return false
        stateChanged.disconnect(entry.handler)
        delete root._watches[handleId]
        return true
    }

    function refresh(target) {
        if (!target) return
        if (target.sourceComponent !== undefined) {
            var comp = target.sourceComponent
            target.sourceComponent = undefined
            Qt.callLater(function() { target.sourceComponent = comp })
        }
        if (target.model !== undefined && target.hasOwnProperty("model")) {
            var m = target.model
            target.model = undefined
            Qt.callLater(function() { target.model = m })
        }
    }

    function toggle(key) {
        set(key, !get(key, false))
    }

    function increment(key, by) {
        if (by === undefined) by = 1
        set(key, (get(key, 0) || 0) + by)
    }

    function decrement(key, by) {
        if (by === undefined) by = 1
        set(key, (get(key, 0) || 0) - by)
    }

    function append(key, value) {
        var arr = get(key, []) || []
        if (!Array.isArray(arr)) arr = []
        arr.push(value)
        set(key, arr)
    }

    function removeAt(key, index) {
        var arr = get(key, [])
        if (!Array.isArray(arr)) return
        arr.splice(index, 1)
        set(key, arr)
    }

    function merge(key, values) {
        var obj = get(key, {}) || {}
        for (var k in values) {
            if (values.hasOwnProperty(k)) obj[k] = values[k]
        }
        set(key, obj)
    }

    function clear() {
        _data = ({})
        stateChanged("", undefined)
    }

    signal stateChanged(string key, var value)

    component Dispatch: QtObject {
        id: dispatchRoot
        required property string key
        property var value: undefined
        property bool _mounted: false

        Component.onCompleted: {
            dispatchRoot._mounted = true
            State.set(dispatchRoot.key, dispatchRoot.value)
        }
        onValueChanged: {
            if (dispatchRoot._mounted)
                State.set(dispatchRoot.key, dispatchRoot.value)
        }
    }

    component Context: Item {
        id: contextRoot
        required property string key
        property var value: State.get(contextRoot.key, undefined)
        default property alias content: contentContainer.data

        Connections {
            target: State
            function onStateChanged(k, v) {
                if (k === contextRoot.key)
                    contextRoot.value = v
            }
        }

        Item {
            id: contentContainer
            anchors.fill: parent
            property var value: contextRoot.value
        }
    }
}
