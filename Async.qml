pragma Singleton
import QtQuick

QtObject {
    id: root

    function nextTick(callback) {
        if (typeof callback === "function")
            Qt.callLater(callback)
    }

    function debounce(callback, ms) {
        var pending = false
        return function() {
            var args = arguments
            var ctx = this
            if (!pending) {
                pending = true
                Qt.callLater(function() {
                    pending = false
                    callback.apply(ctx, args)
                })
            }
        }
    }

    function throttle(callback, ms) {
        var pending = false
        var pendingArgs = null
        var pendingCtx = null
        var lastCall = 0
        return function() {
            var now = new Date().getTime()
            if (now - lastCall >= (ms || 300)) {
                lastCall = now
                callback.apply(this, arguments)
            } else if (!pending) {
                pending = true
                pendingArgs = arguments
                pendingCtx = this
                Qt.callLater(function() {
                    pending = false
                    lastCall = new Date().getTime()
                    callback.apply(pendingCtx, pendingArgs)
                })
            }
        }
    }

    function onChange(target, prop, callback) {
        if (!target || !prop || typeof callback !== "function") return null
        var conn = Qt.createQmlObject("import QtQuick; Connections {}", root)
        conn.target = target
        conn["on" + prop.charAt(0).toUpperCase() + prop.slice(1) + "Changed"] = callback
        return conn
    }

    function when(condition, callback) {
        if (typeof condition === "function") {
            try {
                if (condition()) {
                    Qt.callLater(callback)
                    return null
                }
            } catch (e) {}
        }
        var propName = "_when_" + root._nextId++
        var conn = Qt.createQmlObject("import QtQuick; Item { property bool " + propName + ": " + (typeof condition === "function" ? "condition()" : "condition") + "; on" + propName.charAt(0).toUpperCase() + propName.slice(1) + "Changed: { if (" + propName + ") { Qt.callLater(function() { if (typeof callback === 'function') callback(); conn.destroy() }) } } }", root)
        return conn
    }

    function computed(dependencies, fn) {
        var result = Qt.createQmlObject("import QtQuick; Item { property var value: null }", root)
        function recompute() {
            result.value = fn()
        }
        for (var i = 0; i < dependencies.length; i++) {
            var dep = dependencies[i]
            var conn = onChange(dep.obj, dep.prop, recompute)
        }
        recompute()
        return result
    }

    property int _nextId: 1
    property var _pollers: ({})
    property int _pollerCount: 0

    function poll(condition, interval, timeout) {
        var result = ({done: false, value: null, error: null})
        var id = _pollerCount++
        var startTime = new Date().getTime()

        _pollers[String(id)] = Qt.createQmlObject("import QtQuick; Connections {}", root)
        _pollers[String(id)].target = root

        function check() {
            if (result.done) return
            try {
                var val = (typeof condition === "function") ? condition() : condition
                if (val || (timeout !== undefined && (new Date().getTime() - startTime) >= timeout)) {
                    result.done = true
                    result.value = val
                    if (_pollers[String(id)]) {
                        _pollers[String(id)].destroy()
                        delete _pollers[String(id)]
                    }
                } else {
                    Qt.callLater(check)
                }
            } catch (e) {
                result.done = true
                result.error = e
                if (_pollers[String(id)]) {
                    _pollers[String(id)].destroy()
                    delete _pollers[String(id)]
                }
            }
        }
        Qt.callLater(check)
        return result
    }

    function waitFor(condition, timeout) {
        return poll(condition, 50, timeout)
    }

    function allSettled(promises) {
        var results = []
        var completed = 0
        var total = promises.length
        var result = ({done: false, results: []})

        for (var i = 0; i < total; i++) {
            (function(idx) {
                var conn = Qt.createQmlObject("import QtQuick; Connections {}", root)
                conn.target = promises[idx]
                conn.onDoneChanged = function() {
                    if (promises[idx].done) {
                        conn.destroy()
                        results[idx] = {value: promises[idx].value, error: promises[idx].error}
                        completed++
                        if (completed === total) {
                            result.done = true
                            result.results = results
                        }
                    }
                }
            })(i)
        }
        if (total === 0) {
            result.done = true
            result.results = []
        }
        return result
    }

    function map(arr, fn, concurrency) {
        concurrency = concurrency || 5
        var results = new Array(arr.length)
        var nextIdx = 0
        var active = 0
        var completed = 0
        var errored = false
        var result = ({done: false, results: [], error: null})

        function startNext() {
            while (active < concurrency && nextIdx < arr.length && !errored) {
                var idx = nextIdx++
                active++
                Qt.callLater(function(i) {
                    return function() {
                        try {
                            var val = fn(arr[i], i)
                            results[i] = val
                            active--
                            completed++
                            if (completed === arr.length) {
                                result.done = true
                                result.results = results
                            }
                            startNext()
                        } catch (e) {
                            errored = true
                            result.done = true
                            result.error = e
                        }
                    }
                }(idx))
            }
        }
        startNext()
        if (arr.length === 0) {
            result.done = true
            result.results = []
        }
        return result
    }

    function all() {
        var promises = Array.prototype.slice.call(arguments)
        return allSettled(promises)
    }
}
