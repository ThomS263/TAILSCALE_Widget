# Tailscale Monitor Plasma Widget

A transparent KDE Plasma 6 widget for the local Tailscale node and its tailnet peers.

It shows the local backend state, Tailscale version, node name, Tailscale IPs,
current relay, peer count, peer online state, relay and traffic counters.
The widget only reads `tailscale status --json`; it does not change Tailscale
configuration or bring the interface up or down.

Version 1.1 adds a privacy mode, peer search and sorting, live traffic rates,
direct/DERP route labels, TUN/tailnet health information, exit-node markers,
dashboard or compact layouts, and optional peer latency measurements.

Version 1.2 adds adjustable transparency, border opacity, corner radius, font
scale, spacing, color schemes, row density, and individual visibility controls
for local-node details, version, health warnings, search, offline peers and
last-seen information.

Version 1.2.1 removes the oversized heading for a cleaner desktop layout.

Version 1.2.2 adds a bundled icon and a compact logo mark in the header.

Version 1.3 adds an Admin Console shortcut, update-age feedback, guarded status
refreshes and clearer direct-versus-DERP route states.

Version 1.4 adds persistent peer favorites and keeps pinned devices at the top.

Version 1.5 adds validated settings export/import with an automatic backup.

Version 1.6 adds a favorites filter and safe copy-IP and ping peer actions.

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
**Plasma 6 Extensions → Plasma 6 Applets**. Its widget-browser category is
**System Information**. Store-ready texts, tags,
and the submission checklist are available in `STORE_SUBMISSION.md`.

## Privacy

The widget runs locally and does not send analytics or telemetry. It invokes
the local `tailscale status --json` command and displays selected results.
Privacy mode hides device names, IP addresses and the tailnet name; enable it
before taking screenshots or sharing the desktop.

This is an independent community widget and is not affiliated with or endorsed
by Tailscale Inc. Tailscale is a trademark of Tailscale Inc.

## License

Apache License 2.0. See [LICENSE](LICENSE).
