import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.modules

// Full-height but click-through everywhere except the cards, so the surface
// never has to resize while they animate.
PanelWindow {
    visible: Notifs.popups.length > 0

    WlrLayershell.namespace: "quickshell-notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Normal

    anchors {
        top: true
        right: true
        bottom: true
    }

    implicitWidth: Theme.cardWidth + Theme.cardGap * 2
    color: "transparent"
    mask: Region {
        item: column
    }

    Column {
        id: column

        x: Theme.cardGap
        y: Theme.cardGap
        width: Theme.cardWidth
        spacing: Theme.cardGap

        move: Transition {
            NumberAnimation {
                property: "y"
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            model: ScriptModel {
                values: Notifs.popups
            }

            NotificationCard {
                width: column.width
                popup: true
            }
        }
    }
}
