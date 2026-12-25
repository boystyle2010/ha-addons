# Home Assistant Add-on: OmniDrive Pro

![Version](https://img.shields.io/badge/version-1.0.10-blue.svg)
![OmniDrive](https://img.shields.io/badge/omnidrive-1.1.36-00ADD8.svg)
![Alpine Base](https://img.shields.io/badge/alpine%20base-3.24-0D597F.svg)
![Protocols](https://img.shields.io/badge/protocols-WebDAV%20%7C%20SMB%20%7C%20SFTP%20%7C%20FTP-8b5cf6.svg)
![AppArmor](https://img.shields.io/badge/apparmor-enabled-success.svg)
![Arch](https://img.shields.io/badge/arch-aarch64%20%7C%20amd64-blue.svg)

All-in-one Multi-Protocol Storage Hub (**WebDAV, SMB/Samba, SFTP, FTP**), file manager, code editor and system tools for Home Assistant, tuned for Raspberry Pi 5.

## About

**OmniDrive Pro** turns Home Assistant into a fast, hardened storage server. Mount your Home Assistant folders as a network drive in **iOS/iPadOS Files**, **macOS Finder**, **Windows Explorer**, **Infuse / VLC** or any **SFTP/FTP** client (over LAN, Tailscale or a Cloudflare Tunnel), or manage files, edit configuration and run terminal commands straight from the Home Assistant sidebar.

**1.0.0 is a complete rewrite.** The add-on now runs the same program as the [Docker edition](https://github.com/boystyle2010/omnidrive-pro-docker): one web server, WebDAV server and API written in **Go**, with the same web UI. No nginx and no Python any more. Each add-on release pins one OmniDrive release; new OmniDrive releases, Alpine security patches and new Home Assistant base images are picked up automatically and built for both architectures.

## ⚠️ Read before you start

> 1. **Change the default password.** The default password is public (`changeme_strong_password`). Set your own in the **Configuration** tab: the add-on will not start until you do.
> 2. **Root Access and Web Terminal are powerful.** By default `root_access` is `false` and `enable_terminal` is `true`. The Web Terminal runs commands inside the container. Do not expose Home Assistant directly to the internet; use a VPN or Cloudflare Zero Trust.
> 3. **Check ports.** The add-on uses `8090`, `445`, `2222`, `2121` and `21000-21009`. If Samba (`445`) is already used, change the port mapping.
> 4. **How passwords work.** Change your password in the Web UI (**Security → Change Password**): it applies at once to every protocol. In the **Configuration** tab the password box is **empty = keep the current password** (the add-on empties it for you). Type a password there only to create a user or to **reset** a password, then restart the add-on. Details in `DOCS.md`.

## Features

- **4 protocols, one set of accounts:**
  - **WebDAV** (port `8090`, Ingress `8099`): full WebDAV class 1 & 2 with locks, for Finder, Explorer, iOS Files, rclone and Cloudflare Tunnel.
  - **SMB / Samba** (port `445`): network drive for iOS Files, Finder (`smb://`), Explorer (`\\ip\`), Infuse / VLC.
  - **SFTP** (port `2222`) and **FTP / FTPS** (port `2121`, passive `21000–21009`) for admin accounts.
- **Sidebar access (Ingress):** opens in Home Assistant without a second sign-in. On port `8090` a login page (30-day session) and Basic auth for WebDAV apps.
- **All Home Assistant folders:** `config`, `addon_configs`, `addons`, `backup`, `media`, `share`, `ssl`, under one root. **Shared folders** (Tools → Connect): turn each on or off, read-only or admin-only, from the Web UI.
- **Code editor:** syntax highlighting, Home Assistant YAML check (`!include`, `!secret`…), unsaved-changes guard, Git status of files.
- **Viewers:** PDF, video / audio with background mini player, Markdown preview, hex view, `.zip` / `.tar` backup contents.
- **Tools:** Web Terminal, storage chart, one-tap `.zip` snapshot of `/config` into `/backup`, share links with expiry / download limit / password, signed-in devices, security audit log.
- **Settings:** light / dark / auto, accent colors, glass, density; Home Assistant shows add-on updates.

## 🔒 Security Notes

- **Change the default password** immediately in the add-on configuration.
- **The Web Terminal runs shell commands** inside the container. Disable it (`enable_terminal: false`) if you don't need it.
- **Do not publish Home Assistant ports directly to the internet.** Prefer a VPN (Tailscale / WireGuard) or a Cloudflare Zero Trust Tunnel.
- **Share links (`/s/<token>`) are public** to anyone with the URL until they expire or are revoked. Set a short expiry, a download limit and a password for sensitive files.
- **Passwords are hashed on disk** (`/data/wpro/users.json`): PBKDF2-HMAC-SHA512 (600,000 iterations) for the Web UI and WebDAV, SHA-512 (`openssl passwd -6`) for SFTP/FTP. Applied password boxes in the configuration are emptied, so a plain-text password does not linger there.
- **Wrong passwords** are limited on every protocol: web / WebDAV, SMB (`smb_lockout`), SFTP and FTP.
- **Links inside a shared folder** that point outside it do not open over SMB (only admins, through the `OmniDrive` share).
- **SFTP and FTP are for admins only** and are not locked into the shared folders. Only make someone an admin if they may see every folder.
- **Ingress (`8099`) only answers the Home Assistant proxy**; requests from anywhere else are refused.
