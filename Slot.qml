import QtQuick


Item {
    id: root
    clip: false
    implicitWidth: slotLoader.implicitWidth
    implicitHeight: slotLoader.implicitHeight


    property string name: ""

    property var component: null

    property var props: ({})

    default property alias __unused: slotLoader.sourceComponent

    Loader {
        id: slotLoader
        anchors.fill: parent
        active: root.component != null
        sourceComponent: root.component
        onLoaded: {
            if (root.props && item) {
                var keys = Object.keys(root.props)
                for (var i = 0; i < keys.length; i++)
                    item[keys[i]] = root.props[keys[i]]
            }
        }
    }
}
