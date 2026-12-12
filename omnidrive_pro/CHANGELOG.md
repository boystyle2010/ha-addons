# Changelog

## 1.0.0
_Released: 2026-12-12_

### 📦 Component & Version Matrix
- **Add-on Release:** **`v1.0.0`**: a complete rewrite, so the numbering starts again (it replaces `v6.0.0`; Home Assistant offers it as an update).
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **OmniDrive (Go web server, API & web UI):** [`v1.1.26`](https://github.com/boystyle2010/omnidrive-pro-docker/releases/tag/v1.1.26) *(`ghcr.io/boystyle2010/omnidrive-pro-docker:1.1.26`)*
- **Protocol Stack:** Samba • OpenSSH • vsftpd

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:1.0.0` (`sha256:1bec67aa096d3770f8070f29b4a66e07902306215f087eb7b204516850d13a57`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:1.0.0` (`sha256:17b3cd85cf8a99e77df6e82941cf9014be419ab72d43603d153f1958265c0e33`)

### 🚀 What's Changed
- **Rewritten on Go:** the add-on now runs the same program as the Docker edition: one web server, WebDAV server and API written in Go. nginx and Python are gone, folder listings and WebDAV are faster, and the start script went from about 2,000 to 480 lines.
- **New web UI:** the redesigned UI of the Docker edition (Settings screen, light / dark / auto, glass, accent colors, faster folder opening without page reloads, very large folders).
- **Home Assistant mode:** Ingress on port `8099` (only from the Home Assistant proxy, signed in as the first admin), accounts and options from the Configuration tab, password changes and Shared folders written back through the Supervisor, restart prompt from the Web UI.
- **Shared folders** (Tools → Connect): turn each Home Assistant folder on or off, read-only or admin-only, without editing YAML; new `enabled` / `admin_only` share options.
- **iPhone:** no extra empty space at the top inside the Home Assistant app.
- **New icon and logo**, drawn from the app icon.
- Your accounts, passwords, share links, audit log and settings in `/data` are kept.
