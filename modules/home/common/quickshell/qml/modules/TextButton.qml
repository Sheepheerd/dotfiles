import QtQuick
import qs

Rectangle {
    id: root

    property string text: ""
    property bool highlighted: false

    signal clicked

    implicitWidth: label.implicitWidth + 20
    implicitHeight: 26
    radius: height / 2
    color: mouse.containsMouse ? Theme.hover : Theme.border
    border.width: 1
    border.color: highlighted ? Theme.subdued : Theme.hover

    Text {
        id: label

        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.width - 20)
        elide: Text.ElideRight
        text: root.text
        textFormat: Text.PlainText
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 2
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
