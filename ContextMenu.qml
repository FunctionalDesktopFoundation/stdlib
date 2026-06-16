import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: root

    property var model: []
    property bool visible: false
    property int lifted: 0
    property int maxHeight: 320
    property int minWidth: 180
    property int maxWidth: 280

    property bool _show: false
    property var _activeSubmenu: null
    property int _hoveredIdx: -1

    signal beforeShow()
    signal afterShow()
    signal beforeHide()
    signal afterHide()
    signal itemHovered(var item, int index)
    signal triggered(var item, int index)

    function popup(posX, posY) {
        beforeShow()
        root._show = true
        root.visible = true
        root.x = posX
        root.y = posY
        root._hoveredIdx = -1
        mainList.currentIndex = -1
        ensureOnScreen()
        mainList.forceActiveFocus()
        Qt.callLater(function() { root.afterShow() })
    }

    function dismiss() {
        if (!root._show) return
        beforeHide()
        if (root._activeSubmenu) {
            root._activeSubmenu.destroy()
            root._activeSubmenu = null
        }
        root._show = false
        root.visible = false
        root._hoveredIdx = -1
        Qt.callLater(function() { root.afterHide() })
    }

    function ensureOnScreen() {
        var w = root.Window.window
        if (!w) return
        var margin = 4
        if (root.x + root.width > w.width - margin)
            root.x = w.width - root.width - margin
        if (root.x < margin)
            root.x = margin
        if (root.y + root.height > w.height - margin)
            root.y = w.height - root.height - margin
        if (root.y < margin)
            root.y = margin
    }

    function menuForIndex(idx) {
        if (idx < 0 || idx >= root.model.length) return null
        var item = root.model[idx]
        if (item && item.submenu && item.submenu.length > 0) return item.submenu
        return null
    }

    function openSubmenu(idx) {
        var sub = menuForIndex(idx)
        if (!sub) {
            if (root._activeSubmenu) {
                root._activeSubmenu.destroy()
                root._activeSubmenu = null
            }
            return
        }
        if (root._activeSubmenu) {
            root._activeSubmenu.destroy()
            root._activeSubmenu = null
        }
        var comp = Qt.createComponent("ContextMenu.qml")
        if (comp.status === Component.Ready) {
            var itemObj = root.model[idx]
            var menuX = root.width - 2
            var menuY = (idx * 26) + root.mapToItem(null, 0, 0).y - root.mapToItem(null, 0, 0).y + (idx * 26)
            var globalPos = root.mapToItem(null, 0, 0)
            root._activeSubmenu = comp.createObject(root, {
                model: sub,
                x: root.width - 2,
                y: (idx * 26) + 2,
                _show: true,
                visible: true,
                z: 999
            })
            root._activeSubmenu.dismiss.connect(function() {
                if (root._activeSubmenu) {
                    root._activeSubmenu.destroy()
                    root._activeSubmenu = null
                }
            })
            root._activeSubmenu.triggered.connect(function(item, subIdx) {
                root.dismiss()
                root.triggered(item, subIdx)
            })
        }
    }

    function closeSubmenu() {
        if (root._activeSubmenu) {
            root._activeSubmenu.destroy()
            root._activeSubmenu = null
        }
    }

    function handleKeyEvent(event) {
        if (!root._show) return false
        if (event.key === Qt.Key_Escape) {
            root.dismiss()
            return true
        }
        if (event.key === Qt.Key_Up) {
            var idx = root._hoveredIdx - 1
            while (idx >= 0 && root.model[idx] && root.model[idx].type === "separator") idx--
            if (idx >= 0) {
                root._hoveredIdx = idx
                mainList.currentIndex = idx
                mainList.positionViewAtIndex(idx, ListView.Contain)
            }
            return true
        }
        if (event.key === Qt.Key_Down) {
            var idx2 = root._hoveredIdx + 1
            while (idx2 < root.model.length && root.model[idx2] && root.model[idx2].type === "separator") idx2++
            if (idx2 < root.model.length) {
                root._hoveredIdx = idx2
                mainList.currentIndex = idx2
                mainList.positionViewAtIndex(idx2, ListView.Contain)
                var sub = menuForIndex(idx2)
                if (sub) openSubmenu(idx2)
                else closeSubmenu()
            }
            return true
        }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (root._hoveredIdx >= 0 && root._hoveredIdx < root.model.length) {
                var item = root.model[root._hoveredIdx]
                if (item && item.type !== "separator" && item.enabled !== false) {
                    if (item.submenu) {
                        openSubmenu(root._hoveredIdx)
                    } else {
                        root.triggered(item, root._hoveredIdx)
                        if (item.action) item.action()
                        root.dismiss()
                    }
                }
            }
            return true
        }
        if (event.key === Qt.Key_Left) {
            closeSubmenu()
            return true
        }
        if (event.key === Qt.Key_Right) {
            if (root._hoveredIdx >= 0) openSubmenu(root._hoveredIdx)
            return true
        }
        return false
    }

    height: Math.min(mainList.contentHeight + 8, maxHeight)
    width: Math.max(minWidth, Math.min(maxWidth, mainList.contentWidth + 8))

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: Theme.rMd
        color: Theme.palette.surfaceHigh

        layer.enabled: root.lifted > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.45)
            shadowBlur: Math.min(root.lifted * 0.1, 0.5)
            autoPaddingEnabled: true
        }

        Behavior on opacity { NumberAnimation { duration: 100 } }
    }

    ListView {
        id: mainList
        anchors.fill: parent
        anchors.margins: 2
        model: root.model
        spacing: 1
        clip: true
        interactive: contentHeight > root.maxHeight

        delegate: Item {
            id: delRoot
            width: mainList.width - 4
            implicitHeight: itemData.type === "separator" ? 12 : 26

            property var itemData: model.modelData

            Rectangle {
                anchors.fill: parent
                anchors.leftMargin: 2
                anchors.rightMargin: 2
                radius: Theme.rXs
                visible: itemData.type !== "separator"
                color: root._hoveredIdx === index ? Theme.palette.surfaceActive : "transparent"
                Behavior on color { ColorAnimation { duration: 60 } }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                spacing: Theme.spSm
                visible: itemData.type !== "separator"

                FIcon {
                    visible: itemData.checked !== undefined && itemData.checked
                    icon: "\uf00c"
                    pixelSize: Theme.fsSm
                    color: Theme.palette.accent
                    Layout.preferredWidth: 14
                }

                FIcon {
                    visible: itemData.icon !== undefined && itemData.icon !== ""
                    icon: itemData.icon || ""
                    pixelSize: Theme.fsBase
                    color: itemData.enabled === false ? Theme.palette.textDim : Theme.palette.onSurface
                    Layout.preferredWidth: 16
                    horizontalAlignment: Text.AlignHCenter
                }

                Text {
                    text: itemData.label || ""
                    font.family: Theme.fontSans
                    font.pixelSize: Theme.fsBase
                    font.weight: index === root._hoveredIdx ? Theme.fontWeightSubheader : Theme.fontWeightText
                    color: itemData.enabled === false ? Theme.palette.textDim : Theme.palette.textBright
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    Behavior on color { ColorAnimation { duration: 60 } }
                }

                Text {
                    visible: itemData.shortcut !== undefined
                    text: itemData.shortcut || ""
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fsXs
                    color: Theme.palette.textDim
                    Layout.alignment: Qt.AlignRight
                }

                FIcon {
                    visible: itemData.submenu !== undefined && itemData.submenu.length > 0
                    icon: "\u25B6"
                    pixelSize: Theme.fsXs
                    color: Theme.palette.textDim
                    Layout.alignment: Qt.AlignRight
                }
            }

            Rectangle {
                anchors { left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                height: 1; color: Theme.palette.divider
                visible: itemData.type === "separator"
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton
                onEntered: {
                    if (itemData.type === "separator") return
                    root._hoveredIdx = index
                    mainList.currentIndex = index
                    root.itemHovered(itemData, index)
                    if (itemData.submenu && itemData.submenu.length > 0)
                        root.openSubmenu(index)
                    else
                        root.closeSubmenu()
                }
                onExited: {
                    if (root._hoveredIdx === index && !itemData.submenu) {
                        var subOpen = root._activeSubmenu !== null
                        if (!subOpen) root._hoveredIdx = -1
                    }
                }
                onClicked: {
                    if (itemData.type === "separator") return
                    if (itemData.enabled === false) return
                    if (itemData.submenu && itemData.submenu.length > 0) {
                        root.openSubmenu(index)
                    } else {
                        root.triggered(itemData, index)
                        if (itemData.action) itemData.action()
                        root.dismiss()
                    }
                }
            }

            Accessible.role: itemData.type === "separator" ? Accessible.Separator : Accessible.MenuItem
            Accessible.name: itemData.label || ""
            Accessible.checked: itemData.checked || false
            Accessible.onPressAction: {
                if (itemData.type !== "separator" && itemData.enabled !== false) {
                    root.triggered(itemData, index)
                    if (itemData.action) itemData.action()
                    root.dismiss()
                }
            }
        }

        ScrollBar.vertical: ScrollBar {
            active: mainList.contentHeight > root.maxHeight
            policy: ScrollBar.AsNeeded
        }
    }

    Keys.onPressed: function(event) {
        if (handleKeyEvent(event)) event.accepted = true
    }

    on_ShowChanged: {
        if (!root._show) {
            closeSubmenu()
        }
    }

    onActiveFocusChanged: {
        if (!root.activeFocus && root._show) {
            root.dismiss()
        }
    }
}
