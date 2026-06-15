pragma Singleton
import QtQuick

QtObject {
    id: root

    function _n() {
        try { return TrashFFI } catch(e) { return null }
    }

    function call(name, args) {
        var n = _n()
        if (!n) return null
        if (args === undefined) args = []
        return n.call(name, args)
    }

    function callAsync(name, args, onResult, onError) {
        var n = _n()
        if (!n) return -1
        if (args === undefined) args = []
        return n.callAsync(name, args, onResult || function(){}, onError || function(){})
    }

    function cancelAsync(handle) {
        var n = _n()
        if (n) n.cancelAsync(handle)
    }

    function registerFn(name, fn) {
        var n = _n()
        if (n) n.registerFn(name, fn)
    }

    function unregisterFn(name) {
        var n = _n()
        if (n) n.unregisterFn(name)
    }

    function bind(name, fn) {
        registerFn(name, fn)
    }

    function unbind(name) {
        unregisterFn(name)
    }

    function importModule(name, functions) {
        var n = _n()
        if (!n) return
        for (var key in functions) {
            if (typeof functions[key] === "function")
                n.registerFn(name + "." + key, functions[key])
        }
    }

    function uuid() { var n = _n(); return n ? n.call("uuid") : "" }
    function timestamp() { var n = _n(); return n ? n.call("timestamp") : 0 }
    function timestampMs() { var n = _n(); return n ? n.call("timestampMs") : 0 }
    function dateStr(fmt) { var n = _n(); return n ? n.call("dateStr", [fmt || "yyyy-MM-dd"]) : "" }
    function env(name) { var n = _n(); return n ? n.call("env", [name]) : "" }
    function sleep(ms) { var n = _n(); if (n) n.call("sleep", [ms || 0]); return true }
    function typeOf(v) { var n = _n(); return n ? n.call("typeOf", [v]) : "unknown" }
    function debug() { var n = _n(); if (n) n.call("debug", Array.prototype.slice.call(arguments)) }
    function urlEncode(s) { var n = _n(); return n ? n.call("urlEncode", [s]) : "" }
    function urlDecode(s) { var n = _n(); return n ? n.call("urlDecode", [s]) : "" }

    property var functions: _getFunctions()

    function _getFunctions() {
        try { return TrashFFI ? TrashFFI.functions : [] } catch(e) { return [] }
    }
}
