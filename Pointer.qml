pragma Singleton
import QtQuick

QtObject {
    id: root


    property real mouseX: 0
    property real mouseY: 0

    property real localX: 0
    property real localY: 0

    property real normX: 0
    property real normY: 0


    property real velocityX: 0
    property real velocityY: 0
    property real speed: 0


    property bool isPressed: false
    property bool isHovered: false


    property real winWidth: 0
    property real winHeight: 0


    property real scrollX: 0
    property real scrollY: 0


    property real _prevX: 0
    property real _prevY: 0
    property real _lastTime: 0
    property real _smoothing: 0.35
    property bool _initialized: false

    signal changed()

    function updatePosition(mx, my) {
        if (!root._initialized) {
            root._prevX = mx
            root._prevY = my
            root._lastTime = Date.now()
            root._initialized = true
        }
        if (mx === root.mouseX && my === root.mouseY) return

        var now = Date.now()
        var dt = Math.max(1, now - root._lastTime)
        root._lastTime = now

        var rawVx = (mx - root._prevX) / dt * 16.67  
        var rawVy = (my - root._prevY) / dt * 16.67

        root._prevX = mx
        root._prevY = my
        root.mouseX = mx
        root.mouseY = my


        var s = root._smoothing
        root.velocityX = root.velocityX * (1 - s) + rawVx * s
        root.velocityY = root.velocityY * (1 - s) + rawVy * s
        root.speed = Math.sqrt(root.velocityX * root.velocityX + root.velocityY * root.velocityY)

        root.changed()
    }

    function updateLocal(lx, ly, tw, th) {
        root.localX = lx
        root.localY = ly
        root.normX = tw > 0 ? Math.max(0, Math.min(1, lx / tw)) : 0
        root.normY = th > 0 ? Math.max(0, Math.min(1, ly / th)) : 0
    }

    function updateWindow(w, h) {
        if (w !== root.winWidth || h !== root.winHeight) {
            root.winWidth = w
            root.winHeight = h
            root.changed()
        }
    }

    function updatePressed(p) {
        if (p !== root.isPressed) {
            root.isPressed = p
            root.changed()
        }
    }

    function updateHovered(h) {
        if (h !== root.isHovered) {
            root.isHovered = h
            root.changed()
        }
    }

    function updateScroll(sx, sy) {
        root.scrollX = sx
        root.scrollY = sy
        root.changed()
    }
}
