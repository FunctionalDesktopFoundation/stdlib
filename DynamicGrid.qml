import QtQuick
import FDF

Item {
    id: root

    property var model: []
    property Component delegate: null
    property int columns: 0
    property int preferredItemWidth: 200
    property int preferredItemHeight: 0
    property int spacing: Theme.spMd
    property real contentHeight: 0

    clip: true

    onModelChanged: Qt.callLater(relayout)
    onDelegateChanged: Qt.callLater(relayout)
    onColumnsChanged: Qt.callLater(relayout)
    onPreferredItemWidthChanged: Qt.callLater(relayout)
    onWidthChanged: Qt.callLater(relayout)

    function clear() {
        for (var i = contentContainer.children.length - 1; i >= 0; i--) {
            contentContainer.children[i].destroy()
        }
        contentHeight = 0
    }

    function relayout() {
        clear()
        if (!delegate || !model || model.length === 0) return

        var cols = columns > 0
            ? columns
            : Math.max(1, Math.floor((width + spacing) / (preferredItemWidth + spacing)))

        var itemWidth = (width - (cols - 1) * spacing) / cols

        for (var idx = 0; idx < model.length; idx++) {
            var row = Math.floor(idx / cols)
            var col = idx % cols

            var item = delegate.createObject(contentContainer, {
                x: col * (itemWidth + spacing),
                y: row * (preferredItemHeight > 0 ? preferredItemHeight + spacing : spacing),
                width: itemWidth,
                height: preferredItemHeight > 0 ? preferredItemHeight : implicitHeight
            })

            if (item) {
                if (item.hasOwnProperty("modelData"))
                    item.modelData = model[idx]
                if (item.hasOwnProperty("index"))
                    item.index = idx
            }
        }

        var rows = Math.ceil(model.length / cols)
        contentHeight = rows > 0
            ? rows * (preferredItemHeight > 0 ? preferredItemHeight + spacing : spacing + 100)
            : 0
    }

    Item {
        id: contentContainer
        anchors.fill: parent
    }
}
