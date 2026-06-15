pragma Singleton
import QtQuick
import FDF

QtObject {
    id: root

    signal notified(string title, string body, string icon, var action)

    function show(title, body, icon, action) {
        root.notified(title, body, icon || "", action || null)
        console.log("[NOTIFICATION] " + title + ": " + body)
        try {
            bridge.fifoWrite(icon || "\uf0a2", title, body)
        } catch(e) {}
    }

    function error(title, body) {
        root.show(title, body, "\uf06a")
    }

    function success(title, body) {
        root.show(title, body, "\uf00c")
    }

    function info(title, body) {
        root.show(title, body, "\uf05a")
    }
}
