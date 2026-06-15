import QtQuick

Item {
    id: root

    property bool condition: false
    property bool _ready: false

    default property alias content: contentArea.data

    clip: true
    visible: false
    opacity: 0

    Behavior on opacity { NumberAnimation { duration: 100 } }

    Item { id: contentArea; anchors.fill: parent; clip: true }

    onConditionChanged: { if (root._ready) evaluate() }

    function evaluate() {
        var showContent = root.condition
        var hasElse = false
        for (var i = 0; i < root.children.length; i++) {
            var child = root.children[i]
            if (child === contentArea || child === root) continue
            if (child.toString().indexOf("Elif_QMLTYPE") >= 0 || child.hasOwnProperty("condition")) {
                if (!showContent && child.condition) {
                    showContent = true
                    child.visible = true
                    child.opacity = 1
                } else {
                    child.visible = false
                    child.opacity = 0
                }
            } else if (child.toString().indexOf("Else_QMLTYPE") >= 0 || child.className === "Else") {
                hasElse = true
                child.visible = !showContent
                child.opacity = !showContent ? 1 : 0
            }
        }
        if (!hasElse) {
            root.visible = showContent
            root.opacity = showContent ? 1 : 0
        }
        contentArea.visible = showContent && !hasElse
    }

    Component.onCompleted: { root._ready = true; root.evaluate() }
}
