pragma Singleton
import QtQuick

QtObject {
    id: root

    property var _connections: ({})
    property int _nextId: 1

    function _n() {
        try { return FDFIPC } catch(e) { return null }
    }

    function send(type, data) {
        var n = _n()
        if (n) n.send(type, data || null)
    }

    function broadcast(type, data) {
        var n = _n()
        if (n) n.broadcast(type, data || null)
    }

    function onMessage(type, callback) {
        var n = _n()
        if (!n || !callback) return -1
        var id = root._nextId++
        var handler = function(t, d, s) {
            if (t === type && callback) callback(d, s)
        }
        n.messageReceived.connect(handler)
        root._connections[id] = {obj: n, handler: handler}
        return id
    }

    function onAny(callback) {
        var n = _n()
        if (!n || !callback) return -1
        var id = root._nextId++
        var handler = function(t, d, s) {
            callback(t, d, s)
        }
        n.messageReceived.connect(handler)
        root._connections[id] = {obj: n, handler: handler}
        return id
    }

    function disconnect(handleId) {
        var entry = root._connections[handleId]
        if (!entry) return false
        entry.obj.messageReceived.disconnect(entry.handler)
        delete root._connections[handleId]
        return true
    }

    signal messageReceived(string type, var data, int senderId)
}
