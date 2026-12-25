# 🚀 HASS Pro Add-ons — Raspberry Pi 5 (`aarch64` & `amd64`)

![Architecture](https://img.shields.io/badge/Architecture-ARM64%20%2F%20AMD64-blue?style=for-the-badge&logo=raspberrypi)
![Security](https://img.shields.io/badge/Security-Zero%20Trust%20%26%20AppArmor-success?style=for-the-badge&logo=cloudflare)
![Auto Update](https://img.shields.io/badge/Upstream%20Sync-Automated%20CI%2FCD-orange?style=for-the-badge&logo=githubactions)

A high-performance Home Assistant add-on repository, designed and tuned specifically for the **Raspberry Pi 5 (NVMe SSD)**. It syncs automatically with official upstream sources through GitHub Actions, featuring a build-safety gate (**Zero-Broken-Build**), a visual report (**CI/CD Execution Dashboard**), and automatic connection recovery (**Self-Healing Watchdog**).

---

## 📦 Add-ons in this Repository

| Add-on | Slug | Port / Interface | Core Features |
| :--- | :--- | :--- | :--- |
| **⚡ Cloudflared Pro** | `cloudflared` | Zero Trust Tunnel | Dual-Stack IPv4/IPv6, Remote Token & Local Ingress |
| **🛡️ Tailscale Pro** | `tailscale` | Ingress (`5252`) | Mesh VPN, Subnet Router (`192.168.68.0/24`), Exit Node |
| **🌐 OmniDrive Pro** | `omnidrive_pro` | `8090`, `445`, `2222`, `2121` & Ingress (`8099`) | Multi-Protocol Storage Hub on Go (same as the Docker edition), file manager, code editor, Web Terminal, Shared folders & Share Links |

---

### 1. ⚡ Cloudflared Pro (`cloudflared`)
A Zero Trust Edge Tunnel solution that requires no open ports and supports IPv4/IPv6 Dual-Stack side by side.
- **Automatic updates:** Syncs directly with `cloudflare/cloudflared` (verifies the binary returns `HTTP 200 OK` before upgrading).
- **Connection resilience:** Built-in Watchdog that checks link health and restarts the tunnel automatically when the connection drops.
- **Multiple modes:** Manage through a Remote Token (Zero Trust Dashboard) or Local Ingress directly in the Home Assistant UI.
- **Multilingual:** Automatically switches between Vietnamese and English based on the system language.

---

### 2. 🛡️ Tailscale Pro (`tailscale`)
A fast Mesh VPN (WireGuard) that acts as a **Subnet Router** (`192.168.68.0/24`) and **Exit Node** for your entire home network.
- **Instant sync:** Pulls directly from `tailscale/tailscale` as soon as a release is published (verifies the `linux/arm64` architecture and source before updating).
- **Full Web UI (Ingress):** Embeds the Tailscale Web Client control panel in the Home Assistant sidebar (port `5252`).
- **Raspberry Pi 5 tuning:** Automatically enables `rx-udp-gro-forwarding` on the physical network interface for maximum throughput.
- **Health check:** Monitors `BackendState` and the connection to the coordination server (DERP/Control Plane), reconnecting automatically if it hangs.
- **Multilingual:** Full support for Vietnamese (`vi.yaml`) and English (`en.yaml`), selected automatically from the system language.

---

### 3. 🌐 OmniDrive Pro (`omnidrive_pro`)
An all-in-one **Multi-Protocol Storage Hub** (WebDAV, SMB, SFTP, FTP), file manager, code editor and system tools for the whole Home Assistant file system. **Since 1.0.0 it is a complete rewrite:** it runs the same Go web server, WebDAV server, API and web UI as [OmniDrive Pro for Docker](https://github.com/boystyle2010/omnidrive-pro-docker), with no nginx and no Python.

- **One set of accounts for every protocol:** WebDAV (port `8090`, Ingress `8099`, class 1 & 2 with locks), SMB / Samba (`445`, iOS Files, Finder, Explorer, Infuse), SFTP (`2222`) and FTP / FTPS (`2121`).
- **Sidebar access (Ingress)** without a second sign-in; a login page and Basic auth on port `8090` for browsers, WebDAV apps and Cloudflare Tunnel.
- **Shared folders:** turn each Home Assistant folder on or off, read-only or admin-only, from the Web UI or the Configuration tab.
- **Code editor** with Home Assistant YAML check, **viewers** (PDF, media with mini player, Markdown, hex, backup contents), **Web Terminal**, storage chart, one-tap `/config` snapshot, **share links** with expiry / download limit / password, signed-in devices and audit log.
- **Follows OmniDrive releases:** each add-on version pins one release of the Docker edition; a new release is picked up automatically within a day.

> ⚠️ **Security notes:** set your own password in the Configuration tab (the add-on will not start with the default one); `root_access` is `false` and `enable_terminal` is `true` by default; `lock_root` (default `true`) blocks changes at the top level `/`. Change your password in the Web UI (applies at once to every protocol); in the Configuration tab an **empty password box means "keep the current password"**. Details in the add-on's `DOCS.md`.

---

## 🔄 Automatic Update & Versioning Rules (CI/CD Versioning)

The GitHub Actions pipelines in this repository run fully automatically under the following rules:
- **The first number is never raised automatically.** It only changes by hand, for a rewrite (OmniDrive Pro went back to `1.0.0` when it was rewritten on Go).
- **Minor version (`1.0.x` ➔ `1.1.0`):** a new Alpine / Home Assistant base image (Cloudflared and Tailscale: the binary and the base image changed together).
- **Patch version (`1.0.0` ➔ `1.0.1`):** a new upstream release (Cloudflared, Tailscale, OmniDrive), Alpine security patches, or code pushed to `main`. A push that sets the version by hand keeps that version.
- **Zero-Broken-Build & Visual Dashboard:** every update is built for both architectures before the release commit is pushed to `main`, and a report is published to the GitHub Actions summary.

### 🤖 Automatic maintenance (no pull requests)

Everything below runs on a schedule and commits straight to `main`:

| What | When | How it stays safe |
| :--- | :--- | :--- |
| Home Assistant base image, Alpine, Cloudflared, Tailscale | every 6 h / daily | Each workflow runs the tests and builds both architectures before releasing |
| **OmniDrive** release of the Docker edition (Go web server, API, web UI) | daily | Only a stable release whose image is on GHCR for `amd64` + `arm64`; pinned in `omnidrive_pro/Dockerfile` (`ODP_IMAGE`), patch release |
| **Alpine security patches** for OmniDrive (Samba, OpenSSH, vsftpd, OpenSSL…) | daily | A fingerprint of the package versions changes → image rebuilt with `apk upgrade`, patch release |
| **GitHub Actions** used by the workflows (pinned by commit SHA) | weekly (Monday) | Only updated when the new release is at least 7 days old, runs on Node.js 24+ and still has every input/output the workflows use |

**One-time setup for GitHub Actions updates.** GitHub does not allow the built-in token to edit files in `.github/workflows/`, so this one job needs a token of its own:

1. GitHub → **Settings → Developer settings → Personal access tokens → Fine-grained tokens → Generate new token**.
2. Repository access: **Only select repositories** → `ha-addons`.
3. Permissions: **Contents: Read and write** and **Workflows: Read and write**. Pick an expiration date you will remember to renew.
4. In this repository: **Settings → Secrets and variables → Actions → New repository secret**, name `WORKFLOW_TOKEN`, paste the token.

Without the secret the weekly job still checks and reports new versions in its summary, but does not commit them.

---

## 🛠️ Installation Guide for Home Assistant

1. Open **Home Assistant** -> **Settings** -> **Add-ons** -> **Add-on Store**.
2. Click the **three-dot menu (`⋮`)** in the top right corner -> choose **Repositories**.
3. Paste the following URL and click **Add**:
   ```text
   https://github.com/boystyle2010/ha-addons
   ```
4. Find the add-on you want to install (Cloudflared Pro, Tailscale Pro, or OmniDrive Pro), click on it, and select Install.
