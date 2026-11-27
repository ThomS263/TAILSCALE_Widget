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

    function resetPage() {
        updateInterval.value = 2000
        showPeers.checked = true
        showDetails.checked = true
        maxPeers.value = 8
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
            Controls.SpinBox { id: maxPeers; Kirigami.FormData.label: i18n("Peers shown:"); from: 1; to: 30; editable: true }
            Controls.Button {
                Kirigami.FormData.label: i18n("Defaults:")
                text: i18n("Restore defaults")
                onClicked: root.resetPage()
            }
        }
    }
}
