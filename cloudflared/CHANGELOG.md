# Changelog

## 1.1.11
_Released: 2026-12-29_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.10` ➡️ **`v1.1.11`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** `2026.12.2` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** Upgraded from `Alpine 3.24` ➡️ **`Alpine 3.25`**
- **Official Links:** [GitHub Release 2026.12.2](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.2) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `4dcab96c353485a9b7f3919c2762f2875560553469460c821a696b6f16e2d947`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `758796d8fdea3c095a6899865e50a7a80b99d12d63a6e0e881ac14dcb1da51c2`

### 🚀 What's Changed in Cloudflared 2026.12.2
- `cloudflared` now requires TLS 1.3 for tunnel connections to the edge.

---

## 1.1.10
_Released: 2026-12-25_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.9` ➡️ **`v1.1.10`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** `2026.12.2` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.12.2](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.2) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔧 What's Changed in the Add-on
- **Behavior change:** with `external_hostname` and `additional_hosts` both empty (and no `tunnel_token`), the tunnel no longer starts with the routes of an earlier configuration: the add-on stops with a message. DNS records made earlier stay in Cloudflare.
- **Security:** the Cloudflare login certificate and the tunnel credentials no longer stay in `/share/cloudflared`, where other add-ons and file-sharing users can read them. They are moved to the add-on's private storage, also when a `tunnel_token` is used; a copy that is identical there is deleted, a different one is reported in the log.
- **Fix:** every item of `custom_flags` is used exactly once. Before, a single flag was ignored and several flags were repeated.
- **Security:** the `cloudflared` binary is checked against a pinned SHA-256 when the image is built; without a matching checksum there is no build.

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `4dcab96c353485a9b7f3919c2762f2875560553469460c821a696b6f16e2d947`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `758796d8fdea3c095a6899865e50a7a80b99d12d63a6e0e881ac14dcb1da51c2`

### 🚀 What's Changed in Cloudflared 2026.12.2
- `cloudflared` now requires TLS 1.3 for tunnel connections to the edge.

---

## 1.1.9
_Released: 2026-12-17_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.8` ➡️ **`v1.1.9`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** Updated from `2026.12.1` ➡️ **`2026.12.2`** *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.12.2](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.2) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `4dcab96c353485a9b7f3919c2762f2875560553469460c821a696b6f16e2d947`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `758796d8fdea3c095a6899865e50a7a80b99d12d63a6e0e881ac14dcb1da51c2`

### 🚀 What's Changed in Cloudflared 2026.12.2
- `cloudflared` now requires TLS 1.3 for tunnel connections to the edge.

---

## 1.1.8
_Released: 2026-12-17_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.7` ➡️ **`v1.1.8`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** Updated from `2026.12.0` ➡️ **`2026.12.1`** *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.12.1](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.1) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `b577984c074b37547753266775915340caf31b43893d26f62093bec172b89ae9`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `0b11d07d65a43a66da5f9a883a8defe8aa5da0d69b4cfcf461601cd32cbf7657`

### 🚀 What's Changed in Cloudflared 2026.12.1
- Release 2026.12.1
- TUN-11565: Report negotiated edge TLS algorithms
- chore: Temporarily skip Quick Tunnel component tests
- TUN-11642: Use bootstrap TLS settings for startup pre-checks
- TUN-11642: Make pre-check honor cancellation
- TUN-11629: adjust tunnel token parsing
- chore: Bump x/net to fix vulncheck
- TUN-11526: Bound tunnel bootstrap retry delays

---

## 1.1.7
_Released: 2026-12-12_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.6` ➡️ **`v1.1.7`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** `2026.12.0` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.12.0](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.0) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `113022beb797eb4bb1fa4a32f451aac7ea013dbfad1a55ee22b59c424bf2d373`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `55a73f40dfac9bee4a3bde83d8e8ff9364ba35816c4921adca949dc4fb9ba3ef`

### 🚀 What's Changed in Cloudflared 2026.12.0
- Release 2026.12.0
- chore: Update Google Distroless image digests
- TUN-11560: Run push-github in CI image with openssh-client
- TUN-11063: Flatten supervisor tunnel error handling
- TUN-11063: Add rate limit error
- TUN-11469: Report Windows memory diagnostics in kilobytes
- fix: Poll tunnel disconnection more often in termination tests
- TUN-11509: Deflake quick tunnel component tests

---

## 1.1.6
_Released: 2026-12-04_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.5` ➡️ **`v1.1.6`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** Updated from `2026.11.2` ➡️ **`2026.12.0`** *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.12.0](https://github.com/cloudflare/cloudflared/releases/tag/2026.12.0) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `113022beb797eb4bb1fa4a32f451aac7ea013dbfad1a55ee22b59c424bf2d373`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `55a73f40dfac9bee4a3bde83d8e8ff9364ba35816c4921adca949dc4fb9ba3ef`

### 🚀 What's Changed in Cloudflared 2026.12.0
- Release 2026.12.0
- chore: Update Google Distroless image digests
- TUN-11560: Run push-github in CI image with openssh-client
- TUN-11063: Flatten supervisor tunnel error handling
- TUN-11063: Add rate limit error
- TUN-11469: Report Windows memory diagnostics in kilobytes
- fix: Poll tunnel disconnection more often in termination tests
- TUN-11509: Deflake quick tunnel component tests

---

## 1.1.5
_Released: 2026-11-23_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.4` ➡️ **`v1.1.5`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** Updated from `2026.11.1` ➡️ **`2026.11.2`** *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.11.2](https://github.com/cloudflare/cloudflared/releases/tag/2026.11.2) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `04a7b7f08bce85d56b26ffe1fdbfbb21a074495a363d16f0783c40e25b5c5281`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `56f13335143ec0e22772963290683a84a04114a35ec64cbc794a4d39ff9bb8cf`

### 🚀 What's Changed in Cloudflared 2026.11.2
- Release 2026.11.2
- chore: Update Google Distroless image digests
- TUN-11396: Bump golang.org/x/net and golang.org/x/crypto
- TUN-11362: Read the whole protocol version of a tunnel stream

---

## 1.1.4
_Released: 2026-11-22_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.3` ➡️ **`v1.1.4`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** `2026.11.1` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.11.1](https://github.com/cloudflare/cloudflared/releases/tag/2026.11.1) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `b155cec3e48e489cfb8e5c602769fb8c771083018d8881d68b4d18a791567c5a`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `97bb3b02d23a5980fc9c15a1a270e692da1923f103f920d5b16d4931d5ab55e7`

### 🚀 What's Changed in Cloudflared 2026.11.1
- Release 2026.11.1
- chore: Update base images to latest versions
- TUN-11062: Reconnect on account region changes
- fix: Allow quick tunnels to fall back to HTTP/2
- VULN-187395: Bump OpenTelemetry to 1.47.0

---

## 1.1.3
_Released: 2026-11-18_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.1.2` ➡️ **`v1.1.3`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64)
- **Cloudflared Engine:** `2026.11.1` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release 2026.11.1](https://github.com/cloudflare/cloudflared/releases/tag/2026.11.1) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `b155cec3e48e489cfb8e5c602769fb8c771083018d8881d68b4d18a791567c5a`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `97bb3b02d23a5980fc9c15a1a270e692da1923f103f920d5b16d4931d5ab55e7`

### 🚀 What's Changed in Cloudflared 2026.11.1
- Release 2026.11.1
- chore: Update base images to latest versions
- TUN-11062: Reconnect on account region changes
- fix: Allow quick tunnels to fall back to HTTP/2
- VULN-187395: Bump OpenTelemetry to 1.47.0

---
