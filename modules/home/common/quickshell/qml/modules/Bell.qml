import QtQuick
import qs

// Left click opens the notification centre, right click silences popups.
Item {
    id: root

    readonly property int count: Notifs.history.length

    implicitWidth: label.implicitWidth + Theme.margin * 2 + 10
    implicitHeight: Theme.barHeight

    Text {
        id: label

        anchors.centerIn: parent
        text: {
            const icon = Notifs.dnd ? Icons.bellOff : Icons.bell;
            return root.count > 0 ? `${icon} ${root.count}` : icon;
        }
        color: root.count > 0 && !Notifs.dnd ? Theme.foreground : Theme.subdued
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.RightButton)
                Notifs.dnd = !Notifs.dnd;
            else
                Notifs.toggleCenter();
        }
    }

    Tooltip {
        anchorItem: root
        shown: mouse.containsMouse && !Notifs.centerOpen
        content: Notifs.dnd ? "Notifications silenced" : `${root.count} notification${root.count === 1 ? "" : "s"}`
    }
}
