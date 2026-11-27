# Tailscale Monitor Plasma Widget

A transparent KDE Plasma 6 widget for the local Tailscale node and its tailnet peers.

It shows the local backend state, Tailscale version, node name, Tailscale IPs,
current relay, peer count, peer online state, relay and traffic counters.
The widget only reads `tailscale status --json`; it does not change Tailscale
configuration or bring the interface up or down.

## Requirements

- KDE Plasma 6
- CMake and Extra CMake Modules
- Tailscale CLI installed and readable by the current user

## Install locally

```sh
./install.sh
```

Then add **Tailscale Monitor** from the Plasma widget chooser.

## Package

```sh
cmake -B build-store -S . -DPACKAGE_PLASMOID=ON
cmake --build build-store
```

The generated `.plasmoid` archive can be uploaded to the KDE Store under
network/system monitoring.

## License

Apache License 2.0. See [LICENSE](LICENSE).
