//@ pragma UseQApplication
// Tray context menus (QsMenuAnchor) are platform menus and need a QApplication.

import Quickshell
import Quickshell.Io
import qs

ShellRoot {
    id: shell

    // waybar hid itself on SIGUSR1; this is the equivalent, driven by
    // `qs ipc call bar toggle`.
    property bool barVisible: true

    IpcHandler {
        target: "bar"

        function toggle(): void {
            shell.barVisible = !shell.barVisible;
        }

        function show(): void {
            shell.barVisible = true;
        }

        function hide(): void {
            shell.barVisible = false;
        }
    }

    IpcHandler {
        target: "notifications"

        function toggle(): void {
            Notifs.toggleCenter();
        }

        function clear(): void {
            Notifs.clear();
        }

        function silence(): void {
            Notifs.dnd = !Notifs.dnd;
        }
    }

    NotificationPopups {}
    NotificationCenter {}

    Variants {
        // One bar per monitor, matching waybar's `all-outputs`.
        model: Quickshell.screens

        Bar {
            visible: shell.barVisible
        }
    }
}
