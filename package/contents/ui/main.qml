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
    property string healthText: ""
    property string tailnetName: "--"
    property bool tunEnabled: false
    property bool exitNodeActive: false
    property string processFilter: ""
    property var peers: []
    property var previousTraffic: ({})
    property double previousTrafficTime: 0
    readonly property int updateInterval: Math.max(1000, Plasmoid.configuration.updateInterval)
    readonly property bool showPeers: Plasmoid.configuration.showPeers
    readonly property bool showDetails: Plasmoid.configuration.showDetails
    readonly property int maxPeers: Plasmoid.configuration.maxPeers
    readonly property bool privacyMode: Plasmoid.configuration.privacyMode
    readonly property bool showTraffic: Plasmoid.configuration.showTraffic
    readonly property bool showIps: Plasmoid.configuration.showIps
    readonly property bool showRelay: Plasmoid.configuration.showRelay
    readonly property int peerSort: Plasmoid.configuration.peerSort
    readonly property int viewMode: Plasmoid.configuration.viewMode
    readonly property bool enableLatency: Plasmoid.configuration.enableLatency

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
        const nextTraffic = ({})
        const now = Date.now()
        const elapsed = previousTrafficTime > 0 ? Math.max(1, (now - previousTrafficTime) / 1000) : 1
        errorText = ""
        output.trim().split("\n").forEach(function(line) {
            const parts = line.split(";")
            if (parts[0] === "SELF") {
                hostName = parts[1] || "--"
                backendState = parts[2] || "Unknown"
                version = parts[3] || "--"
                relay = parts[4] || "direct"
                tailscaleIps = parts[5] || "--"
                tunEnabled = parts[6] === "true"
                tailnetName = parts[7] || "--"
                healthText = parts[8] || ""
                exitNodeActive = parts[9] === "true"
            } else if (parts[0] === "PEER") {
                const name = parts[1] || "unknown"
                const rx = Number(parts[4]) || 0
                const tx = Number(parts[5]) || 0
                const previous = previousTraffic[name] || { rx: rx, tx: tx }
                nextPeers.push({
                    name: name,
                    state: parts[2] || "offline",
                    relay: parts[3] || "direct",
                    rx: rx,
                    tx: tx,
                    rxRate: Math.max(0, (rx - previous.rx) / elapsed),
                    txRate: Math.max(0, (tx - previous.tx) / elapsed),
                    os: parts[6] || "--",
                    ips: parts[7] || "--",
                    lastSeen: parts[8] || "",
                    directAddress: parts[9] || "",
                    exitNodeOption: parts[10] === "true",
                    latency: Number(parts[11]) || -1,
                    measuredRoute: parts[12] || ""
                })
                nextTraffic[name] = { rx: rx, tx: tx }
            } else if (parts[0] === "ERROR") {
                errorText = parts.slice(1).join(";") || "Tailscale status unavailable"
                backendState = "Unavailable"
            }
        })
        nextPeers.sort(function(a, b) {
            if (peerSort === 1) return a.name.localeCompare(b.name)
            if (peerSort === 2) return (b.rxRate + b.txRate) - (a.rxRate + a.txRate)
            return a.state === b.state ? a.name.localeCompare(b.name) : a.state === "online" ? -1 : 1
        })
        peers = nextPeers
        previousTraffic = nextTraffic
        previousTrafficTime = now
    }

    function filteredPeers() {
        const needle = processFilter.trim().toLowerCase()
        return peers.filter(function(peer) {
            return needle === "" || peer.name.toLowerCase().indexOf(needle) >= 0 || peer.os.toLowerCase().indexOf(needle) >= 0
        })
    }

    function displayName(peer, index) {
        return privacyMode ? "device-" + (index + 1) : peer.name
    }

    function connectionLabel(peer) {
        if (peer.state !== "online") return "offline"
        if (peer.measuredRoute !== "") return peer.measuredRoute
        if (peer.directAddress !== "") return "direct"
        return peer.relay ? "DERP " + peer.relay : "online"
    }

    function refresh() {
        const script = Qt.resolvedUrl("tools/tailscale-status").toString().substring(7)
        runner.run("python3 '" + script + "' --ping-limit " + (enableLatency ? Math.min(maxPeers, 8) : 0))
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
