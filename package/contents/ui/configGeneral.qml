import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    implicitWidth: 520
    implicitHeight: 300
    property string title: ""
    property alias cfg_updateInterval: updateInterval.value
    property alias cfg_showPeers: showPeers.checked
    property alias cfg_showDetails: showDetails.checked
    property alias cfg_maxPeers: maxPeers.value
    property alias cfg_privacyMode: privacyMode.checked
    property alias cfg_showTraffic: showTraffic.checked
    property alias cfg_showIps: showIps.checked
    property alias cfg_showRelay: showRelay.checked
    property alias cfg_peerSort: peerSort.currentIndex
    property alias cfg_viewMode: viewMode.currentIndex
    property alias cfg_enableLatency: enableLatency.checked
    property alias cfg_panelOpacity: panelOpacity.value
    property alias cfg_borderOpacity: borderOpacity.value
    property alias cfg_cornerRadius: cornerRadius.value
    property alias cfg_fontScale: fontScale.value
    property alias cfg_contentSpacing: contentSpacing.value
    property alias cfg_colorScheme: colorScheme.currentIndex
    property alias cfg_showHealth: showHealth.checked
    property alias cfg_showVersion: showVersion.checked
    property alias cfg_showLocalNode: showLocalNode.checked
    property alias cfg_showSearch: showSearch.checked
    property alias cfg_showOffline: showOffline.checked
    property alias cfg_showLastSeen: showLastSeen.checked
    property alias cfg_rowDensity: rowDensity.currentIndex
    property var cfg_favoritePeers
    property var cfg_favoritePeersDefault
    property alias cfg_favoritesOnly: favoritesOnly.checked
    property var cfg_favoritesOnlyDefault
    property string transferStatus: ""

    function transferSettings(action) {
        const script = Qt.resolvedUrl("tools/settings-transfer").toString().substring(7)
        settingsTransfer.run("sh '" + script + "' " + action)
    }

    CommandRunner {
        id: settingsTransfer
        onFinished: function(command, exitCode, stdout, stderr) {
            root.transferStatus = exitCode === 0 ? stdout.trim() : i18n("Transfer failed: %1", stderr.trim())
        }
    }

    function resetPage() {
        updateInterval.value = 5000
        showPeers.checked = true
        showDetails.checked = true
        maxPeers.value = 8
        privacyMode.checked = false
        showTraffic.checked = true
        showIps.checked = true
        showRelay.checked = true
        peerSort.currentIndex = 0
        viewMode.currentIndex = 0
        enableLatency.checked = false
        panelOpacity.value = 70
        borderOpacity.value = 30
        cornerRadius.value = 5
        fontScale.value = 100
        contentSpacing.value = 8
        colorScheme.currentIndex = 0
        showHealth.checked = true
        showVersion.checked = true
        showLocalNode.checked = true
        showSearch.checked = true
        showOffline.checked = true
        showLastSeen.checked = false
        rowDensity.currentIndex = 0
        favoritesOnly.checked = false
    }

    Controls.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentWidth: availableWidth
        contentHeight: formLayout.implicitHeight
        clip: true

        Kirigami.FormLayout {
            id: formLayout
            width: parent.width
            implicitHeight: childrenRect.height + Kirigami.Units.largeSpacing

            Controls.SpinBox {
                id: updateInterval
                Kirigami.FormData.label: i18n("Update interval:")
                from: 1000; to: 30000; stepSize: 500; editable: true
                textFromValue: function(value) { return i18n("%1 ms", value) }
            }
            Controls.CheckBox { id: showPeers; Kirigami.FormData.label: i18n("Show:"); text: i18n("Tailnet peers") }
            Controls.CheckBox { id: showDetails; Kirigami.FormData.label: ""; text: i18n("Relay, addresses and traffic details") }
            Controls.CheckBox { id: showTraffic; Kirigami.FormData.label: ""; text: i18n("Traffic rates") }
            Controls.CheckBox { id: showIps; Kirigami.FormData.label: ""; text: i18n("Tailscale IP addresses") }
            Controls.CheckBox { id: showRelay; Kirigami.FormData.label: ""; text: i18n("Relay and connection route") }
            Controls.CheckBox { id: enableLatency; Kirigami.FormData.label: ""; text: i18n("Measure peer latency (extra network requests)") }
            Controls.CheckBox { id: privacyMode; Kirigami.FormData.label: i18n("Privacy:"); text: i18n("Hide device names and IP addresses") }
            Controls.SpinBox { id: maxPeers; Kirigami.FormData.label: i18n("Peers shown:"); from: 1; to: 30; editable: true }
            Controls.ComboBox { id: peerSort; Kirigami.FormData.label: i18n("Sort peers:"); model: [i18n("Online first"), i18n("Name"), i18n("Traffic")] }
            Controls.ComboBox { id: viewMode; Kirigami.FormData.label: i18n("View:"); model: [i18n("Dashboard"), i18n("Compact")] }
            Controls.ComboBox { id: colorScheme; Kirigami.FormData.label: i18n("Colors:"); model: [i18n("Tailscale blue"), i18n("Green"), i18n("Purple"), i18n("Amber")] }
            Controls.ComboBox { id: rowDensity; Kirigami.FormData.label: i18n("Peer rows:"); model: [i18n("Comfortable"), i18n("Compact")] }
            Controls.SpinBox { id: panelOpacity; Kirigami.FormData.label: i18n("Panel opacity:"); from: 0; to: 100; stepSize: 5; editable: true; textFromValue: function(value) { return i18n("%1%", value) } }
            Controls.SpinBox { id: borderOpacity; Kirigami.FormData.label: i18n("Border opacity:"); from: 0; to: 100; stepSize: 5; editable: true; textFromValue: function(value) { return i18n("%1%", value) } }
            Controls.SpinBox { id: cornerRadius; Kirigami.FormData.label: i18n("Corner radius:"); from: 0; to: 20; editable: true; textFromValue: function(value) { return i18n("%1 px", value) } }
            Controls.SpinBox { id: fontScale; Kirigami.FormData.label: i18n("Font scale:"); from: 80; to: 140; stepSize: 5; editable: true; textFromValue: function(value) { return i18n("%1%", value) } }
            Controls.SpinBox { id: contentSpacing; Kirigami.FormData.label: i18n("Spacing:"); from: 2; to: 20; editable: true; textFromValue: function(value) { return i18n("%1 px", value) } }
            Controls.CheckBox { id: showLocalNode; Kirigami.FormData.label: i18n("Sections:"); text: i18n("Local node") }
            Controls.CheckBox { id: showHealth; Kirigami.FormData.label: ""; text: i18n("Health warnings") }
            Controls.CheckBox { id: showVersion; Kirigami.FormData.label: ""; text: i18n("Tailscale version") }
            Controls.CheckBox { id: showSearch; Kirigami.FormData.label: ""; text: i18n("Peer search") }
            Controls.CheckBox { id: showOffline; Kirigami.FormData.label: i18n("Peers:"); text: i18n("Include offline devices") }
            Controls.CheckBox { id: showLastSeen; Kirigami.FormData.label: ""; text: i18n("Show last-seen time for offline devices") }
            Controls.CheckBox { id: favoritesOnly; Kirigami.FormData.label: i18n("Favorites:"); text: i18n("Show only favorite peers") }
            Controls.Button {
                Kirigami.FormData.label: i18n("Defaults:")
                text: i18n("Restore defaults")
                onClicked: root.resetPage()
            }
            RowLayout {
                Kirigami.FormData.label: i18n("Settings file:")
                Controls.Button { text: i18n("Export"); onClicked: root.transferSettings("export") }
                Controls.Button { text: i18n("Import"); onClicked: root.transferSettings("import") }
            }
            Controls.Label {
                Kirigami.FormData.label: ""
                Layout.fillWidth: true
                text: root.transferStatus || i18n("Uses ~/Documents/tailscale-monitor-settings.conf. Import creates a backup first.")
                wrapMode: Text.WordWrap
                color: Kirigami.Theme.disabledTextColor
            }
        }
    }
}
