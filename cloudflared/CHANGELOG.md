# Changelog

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

## Cloudflared 2026.11.2
_Released: 2026-11-23_

### 📦 Component & Version Matrix
- **Cloudflared Engine:** `2026.11.2` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24`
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

## Cloudflared 2026.11.1
_Released: 2026-11-17_

### 📦 Component & Version Matrix
- **Cloudflared Engine:** `2026.11.1` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24`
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

## Cloudflared 2026.11.0
_Released: 2026-11-12_

### 📦 Component & Version Matrix
- **Cloudflared Engine:** `2026.11.0` *(arm64 & amd64 binaries verified)*
- **Alpine Base Image:** `Alpine 3.24`
- **Official Links:** [GitHub Release 2026.11.0](https://github.com/cloudflare/cloudflared/releases/tag/2026.11.0) • [Cloudflared Changelog](https://github.com/cloudflare/cloudflared/blob/master/CHANGES.md)

### 🔐 Binary Integrity (Multi-Arch: aarch64 & amd64)
- **ARM64 (`aarch64`):** `cloudflared-linux-arm64`
  - **SHA256:** `abe54a006acf9faf2d19ee9d953cb0d0804e92f59c5382a162e57b84d086f56f`
- **AMD64 (`x86_64`):** `cloudflared-linux-amd64`
  - **SHA256:** `51f7c68b57ed7269164075d7e789efce5b59355982f06392deeb037d982a51fd`

### 🚀 What's Changed in Cloudflared 2026.11.0
- Release 2026.11.0
- chore: Bump golang to 1.27.4
- TUN-11065: Run Windows CI on production runners
- chore: Use correct logger
- VULN-170057: Don't bypass access with matrix parameters

---

