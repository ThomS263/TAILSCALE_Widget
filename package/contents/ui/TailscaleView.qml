import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

Rectangle {
    id: view
    color: "transparent"
    property color panelColor: Qt.rgba(0.06, 0.08, 0.11, 0.82)
    property color borderColor: Qt.rgba(0.35, 0.55, 0.75, 0.30)
    property color textColor: "#e6edf7"
    property color mutedColor: "#9aa9bd"
    property color accentColor: "#5aa7ff"
    property color okColor: "#7ee787"
    property color warningColor: "#f2cc60"
    property color errorColor: "#ff7b72"

    Layout.minimumWidth: root.viewMode === 1 ? 320 : 400
    Layout.preferredWidth: root.viewMode === 1 ? 380 : 500
    Layout.minimumHeight: root.viewMode === 1 ? 220 : (root.showPeers ? Math.max(380, 280 + Math.min(root.maxPeers, root.filteredPeers().length) * 34) : 280)
    Layout.preferredHeight: Layout.minimumHeight

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: root.viewMode === 1 ? 5 : 8

        RowLayout {
            Layout.fillWidth: true
            Text { text: "TAILSCALE"; color: view.textColor; font.family: "monospace"; font.pixelSize: root.viewMode === 1 ? 17 : 22; font.bold: true }
            Item { Layout.fillWidth: true }
            Text { text: root.backendState.toUpperCase(); color: root.backendState === "Running" ? view.okColor : view.errorColor; font.family: "monospace"; font.bold: true }
        }
        Text { visible: root.viewMode === 0; text: "live  •  " + root.version; color: view.mutedColor; font.family: "monospace"; font.pixelSize: 10 }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.viewMode === 1 ? 64 : (root.showDetails ? 112 : 58)
            color: view.panelColor; border.color: view.borderColor; border.width: 1; radius: 5
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "LOCAL NODE"; color: view.accentColor; font.family: "monospace"; font.bold: true }
                    Item { Layout.fillWidth: true }
                    Text { text: root.privacyMode ? "private node" : root.hostName; color: view.textColor; font.family: "monospace"; elide: Text.ElideRight }
                }
                Text { visible: root.showIps && !root.privacyMode && root.viewMode === 0; Layout.fillWidth: true; text: root.tailscaleIps; color: view.textColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.showDetails && root.viewMode === 0; Layout.fillWidth: true; text: "tailnet " + (root.privacyMode ? "private" : root.tailnetName) + "   TUN " + (root.tunEnabled ? "on" : "off") + (root.exitNodeActive ? "   EXIT NODE" : ""); color: root.tunEnabled ? view.mutedColor : view.errorColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.showDetails && root.showRelay && root.viewMode === 0; Layout.fillWidth: true; text: "backend " + root.backendState + "   home DERP " + root.relay; color: view.mutedColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.errorText !== ""; Layout.fillWidth: true; text: root.errorText; color: view.errorColor; font.family: "monospace"; elide: Text.ElideRight }
            }
        }

        Rectangle {
            visible: root.healthText !== "" && root.viewMode === 0
            Layout.fillWidth: true; Layout.preferredHeight: 42
            color: Qt.rgba(0.35, 0.24, 0.04, 0.55); border.color: view.warningColor; border.width: 1; radius: 5
            Text { anchors.fill: parent; anchors.margins: 8; text: "⚠ " + root.healthText; color: view.warningColor; font.family: "monospace"; font.pixelSize: 10; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter }
        }

        Rectangle {
            visible: root.showPeers
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: view.panelColor; border.color: view.borderColor; border.width: 1; radius: 5; clip: true
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "PEERS"; color: view.accentColor; font.family: "monospace"; font.bold: true }
                    Item { Layout.fillWidth: true }
                    Text { text: root.peers.filter(function(peer) { return peer.state === "online" }).length + " online / " + root.peers.length; color: view.mutedColor; font.family: "monospace" }
                }
                Controls.TextField {
                    visible: root.viewMode === 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    placeholderText: "Search name or OS"
                    text: root.processFilter
                    onTextChanged: root.processFilter = text
                }
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Column {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        spacing: 2
                        Repeater {
                            model: root.filteredPeers().slice(0, root.viewMode === 1 ? Math.min(3, root.maxPeers) : root.maxPeers)
                            delegate: Item {
                                width: parent.width
                                height: 28
                                RowLayout {
                                    anchors.fill: parent
                                    Text { text: modelData.state === "online" ? "●" : "○"; color: modelData.state === "online" ? view.okColor : view.mutedColor; font.family: "monospace" }
                                    Text { text: root.displayName(modelData, index); color: view.textColor; font.family: "monospace"; Layout.preferredWidth: root.viewMode === 1 ? 110 : 130; elide: Text.ElideRight }
                                    Text { visible: root.showDetails && root.showRelay; text: root.connectionLabel(modelData); color: modelData.directAddress !== "" ? view.okColor : view.mutedColor; font.family: "monospace"; Layout.fillWidth: true; elide: Text.ElideRight }
                                    Text { visible: modelData.latency >= 0 && root.viewMode === 0; text: modelData.latency.toFixed(0) + " ms"; color: modelData.latency < 80 ? view.okColor : modelData.latency < 200 ? view.warningColor : view.errorColor; font.family: "monospace" }
                                    Text { visible: root.showDetails && root.showTraffic && root.viewMode === 0; text: "↓" + root.formatBytes(modelData.rxRate) + "/s ↑" + root.formatBytes(modelData.txRate) + "/s"; color: view.textColor; font.family: "monospace" }
                                    Text { visible: modelData.exitNodeOption && root.viewMode === 0; text: "EXIT"; color: view.warningColor; font.family: "monospace"; font.bold: true }
                                }
                            }
                        }
                    }
                }
                Text { visible: root.peers.length === 0 && root.errorText === ""; text: "no peers found"; color: view.mutedColor; font.family: "monospace" }
            }
        }
    }
}
