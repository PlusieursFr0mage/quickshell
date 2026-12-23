import Quickshell
import qs.config

// Zone qui capte la souris : la bordure uniquement, le centre est traversé
Region {
    id: root
    x: 0
    y: 0

    Region {
        x: Theme.leftSize
        y: Theme.topSize
        width: root.width - Theme.leftSize - Theme.rightSize
        height: root.height - Theme.topSize - Theme.bottomSize
        intersection: Intersection.Subtract
    }
}
