# KDE Store submission

## Product

- **Name:** Tailscale Monitor
- **Store category:** Linux/Unix Desktops → Desktop Extensions → KDE Plasma Extensions → Plasma 6 Extensions → Plasma 6 Applets
- **Widget-browser category:** System Information
- **Version:** 1.3.0
- **License:** Apache-2.0
- **Homepage:** https://github.com/ThomS263/TAILSCALE_Widget
- **Issues:** https://github.com/ThomS263/TAILSCALE_Widget/issues
- **Package:** `build-store/tailscale-plasma-widget-v1.3.0.plasmoid`
- **Screenshot:** Create a new privacy-mode widget screenshot before upload.
  Do not upload the current local `screenshots/tailscale-monitor-privacy.png`;
  it shows the terminal rather than the widget.
- **Tags:** `tailscale`, `tailnet`, `vpn`, `mesh-vpn`, `network`, `monitor`, `monitoring`, `peers`, `status`, `kde`, `plasma`, `plasma-6`, `wireguard`
- **Compatibility:** KDE Plasma 6.0 or newer

## Short description — English

Transparent Plasma 6 widget for local Tailscale status, health and peers.

## Full description — English

Tailscale Monitor is a configurable KDE Plasma 6 desktop widget for monitoring
the local Tailscale node and its tailnet peers. It shows backend and TUN status,
local-node details, relay information, online/offline peers, direct or DERP
routes, traffic rates, optional latency, exit-node markers and health warnings.

The design can be adjusted with transparent panels, borders, corner radius,
font scale, spacing, colors and compact or dashboard layouts. Individual
sections can be hidden. Privacy mode masks device names, IP addresses and the
tailnet name when sharing the screen.

The widget only reads the local `tailscale status --json` output. It does not
change the Tailscale configuration, connect or disconnect devices, or transmit
analytics. KDE Plasma 6 and an installed Tailscale CLI are required.

This is an independent community project and is not affiliated with or
endorsed by Tailscale Inc.

## Kurzbeschreibung — Deutsch

Transparentes Plasma-6-Widget für lokalen Tailscale-Status, Zustand und Geräte.

## Vollständige Beschreibung — Deutsch

Tailscale Monitor ist ein anpassbares KDE-Plasma-6-Widget zur Überwachung des
lokalen Tailscale-Knotens und der Geräte im eigenen Tailnet. Es zeigt Backend-
und TUN-Status, lokale Gerätedaten, Relay-Informationen, erreichbare und nicht
erreichbare Geräte, direkte oder DERP-Verbindungen, Datenraten, optionale
Latenzmessungen, Exit-Node-Markierungen und Zustandswarnungen.

Transparenz, Rahmen, Ecken, Schriftgröße, Abstände, Farben sowie kompakte und
große Ansichten lassen sich einstellen. Einzelne Bereiche können ausgeblendet
werden. Der Datenschutzmodus verbirgt beim Teilen des Bildschirms Gerätenamen,
IP-Adressen und den Tailnet-Namen.

Das Widget liest ausschließlich lokal `tailscale status --json`. Es ändert
keine Tailscale-Einstellungen, verbindet oder trennt keine Geräte und sendet
keine Analysedaten. Benötigt werden KDE Plasma 6 und eine installierte
Tailscale-Kommandozeile.

Dies ist ein unabhängiges Community-Projekt und steht nicht in Verbindung mit
Tailscale Inc.

## Version 1.3.0 release notes — English

- Added a safe shortcut to the Tailscale device administration page.
- Added last-update feedback and guarded status refreshes.
- Improved the visual distinction between direct and DERP peer routes.

## Versionshinweise 1.3.0 — Deutsch

- Sichere Verknüpfung zur Tailscale-Geräteverwaltung ergänzt.
- Anzeige der letzten Aktualisierung und Schutz vor parallelen Statusabfragen.
- Direkte und über DERP laufende Peer-Verbindungen deutlicher unterschieden.

## Submission checklist

1. Open https://store.kde.org/ and sign in with the intended publisher account.
2. Create a new product in the Plasma 6 widget category.
3. Copy the English title, descriptions and version notes from this document.
4. Select **Apache License 2.0** and version 1.3.0. Do not select CC-BY;
   the source package and repository are licensed under Apache-2.0.
5. Upload the `.plasmoid` package and a new anonymized privacy-mode screenshot.
6. Add the homepage, issue-tracker links and the tags listed above.
7. Confirm that no device names, IP addresses, email addresses or Tailnet names
   are visible in uploaded media.
8. Save as draft first, check the public preview, then publish.

If the product is public on the website but does not appear immediately in
Plasma's **Get New Widgets** dialog, first verify the exact Plasma 6 Applets
category and compatibility selection. Store indexing and approval can take
some time.

The account login, acceptance of the store terms and final Publish action must
be completed by the account owner.
