import Quickshell
import qs.config

// Cercle soustrait de la zone floutée : forme un coin intérieur arrondi
Region {
    shape: RegionShape.Ellipse
    width: Theme.radius * 2
    height: Theme.radius * 2
    intersection: Intersection.Subtract
}
