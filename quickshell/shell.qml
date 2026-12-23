import Quickshell
import qs.modules

Variants {
    model: Quickshell.screens

    Frame {
        required property var modelData
        screen: modelData
    }
}
