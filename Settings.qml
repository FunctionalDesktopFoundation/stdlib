pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool _connected: false

    function _n() {
        try { return TrashSettings } catch(e) { return null }
    }

    function _ensureConnected() {
        if (_connected) return
        var n = _n()
        if (n) {
            n.settingChanged.connect(function(key, value) {
                root.settingChanged(key, value)
            })
            n.filePathChanged.connect(function() {
                root.filePathChanged()
            })
            _connected = true
        }
    }

    Component.onCompleted: _ensureConnected()

    function get(key, defaultValue) {
        var n = _n()
        return n ? n.get(key, defaultValue) : (defaultValue !== undefined ? defaultValue : null)
    }

    function set(key, value) {
        var n = _n()
        if (n) n.set(key, value)
    }

    function has(key) {
        var n = _n()
        return n ? n.has(key) : false
    }

    function remove(key) {
        var n = _n()
        if (n) n.remove(key)
    }

    function clear() {
        var n = _n()
        if (n) n.clear()
    }

    function all() {
        var n = _n()
        return n ? n.all() : ({})
    }

    function flush() {
        var n = _n()
        if (n) n.flush()
    }

    function reload() {
        var n = _n()
        if (n) n.reload()
    }

    function getInt(key, defaultValue) {
        var v = get(key)
        if (v === null || v === undefined) return defaultValue !== undefined ? defaultValue : 0
        return parseInt(v)
    }

    function getBool(key, defaultValue) {
        var v = get(key)
        if (v === null || v === undefined) return defaultValue !== undefined ? defaultValue : false
        if (typeof v === "boolean") return v
        if (typeof v === "string") return v.toLowerCase() === "true" || v === "1"
        return !!v
    }

    function getFloat(key, defaultValue) {
        var v = get(key)
        if (v === null || v === undefined) return defaultValue !== undefined ? defaultValue : 0.0
        return parseFloat(v)
    }

    function getString(key, defaultValue) {
        var v = get(key)
        if (v === null || v === undefined) return defaultValue !== undefined ? defaultValue : ""
        return String(v)
    }

    function getList(key, defaultValue) {
        var v = get(key)
        if (v === null || v === undefined) return defaultValue !== undefined ? defaultValue : []
        if (Array.isArray(v)) return v
        return []
    }

    function getMap(key, defaultValue) {
        var v = get(key)
        if (v === null || v === undefined) return defaultValue !== undefined ? defaultValue : ({})
        if (typeof v === "object" && !Array.isArray(v)) return v
        return {}
    }

    function onChange(key, callback) {
        _ensureConnected()
        return State.bind("__settings__" + key, function(v) {
            if (callback) callback(v)
        })
    }

    property var _data: ({})
    onSettingChanged: function(key, value) {
        _data[key] = value
        State.set("__settings__" + key, value)
    }

    signal settingChanged(string key, var value)
    signal filePathChanged()
}
