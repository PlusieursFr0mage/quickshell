import Quickshell
import qs.config
import qs.services

// Zone qui capte la souris : la bordure et le panneau du dock, le centre est traversé
Region {
    id: root
    x: 0
    y: 0

    property real bayWidth: 0
    property real bayHeight: 0

    Region {
        x: DockState.width
        y: BarState.height
        width: root.width - DockState.width - Theme.rightSize
        height: root.height - BarState.height - Theme.bottomSize
        intersection: Intersection.Subtract
    }
    Region {
        x: DockState.width
        y: root.height - Theme.bottomSize - root.bayHeight
        width: Math.max(0, root.bayWidth)
        height: root.bayWidth > 0 ? root.bayHeight : 0
    }
}
