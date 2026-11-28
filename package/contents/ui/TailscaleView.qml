import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls

Rectangle {
    id: view
    color: "transparent"
    property color panelColor: Qt.rgba(0.06, 0.08, 0.11, root.panelOpacity / 100)
    property color borderColor: Qt.rgba(0.35, 0.55, 0.75, root.borderOpacity / 100)
    property color textColor: "#e6edf7"
    property color mutedColor: "#9aa9bd"
    property color accentColor: root.colorScheme === 1 ? "#7ee787" : root.colorScheme === 2 ? "#cba6f7" : root.colorScheme === 3 ? "#f2cc60" : "#5aa7ff"
    property color okColor: "#7ee787"
    property color warningColor: "#f2cc60"
    property color errorColor: "#ff7b72"
    property int rowHeight: root.rowDensity === 1 ? 22 : 28

    function fontSize(base) { return Math.round(base * root.fontScale / 100) }

    Layout.minimumWidth: root.viewMode === 1 ? 320 : 400
    Layout.preferredWidth: root.viewMode === 1 ? 380 : 500
    Layout.minimumHeight: root.viewMode === 1 ? 220 : (root.showPeers ? Math.max(340, 260 + Math.min(root.maxPeers, root.filteredPeers().length) * (view.rowHeight + 2)) : 260)
    Layout.preferredHeight: Layout.minimumHeight

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.contentSpacing + 4
        spacing: root.viewMode === 1 ? Math.max(2, root.contentSpacing - 3) : root.contentSpacing

        RowLayout {
            Layout.fillWidth: true
            Image {
                Layout.preferredWidth: view.fontSize(24)
                Layout.preferredHeight: view.fontSize(24)
                source: Qt.resolvedUrl("../images/tailscale.svg")
                sourceSize.width: 48
                sourceSize.height: 48
                fillMode: Image.PreserveAspectFit
                mipmap: true
            }
            Text {
                visible: root.viewMode === 0
                text: "TAILSCALE"
                color: view.textColor
                font.family: "monospace"
                font.pixelSize: view.fontSize(13)
                font.bold: true
            }
            Controls.ToolButton {
                visible: root.viewMode === 0
                text: "ADMIN"
                onClicked: root.openAdminConsole()
                Accessible.name: "Open Tailscale admin console"
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.text: "Open the Tailscale device administration page"
            }
            Item { Layout.fillWidth: true }
            Text { text: root.backendState.toUpperCase(); color: root.backendState === "Running" ? view.okColor : view.errorColor; font.family: "monospace"; font.pixelSize: view.fontSize(13); font.bold: true }
        }
        Text { visible: root.viewMode === 0 && root.showVersion; text: "live  •  " + root.version + "  •  updated " + root.updateAgeLabel(); color: view.mutedColor; font.family: "monospace"; font.pixelSize: view.fontSize(10) }

        Rectangle {
            visible: root.showLocalNode
            Layout.fillWidth: true
            Layout.preferredHeight: root.viewMode === 1 ? 64 : (root.showDetails ? 112 : 58)
            color: view.panelColor; border.color: view.borderColor; border.width: root.borderOpacity > 0 ? 1 : 0; radius: root.cornerRadius
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "LOCAL NODE"; color: view.accentColor; font.family: "monospace"; font.pixelSize: view.fontSize(13); font.bold: true }
                    Item { Layout.fillWidth: true }
                    Text { text: root.privacyMode ? "private node" : root.hostName; color: view.textColor; font.family: "monospace"; font.pixelSize: view.fontSize(13); elide: Text.ElideRight }
                }
                Text { visible: root.showIps && !root.privacyMode && root.viewMode === 0; Layout.fillWidth: true; text: root.tailscaleIps; color: view.textColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.showDetails && root.viewMode === 0; Layout.fillWidth: true; text: "tailnet " + (root.privacyMode ? "private" : root.tailnetName) + "   TUN " + (root.tunEnabled ? "on" : "off") + (root.exitNodeActive ? "   EXIT NODE" : ""); color: root.tunEnabled ? view.mutedColor : view.errorColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.showDetails && root.showRelay && root.viewMode === 0; Layout.fillWidth: true; text: "backend " + root.backendState + "   home DERP " + root.relay; color: view.mutedColor; font.family: "monospace"; elide: Text.ElideRight }
                Text { visible: root.errorText !== ""; Layout.fillWidth: true; text: root.errorText; color: view.errorColor; font.family: "monospace"; elide: Text.ElideRight }
            }
        }

        Rectangle {
            visible: root.showHealth && root.healthText !== "" && root.viewMode === 0
            Layout.fillWidth: true; Layout.preferredHeight: 42
            color: Qt.rgba(0.35, 0.24, 0.04, root.panelOpacity / 100); border.color: view.warningColor; border.width: root.borderOpacity > 0 ? 1 : 0; radius: root.cornerRadius
            Text { anchors.fill: parent; anchors.margins: 8; text: "⚠ " + root.healthText; color: view.warningColor; font.family: "monospace"; font.pixelSize: view.fontSize(10); elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter }
        }

        Rectangle {
            visible: root.showPeers
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: view.panelColor; border.color: view.borderColor; border.width: root.borderOpacity > 0 ? 1 : 0; radius: root.cornerRadius; clip: true
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 10; spacing: 4
                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "PEERS"; color: view.accentColor; font.family: "monospace"; font.pixelSize: view.fontSize(13); font.bold: true }
                    Item { Layout.fillWidth: true }
                    Text { text: root.peers.filter(function(peer) { return peer.state === "online" }).length + " online / " + root.peers.length; color: view.mutedColor; font.family: "monospace"; font.pixelSize: view.fontSize(13) }
                }
                RowLayout {
                    visible: root.viewMode === 0
                    Layout.fillWidth: true
                    Controls.CheckBox {
                        text: i18n("Favorites only")
                        checked: root.favoritesOnly
                        onToggled: root.setFavoritesOnly(checked)
                    }
                    Item { Layout.fillWidth: true }
                    Text { text: root.peerActionStatus; color: view.mutedColor; font.family: "monospace"; elide: Text.ElideRight }
                }
                Controls.TextField {
                    visible: root.viewMode === 0 && root.showSearch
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
                                height: view.rowHeight
                                RowLayout {
                                    anchors.fill: parent
                                    Controls.ToolButton {
                                        Layout.preferredWidth: 24
                                        Layout.preferredHeight: 24
                                        text: root.isFavorite(modelData.name) ? "★" : "☆"
                                        onClicked: root.toggleFavorite(modelData.name)
                                        Accessible.name: root.isFavorite(modelData.name) ? i18n("Remove %1 from favorites", root.displayName(modelData, index)) : i18n("Add %1 to favorites", root.displayName(modelData, index))
                                        Controls.ToolTip.visible: hovered
                                        Controls.ToolTip.text: root.isFavorite(modelData.name) ? i18n("Remove favorite") : i18n("Pin favorite")
                                    }
                                    Text { text: modelData.state === "online" ? "●" : "○"; color: modelData.state === "online" ? view.okColor : view.mutedColor; font.family: "monospace" }
                                    Text { text: root.displayName(modelData, index); color: view.textColor; font.family: "monospace"; font.pixelSize: view.fontSize(root.rowDensity === 1 ? 11 : 13); Layout.preferredWidth: root.viewMode === 1 ? 110 : 130; elide: Text.ElideRight }
                                    Text { visible: root.showDetails && root.showRelay; text: root.connectionLabel(modelData); color: modelData.directAddress !== "" ? view.okColor : modelData.state === "online" ? view.warningColor : view.mutedColor; font.family: "monospace"; font.bold: modelData.state === "online"; Layout.fillWidth: true; elide: Text.ElideRight }
                                    Text { visible: root.showLastSeen && modelData.state !== "online" && root.viewMode === 0; text: root.lastSeenLabel(modelData.lastSeen); color: view.mutedColor; font.family: "monospace"; font.pixelSize: view.fontSize(11) }
                                    Text { visible: modelData.latency >= 0 && root.viewMode === 0; text: modelData.latency.toFixed(0) + " ms"; color: modelData.latency < 80 ? view.okColor : modelData.latency < 200 ? view.warningColor : view.errorColor; font.family: "monospace" }
                                    Text { visible: root.showDetails && root.showTraffic && root.viewMode === 0; text: "↓" + root.formatBytes(modelData.rxRate) + "/s ↑" + root.formatBytes(modelData.txRate) + "/s"; color: view.textColor; font.family: "monospace" }
                                    Text { visible: modelData.exitNodeOption && root.viewMode === 0; text: "EXIT"; color: view.warningColor; font.family: "monospace"; font.bold: true }
                                    Controls.ToolButton { visible: root.viewMode === 0; Layout.preferredWidth: 26; text: "⧉"; onClicked: root.copyPeerIp(modelData); Accessible.name: i18n("Copy IP address for %1", root.displayName(modelData, index)); Controls.ToolTip.visible: hovered; Controls.ToolTip.text: i18n("Copy IP") }
                                    Controls.ToolButton { visible: root.viewMode === 0; Layout.preferredWidth: 26; text: "↗"; onClicked: root.pingPeer(modelData); Accessible.name: i18n("Ping %1", root.displayName(modelData, index)); Controls.ToolTip.visible: hovered; Controls.ToolTip.text: i18n("Ping peer") }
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
