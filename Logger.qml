pragma Singleton
import QtQuick

QtObject {
    id: root

    property int maxEntries: 500
    property var entries: []

    property bool includeTimestamps: true
    property string levelFilter: "DEBUG"

    property var _levelOrder: ["DEBUG", "INFO", "WARN", "ERROR", "FATAL"]
    property var _levelMap: ({
        "DEBUG": 0, "INFO": 1, "WARN": 2, "ERROR": 3, "FATAL": 4
    })

    function _log(level, tag, message) {
        var now = new Date()
        var ts = now.toISOString()
        var entry = {
            timestamp: ts,
            level: level,
            tag: tag || "app",
            message: message,
            time: now
        }
        entries.push(entry)
        if (entries.length > maxEntries)
            entries.splice(0, entries.length - maxEntries)
        var prefix = includeTimestamps ? "[" + ts + "]" : ""
        var line = prefix + "[" + level + "][" + tag + "] " + message
        console.log(line)
        entryLogged(entry)
    }

    function debug(tag, message) {
        if (message === undefined) { message = tag; tag = "app" }
        _log("DEBUG", tag, message)
    }

    function info(tag, message) {
        if (message === undefined) { message = tag; tag = "app" }
        _log("INFO", tag, message)
    }

    function warn(tag, message) {
        if (message === undefined) { message = tag; tag = "app" }
        _log("WARN", tag, message)
    }

    function error(tag, message) {
        if (message === undefined) { message = tag; tag = "app" }
        _log("ERROR", tag, message)
    }

    function fatal(tag, message) {
        if (message === undefined) { message = tag; tag = "app" }
        _log("FATAL", tag, message)
    }

    function clear() {
        entries = []
        cleared()
    }

    function getRecent(count) {
        count = count || 50
        return entries.slice(-count)
    }

    function findByTag(tag) {
        return entries.filter(function(e) { return e.tag === tag })
    }

    function findByLevel(level) {
        return entries.filter(function(e) { return e.level === level })
    }

    signal entryLogged(var entry)
    signal cleared()
}
