import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FDF

Item {
    id: root

    property var condition: null
    property var fallback: null
    property int delay: 300
    property alias progressBar: progressItem

    default property alias content: contentArea.data

    signal loaded()
    signal timedOut()

    property bool _ready: false
    property bool _timedOut: false

    signal resolved()
    signal rejected()

    function resolve(value) {
        root._ready = true
        root.resolved()
        root.loaded()
    }

    function reject(reason) {
        root._timedOut = true
        root.rejected()
        root.timedOut()
    }

    onConditionChanged: {
        root._ready = false
        root._timedOut = false
        delayAnim.stop()
        evaluateCondition()
    }

    function evaluateCondition() {
        if (root.condition === null || root.condition === undefined) {
            root._ready = true
            root.loaded()
            return
        }
        if (typeof root.condition === "boolean") {
            if (root.condition) {
                root._ready = true
                root.loaded()
            }
            return
        }
        if (typeof root.condition === "function") {
            try {
                var result = root.condition()
                if (result === true || result === null || result === undefined) {
                    root._ready = true
                    root.loaded()
                }
            } catch(e) {
                console.warn("Suspense condition error:", e)
            }
            return
        }
        root._ready = true
        root.loaded()
    }

    Connections {
        target: typeof root.condition === "object" && root.condition ? root.condition : null
        function onDoneChanged() {
            if (root.condition && root.condition.done) {
                root._ready = true
                root.loaded()
            }
        }
        function onChanged() {
            if (!root._ready) evaluateCondition()
        }
    }

    SequentialAnimation {
        id: delayAnim
        PauseAnimation { duration: root.delay }
        onFinished: { if (!root._ready) { root._timedOut = true; root.timedOut() } }
    }

    Item {
        id: contentArea
        anchors.fill: parent
        visible: root._ready
        opacity: root._ready ? 1 : 0
        clip: true
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    Item {
        id: fallbackArea
        anchors.fill: parent
        visible: !root._ready && root._timedOut
        opacity: (!root._ready && root._timedOut) ? 1 : 0
        clip: true

        Loader {
            anchors.fill: parent
            sourceComponent: root.fallback
            active: root.fallback !== null
        }
    }

    Item {
        id: progressArea
        anchors.fill: parent
        visible: !root._ready && !root._timedOut
        opacity: (!root._ready && !root._timedOut) ? 1 : 0

        ColumnLayout {
            id: progressItem
            anchors.centerIn: parent
            spacing: Theme.spMd
            width: Math.min(parent.width * 0.5, 200)

            FIcon {
                icon: "\uf021"
                pixelSize: Theme.fs4xl
                color: Theme.palette.textDim
                Layout.alignment: Qt.AlignHCenter
            }

            ProgressBar {
                Layout.fillWidth: true
                indeterminate: true
                height_: 3
                trackColor: Theme.palette.surfaceActive
                fillColor: Theme.palette.accent
            }

            Text {
                text: "Loading..."
                font.pixelSize: Theme.fsSm
                font.family: Theme.fontSans
                color: Theme.palette.textDim
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    Component.onCompleted: {
        evaluateCondition()
        if (!root._ready) {
            delayAnim.restart()
        }
    }
}
