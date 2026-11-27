import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    property string backendState: "Unknown"
    property string version: "--"
    property string hostName: "--"
    property string relay: "--"
    property string tailscaleIps: "--"
    property string errorText: ""
    property var peers: []
    readonly property int updateInterval: Math.max(1000, Plasmoid.configuration.updateInterval)
    readonly property bool showPeers: Plasmoid.configuration.showPeers
    readonly property bool showDetails: Plasmoid.configuration.showDetails
    readonly property int maxPeers: Plasmoid.configuration.maxPeers

    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    compactRepresentation: TailscaleView {}
    fullRepresentation: TailscaleView {}

    function formatBytes(value) {
        const bytes = Number(value) || 0
        if (bytes < 1024) return Math.round(bytes) + " B"
        if (bytes < 1048576) return (bytes / 1024).toFixed(1) + " KiB"
        if (bytes < 1073741824) return (bytes / 1048576).toFixed(1) + " MiB"
        return (bytes / 1073741824).toFixed(1) + " GiB"
    }

    function parse(output) {
        const nextPeers = []
        errorText = ""
        output.trim().split("\n").forEach(function(line) {
            const parts = line.split(";")
            if (parts[0] === "SELF") {
                hostName = parts[1] || "--"
                backendState = parts[2] || "Unknown"
                version = parts[3] || "--"
                relay = parts[4] || "direct"
                tailscaleIps = parts[5] || "--"
            } else if (parts[0] === "PEER") {
                nextPeers.push({
                    name: parts[1] || "unknown",
                    state: parts[2] || "offline",
                    relay: parts[3] || "direct",
                    rx: parts[4] || "0",
                    tx: parts[5] || "0",
                    os: parts[6] || "--",
                    ips: parts[7] || "--"
                })
            } else if (parts[0] === "ERROR") {
                errorText = parts.slice(1).join(";") || "Tailscale status unavailable"
                backendState = "Unavailable"
            }
        })
        nextPeers.sort(function(a, b) { return a.state === b.state ? a.name.localeCompare(b.name) : a.state === "online" ? -1 : 1 })
        peers = nextPeers
    }

    function refresh() {
        const script = Qt.resolvedUrl("tools/tailscale-status").toString().substring(7)
        runner.run("python3 '" + script + "'")
    }

    CommandRunner {
        id: runner
        onFinished: function(command, exitCode, stdout, stderr) {
            if (exitCode === 0) root.parse(stdout)
            else { root.errorText = stderr || "Tailscale status unavailable"; root.backendState = "Unavailable" }
        }
    }

    Timer {
        interval: root.updateInterval
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
