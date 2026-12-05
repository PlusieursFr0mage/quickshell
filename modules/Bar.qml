import QtQuick
import qs.config
import qs.services

Item {
    id: root
    property string screenName: ""
    property bool searchActive: false

    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: Theme.topSize

    BarWorkspaces {
        id: barworkspaces
        anchors.leftMargin: 6
        screenName: root.screenName
        anchors.left: barstats.right
        anchors.verticalCenter: parent.verticalCenter
    }

    BarStats {
	    id: barstats
        anchors.left: parent.left
        anchors.leftMargin: Theme.barStatsMarginLeft
        anchors.verticalCenter: parent.verticalCenter
    }

    BarFocus {
        id: barfocus
        anchors.leftMargin: 6
        anchors.left: searchBar.right
        anchors.verticalCenter: parent.verticalCenter
    }

    BarBattery {
        id: battery
        anchors.right: parent.right
        anchors.rightMargin: Theme.barBatteryMarginRight
        anchors.verticalCenter: parent.verticalCenter
    }

    BarNetwork {
        id: network
        anchors.right: battery.left
        anchors.rightMargin: Theme.barNetworkGap
        anchors.verticalCenter: parent.verticalCenter
    }

    BarMedia {
        anchors.right: network.left
        anchors.rightMargin: Theme.barMediaMarginRight
        anchors.verticalCenter: parent.verticalCenter
    }

    BarObs {
        id: obs
        anchors.leftMargin: 6
        anchors.left: barworkspaces.right
        anchors.verticalCenter: parent.verticalCenter
    }

    BarSearch {
        id: searchBar
        screenName: root.screenName
        active: root.searchActive
        anchors.left: obs.right
        anchors.leftMargin: 34
        anchors.verticalCenter: parent.verticalCenter
    }
}
