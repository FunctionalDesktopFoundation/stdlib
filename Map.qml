import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF

Item {
    id: root

    property var items: []
    property string as: "item"
    property string key: ""
    property Component delegate: null

    default property alias content: fallbackArea.data

    clip: true

    property var _items: []

    onItemsChanged: rebuild()
    onDelegateChanged: rebuild()

    function rebuild() {
        for (var i = 0; i < root._items.length; i++) {
            if (root._items[i]) root._items[i].destroy()
        }
        root._items = []
        if (!root.delegate || !root.items) return
        for (var i = 0; i < root.items.length; i++) {
            var itemData = root.items[i]
            var ctx = ({})
            ctx[root.as] = itemData
            ctx["index"] = i

            var item = root.delegate.createObject(root, {
                modelData: itemData,
                index: i
            })
            if (item) {

                if (item.hasOwnProperty(root.as))
                    item[root.as] = itemData
                root._items.push(item)
            }
        }
    }

    Item { id: fallbackArea; anchors.fill: parent; visible: !root.delegate && root.items && root.items.length > 0 }
}
