import QtQuick

Item {
    id: root

    property var routes: []
    property string route: ""
    property string transition: "slide"
    property int duration: 200

    clip: true

    property var _views: []

    onRoutesChanged: rebuildViews()
    Component.onCompleted: {
        rebuildViews()
        if (root.route === "" && root._views.length > 0)
            root.route = root._views[0].id
    }

    function rebuildViews() {
        var v = []
        for (var i = 0; i < root.routes.length; i++) {
            var r = root.routes[i]
            if (typeof r === "string") {
                v.push({ id: r, component: null })
            } else {
                v.push({ id: r.path || r.route || r.id || "", component: r.component || null })
            }
        }
        root._views = v
    }

    on_ViewsChanged: if (router) router.views = root._views

    ViewRouter {
        id: router
        anchors.fill: parent
        views: root._views
        currentView: root.route
        transition: root.transition
        duration: root.duration
        clipContent: true
        onCurrentViewChanged: {
            if (root.route !== router.currentView)
                root.route = router.currentView
        }
    }
}
