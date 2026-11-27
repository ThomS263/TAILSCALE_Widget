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
            Controls.Button {
                Kirigami.FormData.label: i18n("Defaults:")
                text: i18n("Restore defaults")
                onClicked: root.resetPage()
            }
        }
    }
}
