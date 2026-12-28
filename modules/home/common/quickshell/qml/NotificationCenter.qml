import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs
import qs.modules

// Everything not yet dismissed, dropped down under the bell.
PanelWindow {
    id: root

    readonly property int padding: 12
    readonly property int maxListHeight: (screen?.height ?? 800) * 0.7

    visible: Notifs.centerOpen

    WlrLayershell.namespace: "quickshell-notification-center"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Normal

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.cardGap
        right: Theme.cardGap
    }

    implicitWidth: Theme.cardWidth + padding * 2
    implicitHeight: header.height + body.height + padding * 3
    color: "transparent"

    // Click anywhere else to close.
    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: Notifs.closeCenter()
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.pillRadius
        color: Theme.background
        border.width: 1
        border.color: Theme.hover

        Item {
            id: header

            x: root.padding
            y: root.padding
            width: Theme.cardWidth
            height: 28

            Text {
                x: 4
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                TextButton {
                    text: Notifs.dnd ? `${Icons.bellOff} Silenced` : `${Icons.bell} Silence`
                    highlighted: Notifs.dnd
                    onClicked: Notifs.dnd = !Notifs.dnd
                }

                TextButton {
                    visible: Notifs.history.length > 0
                    text: "Clear all"
                    onClicked: Notifs.clear()
                }
            }
        }

        Flickable {
            id: body

            x: root.padding
            y: header.y + header.height + root.padding
            width: Theme.cardWidth
            height: Notifs.history.length > 0 ? Math.min(list.implicitHeight, root.maxListHeight) : 72
            contentHeight: list.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Column {
                id: list

                width: parent.width
                spacing: 8

                Repeater {
                    model: ScriptModel {
                        values: Notifs.history
                    }

                    NotificationCard {
                        width: list.width
                    }
                }
            }
        }

        Text {
            visible: Notifs.history.length === 0
            anchors.centerIn: body
            text: "Nothing new"
            color: Theme.subdued
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }
}
