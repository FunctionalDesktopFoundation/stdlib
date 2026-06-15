pragma Singleton
import QtQuick

QtObject {
    id: root

    function _n() {
        try { return TrashClipboard } catch(e) { return null }
    }

    function text() {
        var n = _n()
        return n ? n.text : ""
    }

    function selection() {
        var n = _n()
        return n ? n.selection : ""
    }

    function copy(t) {
        var n = _n()
        if (n) n.copy(t)
    }

    function clear() {
        var n = _n()
        if (n) n.clear()
    }

    signal textChanged()
    signal selectionChanged()
}
