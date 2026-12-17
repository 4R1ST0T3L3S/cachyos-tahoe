// Liquid Glass panel that drops from the menu bar: dark tint over Hyprland's
// blur (layer rule on namespace qs-popup), hairline rim, specular top edge,
// soft shadow. Content is placed with the default property.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: pop
    property Item anchorItem: null
    property bool alignRight: false
    property bool open: false
    property real gap: 3
    property real radius: Theme.menuRadius
    property real pad: 5
    readonly property real shadowPad: 26
    default property alias content: inner.data

    property real targetX: 0
    readonly property real winX: Math.max(0, targetX - shadowPad)

    function place() {
        if (!anchorItem) return;
        const p = anchorItem.mapToItem(null, 0, 0);
        let x = alignRight ? p.x + anchorItem.width - glass.width : p.x;
        targetX = Math.max(6, Math.min(x, (screen ? screen.width : 1920) - glass.width - 6));
    }
    onOpenChanged: if (open) place()

    visible: open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-popup"
    anchors { top: true; left: true }
    margins.left: winX
    margins.top: Theme.barHeight + gap - shadowPad / 2
    implicitWidth: (targetX - winX) + glass.width + shadowPad
    implicitHeight: glass.height + shadowPad * 1.5

    RectangularShadow {
        anchors.fill: glass
        radius: glass.radius
        blur: 26
        offset.y: 8
        color: Qt.rgba(0, 0, 0, 0.32)
    }

    Rectangle {
        id: glass
        x: pop.targetX - pop.winX
        y: pop.shadowPad / 2
        width: inner.implicitWidth + pop.pad * 2
        height: inner.implicitHeight + pop.pad * 2
        radius: pop.radius
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassRim

        // specular highlight along the top edge
        Rectangle {
            x: pop.radius; y: 0.5
            width: parent.width - pop.radius * 2; height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.3; color: Theme.glassRimTop }
                GradientStop { position: 0.7; color: Theme.glassRimTop }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Item {
            id: inner
            x: pop.pad; y: pop.pad
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
        }
    }
}
