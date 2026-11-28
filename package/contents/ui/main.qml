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
    property bool refreshRunning: false
    property double lastSuccessfulUpdate: 0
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
    readonly property int panelOpacity: Plasmoid.configuration.panelOpacity
    readonly property int borderOpacity: Plasmoid.configuration.borderOpacity
    readonly property int cornerRadius: Plasmoid.configuration.cornerRadius
    readonly property int fontScale: Plasmoid.configuration.fontScale
    readonly property int contentSpacing: Plasmoid.configuration.contentSpacing
    readonly property int colorScheme: Plasmoid.configuration.colorScheme
    readonly property bool showHealth: Plasmoid.configuration.showHealth
    readonly property bool showVersion: Plasmoid.configuration.showVersion
    readonly property bool showLocalNode: Plasmoid.configuration.showLocalNode
    readonly property bool showSearch: Plasmoid.configuration.showSearch
    readonly property bool showOffline: Plasmoid.configuration.showOffline
    readonly property bool showLastSeen: Plasmoid.configuration.showLastSeen
    readonly property int rowDensity: Plasmoid.configuration.rowDensity
    readonly property string favoritePeers: Plasmoid.configuration.favoritePeers || ""
    readonly property bool favoritesOnly: Plasmoid.configuration.favoritesOnly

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
            const favoriteDifference = (isFavorite(b.name) ? 1 : 0) - (isFavorite(a.name) ? 1 : 0)
            if (favoriteDifference !== 0) return favoriteDifference
            if (peerSort === 1) return a.name.localeCompare(b.name)
            if (peerSort === 2) return (b.rxRate + b.txRate) - (a.rxRate + a.txRate)
            return a.state === b.state ? a.name.localeCompare(b.name) : a.state === "online" ? -1 : 1
        })
        peers = nextPeers
        previousTraffic = nextTraffic
        previousTrafficTime = now
        lastSuccessfulUpdate = now
    }

    function favoriteList() {
        return favoritePeers.split("\n").filter(function(name) { return name !== "" })
    }

    function isFavorite(name) {
        return favoriteList().indexOf(name) >= 0
    }

    function toggleFavorite(name) {
        const favorites = favoriteList()
        const index = favorites.indexOf(name)
        if (index >= 0) favorites.splice(index, 1)
        else favorites.push(name)
        Plasmoid.configuration.favoritePeers = favorites.join("\n")
        peers = peers.slice().sort(function(a, b) {
            const favoriteDifference = (root.isFavorite(b.name) ? 1 : 0) - (root.isFavorite(a.name) ? 1 : 0)
            return favoriteDifference !== 0 ? favoriteDifference : a.name.localeCompare(b.name)
        })
    }

    function setFavoritesOnly(enabled) {
        Plasmoid.configuration.favoritesOnly = enabled
    }

    function validatedPeerIp(peer) {
        const candidate = String(peer.ips || "").split(",")[0].trim()
        return /^[0-9a-fA-F:.]+$/.test(candidate) ? candidate : ""
    }

    function copyPeerIp(peer) {
        const address = validatedPeerIp(peer)
        if (address === "") { peerActionStatus = i18n("No valid peer IP available"); return }
        peerAction.run("command -v wl-copy >/dev/null 2>&1 && printf '%s' '" + address + "' | wl-copy")
    }

    function pingPeer(peer) {
        const address = validatedPeerIp(peer)
        if (address === "") { peerActionStatus = i18n("No valid peer IP available"); return }
        peerAction.run("ping -c 1 -W 2 '" + address + "'")
    }

    function filteredPeers() {
        const needle = processFilter.trim().toLowerCase()
        return peers.filter(function(peer) {
            const matches = needle === "" || peer.name.toLowerCase().indexOf(needle) >= 0 || peer.os.toLowerCase().indexOf(needle) >= 0
            return matches && (showOffline || peer.state === "online") && (!favoritesOnly || isFavorite(peer.name))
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

    function lastSeenLabel(value) {
        if (!value || value.indexOf("0001-") === 0) return ""
        const timestamp = Date.parse(value)
        if (!isFinite(timestamp)) return ""
        const seconds = Math.max(0, Math.floor((Date.now() - timestamp) / 1000))
        if (seconds < 60) return seconds + "s ago"
        if (seconds < 3600) return Math.floor(seconds / 60) + "m ago"
        if (seconds < 86400) return Math.floor(seconds / 3600) + "h ago"
        return Math.floor(seconds / 86400) + "d ago"
    }

    function refresh() {
        if (refreshRunning)
            return
        const script = Qt.resolvedUrl("tools/tailscale-status").toString().substring(7)
        refreshRunning = true
        runner.run("python3 '" + script + "' --ping-limit " + (enableLatency ? Math.min(maxPeers, 8) : 0))
    }

    function updateAgeLabel() {
        const tick = ageTick
        if (lastSuccessfulUpdate <= 0)
            return "waiting"
        const seconds = Math.max(0, Math.floor((Date.now() - lastSuccessfulUpdate) / 1000))
        return seconds < 2 ? "now" : seconds + "s ago"
    }

    function openAdminConsole() {
        Qt.openUrlExternally("https://login.tailscale.com/admin/machines")
    }

    CommandRunner {
        id: runner
        onFinished: function(command, exitCode, stdout, stderr) {
            root.refreshRunning = false
            if (exitCode === 0) root.parse(stdout)
            else { root.errorText = stderr || "Tailscale status unavailable"; root.backendState = "Unavailable" }
        }
    }

    CommandRunner {
        id: peerAction
        onFinished: function(command, exitCode, stdout, stderr) {
            if (command.indexOf("wl-copy") >= 0)
                root.peerActionStatus = exitCode === 0 ? i18n("Peer IP copied") : i18n("Install wl-clipboard to copy addresses")
            else {
                const match = stdout.match(/time[=<]([0-9.]+)/)
                root.peerActionStatus = exitCode === 0 && match ? i18n("Ping: %1 ms", match[1]) : i18n("Peer did not answer")
            }
        }
    }

    Timer {
        interval: root.updateInterval
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: ageTick = ageTick + 1
    }

    property int ageTick: 0
    property string peerActionStatus: ""
}
