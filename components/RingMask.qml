import Quickshell
import qs.config
import qs.services

// Zone qui capte la souris : la bordure uniquement, le centre est traversé
Region {
    id: root
    x: 0
    y: 0

    Region {
        x: DockState.width
        y: BarState.height
        width: root.width - DockState.width - Theme.rightSize
        height: root.height - BarState.height - Theme.bottomSize
        intersection: Intersection.Subtract
    }
}
