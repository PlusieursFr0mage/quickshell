import Quickshell
import qs.config
import qs.services

// Zone floutée : tout l'écran moins la zone centrale aux coins arrondis,
// plus la liste de résultats de la recherche
Region {
    id: root
    x: 0
    y: 0

    // Rectangle de la liste de résultats (taille nulle quand elle est cachée)
    property rect dropdown: Qt.rect(0, 0, 0, 0)

    readonly property real innerRight: width - Theme.rightSize
    readonly property real innerBottom: height - Theme.bottomSize
    readonly property real diameter: Theme.radius * 2

    // Centre, en deux rectangles qui laissent la place aux coins
    Region {
        x: DockState.width + Theme.radius
        y: BarState.height
        width: root.innerRight - DockState.width - root.diameter
        height: root.innerBottom - BarState.height
        intersection: Intersection.Subtract
    }
    Region {
        x: DockState.width
        y: BarState.height + Theme.radius
        width: root.innerRight - DockState.width
        height: root.innerBottom - BarState.height - root.diameter
        intersection: Intersection.Subtract
    }

    // Les 4 coins
    CornerCut {
        x: DockState.width
        y: BarState.height
    }
    CornerCut {
        x: root.innerRight - root.diameter
        y: BarState.height
    }
    CornerCut {
        x: DockState.width
        y: root.innerBottom - root.diameter
    }
    CornerCut {
        x: root.innerRight - root.diameter
        y: root.innerBottom - root.diameter
    }

    // Liste de résultats
    Region {
        x: root.dropdown.x
        y: root.dropdown.y
        width: root.dropdown.width
        height: root.dropdown.height
        radius: Theme.menuRadius
    }
}
