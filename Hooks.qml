pragma Singleton
import QtQuick


QtObject {
    id: root


    property var _themeHooks: []
    function onThemeChanged(fn) {
        if (typeof fn === "function" && root._themeHooks.indexOf(fn) < 0)
            root._themeHooks.push(fn)
        return function() {
            var idx = root._themeHooks.indexOf(fn)
            if (idx >= 0) root._themeHooks.splice(idx, 1)
        }
    }
    function runThemeHooks(palette) {
        for (var i = 0; i < root._themeHooks.length; i++) {
            try { root._themeHooks[i](palette) } catch(e) {}
        }
    }


    property var _winCtrlHooks: []
    function onWindowControl(fn) {
        if (typeof fn === "function" && root._winCtrlHooks.indexOf(fn) < 0)
            root._winCtrlHooks.push(fn)
        return function() {
            var idx = root._winCtrlHooks.indexOf(fn)
            if (idx >= 0) root._winCtrlHooks.splice(idx, 1)
        }
    }
    function runWindowControl(action, targetWindow) {
        for (var i = 0; i < root._winCtrlHooks.length; i++) {
            try { root._winCtrlHooks[i](action, targetWindow) } catch(e) {}
        }
    }


    property var _styleHooks: []
    function onStyleSheet(fn) {
        if (typeof fn === "function" && root._styleHooks.indexOf(fn) < 0)
            root._styleHooks.push(fn)
        return function() {
            var idx = root._styleHooks.indexOf(fn)
            if (idx >= 0) root._styleHooks.splice(idx, 1)
        }
    }
    function resolveStyle() {
        var merged = ({})
        for (var i = 0; i < root._styleHooks.length; i++) {
            try {
                var over = root._styleHooks[i]()
                if (over) {
                    for (var k in over) {
                        if (over.hasOwnProperty(k)) merged[k] = over[k]
                    }
                }
            } catch(e) {}
        }
        return merged
    }


    property var _resizeHooks: []
    function onResize(fn) {
        if (typeof fn === "function" && root._resizeHooks.indexOf(fn) < 0)
            root._resizeHooks.push(fn)
        return function() {
            var idx = root._resizeHooks.indexOf(fn)
            if (idx >= 0) root._resizeHooks.splice(idx, 1)
        }
    }
    function runResizeHooks(w, h) {
        for (var i = 0; i < root._resizeHooks.length; i++) {
            try { root._resizeHooks[i](w, h) } catch(e) {}
        }
    }


    property var _mobileHooks: []
    function onMobileChanged(fn) {
        if (typeof fn === "function" && root._mobileHooks.indexOf(fn) < 0)
            root._mobileHooks.push(fn)
        return function() {
            var idx = root._mobileHooks.indexOf(fn)
            if (idx >= 0) root._mobileHooks.splice(idx, 1)
        }
    }
    function runMobileHooks(isMobile) {
        for (var i = 0; i < root._mobileHooks.length; i++) {
            try { root._mobileHooks[i](isMobile) } catch(e) {}
        }
    }


    function clear() {
        root._themeHooks = []
        root._winCtrlHooks = []
        root._styleHooks = []
        root._resizeHooks = []
        root._mobileHooks = []
    }
}
