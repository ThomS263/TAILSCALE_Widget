import QtQuick
import QtQuick.Layouts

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

    Layout.minimumWidth: 400
    Layout.preferredWidth: 500
    Layout.minimumHeight: root.showPeers ? Math.max(360, 250 + Math.min(root.maxPeers, root.peers.length) * 34) : 250
    Layout.preferredHeight: Layout.minimumHeight

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Text { text: "TAILSCALE"; color: view.textColor; font.family: "monospace"; font.pixelSize: 22; font.bold: true }
            Item { Layout.fillWidth: true }
            Text { text: root.backendState.toUpperCase(); color: root.backendState === "Running" ? view.okColor : view.errorColor; font.family: "monospace"; font.bold: true }
        }
        Text { text: "live  •  " + root.version; color: view.mutedColor; font.family: "monospace"; font.pixelSize: 10 }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.showDetails ? 94 : 58
            color: view.panelColor; border.color: view.borderColor; border.width: 1; radius: 5
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "LOCAL NODE"; color: view.accentColor; font.family: "monospace"; font.bold: true }
                    Item { Layout.fillWidth: true }
                    Text { text: root.hostName; color: view.textColor; font.family: "monospace"; elide: Text.ElideRight }
                }
                Text { Layout.fillWidth: true; text: root.tailscaleIps; color: view.textColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.showDetails; Layout.fillWidth: true; text: "backend " + root.backendState + "   relay " + root.relay; color: view.mutedColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.errorText !== ""; Layout.fillWidth: true; text: root.errorText; color: view.errorColor; font.family: "monospace"; elide: Text.ElideRight }
            }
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
                Repeater {
                    model: root.peers.slice(0, root.maxPeers)
                    delegate: RowLayout {
                        Layout.fillWidth: true
                        Text { text: modelData.state === "online" ? "●" : "○"; color: modelData.state === "online" ? view.okColor : view.mutedColor; font.family: "monospace" }
                        Text { text: modelData.name; color: view.textColor; font.family: "monospace"; Layout.preferredWidth: 120; elide: Text.ElideRight }
                        Text { visible: root.showDetails; text: modelData.relay || "direct"; color: view.mutedColor; font.family: "monospace"; Layout.fillWidth: true; elide: Text.ElideRight }
                        Text { visible: root.showDetails; text: "↓" + root.formatBytes(modelData.rx) + " ↑" + root.formatBytes(modelData.tx); color: view.textColor; font.family: "monospace" }
                    }
                }
                Text { visible: root.peers.length === 0 && root.errorText === ""; text: "no peers found"; color: view.mutedColor; font.family: "monospace" }
            }
        }
    }
}
