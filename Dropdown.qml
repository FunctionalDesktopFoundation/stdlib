import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string label: ""
    property var model: []
    property int currentIndex: -1
    property string currentText: currentIndex >= 0 && currentIndex < model.length ? model[currentIndex] : ""
    property string placeholder: "Select..."
    property int popupWidth: width
    property int popupMaxHeight: 200

    property color bgColor: Theme.palette.dropdown
    property color hoverColor: Theme.palette.dropdownHover
    property color textColor: Theme.palette.dropdownText
    property color textDimColor: Theme.palette.dropdownTextDim
    property color borderColor: Theme.palette.dropdownBorder
    property color accentColor: Theme.palette.accent

    signal activated(int index)

    implicitWidth: 160
    implicitHeight: 28

    Rectangle {
        id: trigger
        anchors.fill: parent
        radius: Theme.rSm
        color: mouse.containsMouse ? Qt.lighter(root.bgColor, 1.2) : root.bgColor
        border.color: root.borderColor
        border.width: 1

        Behavior on color { ColorAnimation { duration: 80 } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 4
            spacing: 4

            Text {
                text: root.currentText !== "" ? root.currentText : root.placeholder
                font.pixelSize: Theme.fsBase
                font.family: Theme.fontSans
                color: root.currentText !== "" ? root.textColor : root.textDimColor
                elide: Text.ElideRight
                Layout.fillWidth: true
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                text: "\u25BE"
                font.pixelSize: Theme.fsSm
                color: root.textDimColor
                verticalAlignment: Text.AlignVCenter
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: popup.open()
        }
    }

    Window {
        id: popup
        width: root.popupWidth
        height: Math.min(listView.implicitHeight + 8, root.popupMaxHeight)
        flags: Qt.Popup | Qt.FramelessWindowHint | Qt.NoDropShadowWindowHint
        color: "transparent"
        transientParent: root.Window.window
        x: root.mapToGlobal(0, 0).x
        y: root.mapToGlobal(0, 0).y + root.height + 2

        Rectangle {
            anchors.fill: parent
            radius: Theme.rSm
            color: root.bgColor
            border.color: root.borderColor
            border.width: 1

            ListView {
                id: listView
                anchors.fill: parent
                anchors.margins: 2
                model: root.model
                spacing: 1
                clip: true

                delegate: Rectangle {
                    width: listView.width - 4
                    implicitHeight: 28
                    radius: Theme.rXs
                    color: root.currentIndex === index ? root.accentColor
                         : delMouse.containsMouse ? root.hoverColor
                         : "transparent"

                    Behavior on color { ColorAnimation { duration: 60 } }

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        text: modelData
                        font.pixelSize: Theme.fsBase
                        font.family: Theme.fontSans
                        color: root.currentIndex === index ? root.accentColor
                             : root.textColor
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        Behavior on color { ColorAnimation { duration: 60 } }
                    }

                    MouseArea {
                        id: delMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.currentIndex = index
                            root.currentText = modelData
                            root.activated(index)
                            popup.close()
                        }
                    }
                }
            }
        }

        onActiveChanged: {
            if (!active) close()
        }
    }
}
