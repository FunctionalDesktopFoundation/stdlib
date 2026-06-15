import QtQuick

Item {
    id: root
    clip: true

    property var variants: ({})
    property var initial
    property var animate
    property var exit
    property var transition: ({})
    property var whileHover
    property var whileTap
    property bool layout: false
    property bool enabled: true
    default property alias content: contentItem.data

    property bool _hovered: false
    property bool _pressed: false
    property var _anims: []

    function resolveVariant(v) {
        if (typeof v === "string" && root.variants && root.variants[v] !== undefined)
            return root.variants[v]
        if (typeof v === "object" && v !== null) return v
        return ({})
    }

    function mergeOver(base, over) {
        var r = ({})
        var k
        for (k in base) { if (base.hasOwnProperty(k)) r[k] = base[k] }
        for (k in over)  { if (over.hasOwnProperty(k)) r[k] = over[k] }
        return r
    }

    function currentTarget() {
        var t = resolveVariant(root.animate)
        if (Object.keys(t).length === 0) t = resolveVariant(root.initial)
        if (root._pressed && root.whileTap) t = mergeOver(t, root.whileTap)
        else if (root._hovered && root.whileHover) t = mergeOver(t, root.whileHover)
        return t
    }

    function applyTarget() {
        if (contentItem.children.length === 0) return
        var child = contentItem.children[0]
        var tgt = currentTarget()
        var keys = Object.keys(tgt)
        if (keys.length === 0) return

        var cfg = root.transition || {}
        var dur = (root.enabled && cfg.duration) ? cfg.duration : 0

        cancelAnims()

        if (dur <= 0) {
            for (var i = 0; i < keys.length; i++)
                child[keys[i]] = tgt[keys[i]]
            return
        }

        var easingVal = root.easeEnum(cfg.easing || "easeOut")
        root._anims = []

        for (var j = 0; j < keys.length; j++) {
            var prop = keys[j]
            var val = tgt[prop]
            if (typeof val !== "number" || typeof child[prop] !== "number") {
                child[prop] = val
                continue
            }

            var qml = 'import QtQuick; NumberAnimation { target: null; property: "' + prop +
                      '"; to: ' + val + '; duration: ' + dur + ' }'
            var obj = Qt.createQmlObject(qml, root)
            if (!obj) continue
            obj.target = child
            obj.easing.type = easingVal
            root._anims.push(obj)
            obj.start()
        }
    }

    function cancelAnims() {
        for (var i = 0; i < root._anims.length; i++)
            root._anims[i].stop()
        root._anims = []
    }

    function easeEnum(e) {
        if (e === "linear") return Easing.Linear
        if (e === "easeIn") return Easing.InCubic
        if (e === "easeOut") return Easing.OutCubic
        if (e === "easeInOut") return Easing.InOutCubic
        if (e === "backIn") return Easing.InBack
        if (e === "backOut") return Easing.OutBack
        if (e === "anticipate") return Easing.OutElastic
        return Easing.OutCubic
    }

    Item {
        id: contentItem
        anchors.fill: parent
    }

    MouseArea {
        id: gestureArea
        anchors.fill: parent
        hoverEnabled: !!root.whileHover || !!root.whileTap
        cursorShape: (root.whileHover && root._hovered) ? Qt.PointingHandCursor : Qt.ArrowCursor
        onEntered: { root._hovered = true; root.applyTarget() }
        onExited:  { root._hovered = false; root.applyTarget() }
        onPressed: { root._pressed = true; root.applyTarget() }
        onReleased: { root._pressed = false; root.applyTarget() }
    }

    Component.onCompleted: applyTarget()
    onAnimateChanged: applyTarget()
    onWhileHoverChanged: applyTarget()
    onWhileTapChanged: applyTarget()
    onVariantsChanged: applyTarget()
    onTransitionChanged: applyTarget()
    onEnabledChanged: applyTarget()
}
