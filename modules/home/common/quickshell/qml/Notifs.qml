pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The notification daemon. Everything received stays in `history` until it is
// dismissed; `popups` is the subset currently on screen.
Singleton {
    id: root

    readonly property int timeout: 5000
    readonly property int maxPopups: 5
    readonly property int maxHistory: 50

    property bool dnd: false
    property bool centerOpen: false
    property var popups: []
    readonly property var history: server.trackedNotifications.values.slice().reverse()

    // Arrival times by id; the spec carries no timestamp.
    property var arrivals: ({})

    // A click on the bell while the centre is open first clears the focus grab,
    // which closes it. Without this the same click would open it again.
    property double closedAt: 0

    function toggleCenter(): void {
        if (centerOpen)
            closeCenter();
        else if (Date.now() - closedAt > 200) {
            popups = [];
            centerOpen = true;
        }
    }

    function closeCenter(): void {
        centerOpen = false;
        closedAt = Date.now();
    }

    function hidePopup(notification: var): void {
        popups = popups.filter(popup => popup && popup !== notification);
    }

    function clear(): void {
        popups = [];
        for (const notification of server.trackedNotifications.values.slice())
            notification.dismiss();
    }

    function age(notification: var, now: date): string {
        const arrived = arrivals[notification?.id];
        const minutes = arrived ? Math.floor((now.getTime() - arrived) / 60000) : 0;
        if (minutes < 1)
            return "now";
        if (minutes < 60)
            return `${minutes}m`;
        const hours = Math.floor(minutes / 60);
        return hours < 24 ? `${hours}h` : `${Math.floor(hours / 24)}d`;
    }

    NotificationServer {
        id: server

        keepOnReload: true
        persistenceSupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            notification.tracked = true;
            root.arrivals[notification.id] = Date.now();
            notification.closed.connect(() => root.hidePopup(notification));

            // Carried over from before a config reload, so already seen.
            if (notification.lastGeneration)
                return;

            const critical = notification.urgency === NotificationUrgency.Critical;
            if (critical || (!root.dnd && !root.centerOpen))
                root.popups = [notification, ...root.popups].slice(0, root.maxPopups);
            else if (notification.transient)
                notification.expire();

            const tracked = server.trackedNotifications.values;
            if (tracked.length > root.maxHistory)
                tracked[0].expire();
        }
    }
}
