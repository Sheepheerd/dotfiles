import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs

// One notification, on screen as a popup or listed in the centre.
// Left click runs its default action, right click dismisses it.
Item {
    id: root

    required property var modelData
    property bool popup: false

    readonly property bool critical: modelData?.urgency === NotificationUrgency.Critical
    readonly property bool low: modelData?.urgency === NotificationUrgency.Low
    // Entries are scanned lazily and lookups do not notify, so depend on the
    // list itself to look again once the scan is done.
    readonly property var entry: DesktopEntries.applications.values.length > 0 && modelData?.desktopEntry ? DesktopEntries.heuristicLookup(modelData.desktopEntry) : null
    readonly property var actions: modelData?.actions ?? []
    readonly property var defaultAction: actions.find(action => action.identifier === "default") ?? null
    readonly property var buttons: actions.filter(action => action.identifier !== "default" && action.text !== "")

    readonly property string appName: modelData?.appName || entry?.name || "Notification"
    readonly property string icon: resolve(modelData?.image) || resolve(modelData?.appIcon) || resolve(entry?.icon)

    // Apps send a themed icon name, a path or raw pixels. Names can also arrive
    // wrapped as image://icon/; unwrapping them lets a missing one fall through
    // instead of drawing Qt's checkerboard.
    function resolve(source: var): string {
        if (!source)
            return "";
        const name = source.replace(/^image:\/\/icon\//, "");
        if (name.startsWith("/"))
            return `file://${name}`;
        return name.includes("://") ? name : Quickshell.iconPath(name, true);
    }

    function hide(): void {
        if (modelData?.transient)
            modelData.expire();
        else
            Notifs.hidePopup(modelData);
    }

    implicitHeight: card.implicitHeight

    // Keeps the notification readable until this delegate is gone.
    RetainableLock {
        object: root.modelData
        locked: true
    }

    HoverHandler {
        id: hover
    }

    // Critical ones wait for the user, and hovering holds the rest.
    Timer {
        interval: Notifs.timeout
        running: root.popup && !root.critical && !hover.hovered
        onTriggered: leave.start()
    }

    ParallelAnimation {
        running: root.popup

        NumberAnimation {
            target: card
            property: "x"
            from: 48
            to: 0
            duration: 220
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: card
            property: "opacity"
            from: 0
            to: 1
            duration: 180
        }
    }

    SequentialAnimation {
        id: leave

        NumberAnimation {
            target: card
            property: "opacity"
            to: 0
            duration: 160
        }

        ScriptAction {
            script: root.hide()
        }
    }

    Rectangle {
        id: card

        width: root.width
        implicitHeight: content.implicitHeight + 24
        radius: 12
        color: root.popup ? Theme.background : Theme.surface
        border.width: 1
        border.color: root.critical ? Theme.red : Theme.hover

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: event => {
                if (event.button === Qt.LeftButton && root.defaultAction) {
                    root.defaultAction.invoke();
                    Notifs.closeCenter();
                } else {
                    root.modelData?.dismiss();
                }
            }
        }

        Rectangle {
            id: tile

            x: 12
            y: 12
            width: 40
            height: 40
            radius: 10
            color: root.critical ? Theme.red : (root.popup ? Theme.surface : Theme.hover)

            IconImage {
                id: image

                anchors.centerIn: parent
                visible: root.icon !== ""
                implicitSize: root.modelData?.image ? 36 : 26
                source: root.icon
            }

            Text {
                anchors.centerIn: parent
                visible: !image.visible
                text: root.critical ? Icons.workspaceUrgent : Icons.bell
                color: root.critical ? Theme.onAccent : (root.low ? Theme.subdued : Theme.foreground)
                font.family: Theme.fontFamily
                font.pixelSize: 18
            }
        }

        Column {
            id: content

            anchors {
                left: tile.right
                leftMargin: 12
                right: parent.right
                rightMargin: 14
                top: parent.top
                topMargin: 12
            }
            spacing: 3

            Item {
                width: parent.width
                height: app.implicitHeight

                Text {
                    id: app

                    width: parent.width - corner.width - 8
                    elide: Text.ElideRight
                    text: root.appName
                    textFormat: Text.PlainText
                    color: root.critical ? Theme.red : Theme.subdued
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2
                }

                // The age, swapped for a close button on hover.
                Text {
                    id: corner

                    anchors.right: parent.right
                    text: hover.hovered ? Icons.close : Notifs.age(root.modelData, clock.date)
                    color: close.containsMouse ? Theme.foreground : Theme.subdued
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 2

                    MouseArea {
                        id: close

                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        onClicked: root.modelData?.dismiss()
                    }
                }
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: root.modelData?.summary ?? ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                color: Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true
            }

            Text {
                width: parent.width
                visible: text !== ""
                // <img> would let any sender make the shell fetch a URL.
                text: (root.modelData?.body ?? "").replace(/<img[^>]*>/gi, "").trim().replace(/\n/g, "<br/>")
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.popup ? 4 : 8
                elide: Text.ElideRight
                color: Theme.foreground
                linkColor: Theme.foreground
                opacity: 0.75
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
            }

            Item {
                visible: root.buttons.length > 0
                width: 1
                height: 4
            }

            Flow {
                visible: root.buttons.length > 0
                width: parent.width
                spacing: 6

                Repeater {
                    model: root.buttons

                    TextButton {
                        required property var modelData

                        width: Math.min(implicitWidth, content.width)
                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
