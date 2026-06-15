import QtQuick
import FDF

Item {
    id: root

    property var model: []
    property Component delegate: null
    property int columnCount: 2
    property int columnWidth: 0
    property int spacing: Theme.spMd
    property real contentHeight: 0

    clip: true

    property var _columnHeights: []
    property int _cols: 1

    onModelChanged: Qt.callLater(relayout)
    onDelegateChanged: Qt.callLater(relayout)
    onColumnCountChanged: Qt.callLater(relayout)
    onColumnWidthChanged: Qt.callLater(relayout)
    onSpacingChanged: Qt.callLater(relayout)
    onWidthChanged: Qt.callLater(relayout)

    function clear() {
        var kids = contentContainer.children
        for (var i = kids.length - 1; i >= 0; i--) {
            var child = kids[i]
            if (child && child.parent === contentContainer) {
                child.parent = null
                child.destroy()
            }
        }
        _columnHeights = []
        contentHeight = 0
    }

    function relayout() {
        clear()

        if (!delegate || !model || model.length === 0) return

        _cols = columnWidth > 0
            ? Math.max(1, Math.floor((width + spacing) / (columnWidth + spacing)))
            : columnCount

        var itemWidth = columnWidth > 0
            ? columnWidth
            : (width - (_cols - 1) * spacing) / _cols

        for (var i = 0; i < _cols; i++)
            _columnHeights[i] = 0

        for (var idx = 0; idx < model.length; idx++) {
            var col = 0
            var minH = _columnHeights[0]
            for (var c = 1; c < _cols; c++) {
                if (_columnHeights[c] < minH) {
                    minH = _columnHeights[c]
                    col = c
                }
            }

            var item = delegate.createObject(contentContainer, {
                x: col * (itemWidth + spacing),
                y: _columnHeights[col],
                width: itemWidth,
                modelData: model[idx],
                index: idx
            })

            if (item) {
                _columnHeights[col] += item.implicitHeight + spacing
            }
        }

        contentHeight = _columnHeights.reduce(function(a, b) { return Math.max(a, b) }, 0)
    }

    Item {
        id: contentContainer
        anchors.fill: parent
    }
}
