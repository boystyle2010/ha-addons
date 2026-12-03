# Changelog

## 1.0.9
_Released: 2026-12-03_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.8` ➡️ **`v1.0.9`**
- **Tailscale Engine:** Updated from `v1.104.7` ➡️ **`v1.106.3`** *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release v1.106.3](https://github.com/tailscale/tailscale/releases/tag/v1.106.3) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.3_arm64.tgz`
- **SHA256 (arm64):** `d02e91069fcb8cb6031cfc00d406db240905adc2f89d5937bd6a5d402ef4f2cb`
- **Package:** `tailscale_1.106.3_amd64.tgz`
- **SHA256 (amd64):** `ac5448a454988d2463aca4676ba90a930d4c810169c1fd691c20c046692435e2`

### 🚀 What's Changed in Tailscale v1.106.3
- WireGuard handshakes between supported peers include ML-KEM-768 ( Noise IKhfs ), protecting against store now, decrypt later post-quantum attacks.
- Auto generation of ID tokens for the workload identity federation authentication flow is supported on Microsoft Azure.
- The auth-exchange-attempts flag in tailscale up specifies the number of workload identity federation or OAuth client token exchange flow attempts.
- An issue where client logs could stop uploading after a network outage until Tailscale was restarted is resolved.
- An issue where tailscale status briefly displayed irrelevant health warnings during Tailscale startup is resolved.
- Throughput improves when Tailscale communicates with multiple peers concurrently.
- An issue where tailscale status failed to report when a newer Tailscale version was available is resolved.
- Windowed UI mode ( beta ) is available on 64-bit devices running Windows 10 version 1903 or later with side loading enabled and is installed by default on eligible devices .
- The HideWindowedUI system policy blocks the use of the Windowed UI mode on Windows.
- The HiddenNetworkDevices system policy is available on Windows.

---

## Tailscale v1.104.7
_Released: 2026-11-12_

### 📦 Component & Version Matrix
- **Tailscale Engine:** `v1.104.7` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24`
- **Official Links:** [GitHub Release v1.104.7](https://github.com/tailscale/tailscale/releases/tag/v1.104.7) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.104.7_arm64.tgz`
- **SHA256 (arm64):** `d6bed2720310b328b861f943d7b4016c5358a9bad60575eb51e8143b79068484`
- **Package:** `tailscale_1.104.7_amd64.tgz`
- **SHA256 (amd64):** `e56693ff74a64f2591b7e819c280635a100aae1ddfb0ef058fcd052b7cd8d16c`

### 🚀 What's Changed in Tailscale v1.104.7
- Go is updated to Go 1.27.4, to explicitly resolve an issue in TLS ClientHello where some middleboxes break connections to the Tailscale control plane.
- The Kubernetes API server proxy identifies a caller only by the connection's source address, and no longer uses the X-Forwarded-For header.

---

## Tailscale v1.104.6
_Released: 2026-11-11_

### 📦 Component & Version Matrix
- **Tailscale Engine:** `v1.104.6` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24`
- **Official Links:** [GitHub Release v1.104.6](https://github.com/tailscale/tailscale/releases/tag/v1.104.6) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.104.6_arm64.tgz`
- **SHA256 (arm64):** `d0e4f297da3c428d02162c6235b9948e4ddc245c64502b7b05647da9b96a0971`
- **Package:** `tailscale_1.104.6_amd64.tgz`
- **SHA256 (amd64):** `82a85429f733e52fd1a95dedb2c8dd8cd46d6603504e566a56b1779c9a7a4809`

### 🚀 What's Changed in Tailscale v1.104.6
- A rare connectivity issue that affected dormant connections has been resolved.
- A connectivity issue that occurred when resuming from Modern Standby on devices without Always On or Unattended mode enabled is resolved.
- Error handling has been improved when multiple network extensions are present.
- An issue where MagicDNS could select a suffix-scoped DNS resolver during network transitions has been resolved.
- A DNS configuration race condition that could occur during network transitions has been resolved.
- ip:publicAddress device posture attribute is GA ( generally available ). The attribute is available for use in postures and viewable on the Machines page of the admin console.
- The India DERP servers have moved from Bengaluru ( blr ) to Mumbai ( bom ). The region ID remains 6.
- The IPv4 and IPv6 addresses for these servers have changed. If you use custom firewall settings that rely on these addresses specifically, refer to the information in our DERP map and make the necessary updates. Otherwise, no action is required.

---

## Tailscale v1.104.5
_Released: 2026-11-03_

### 📦 Component & Version Matrix
- **Tailscale Engine:** `v1.104.5` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24`
- **Official Links:** [GitHub Release v1.104.5](https://github.com/tailscale/tailscale/releases/tag/v1.104.5) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.104.5_arm64.tgz`
- **SHA256 (arm64):** `e900b0e6e25023a1e504b2c237ce2a32ea0535e006f8c1a1097a490886493b6c`
- **Package:** `tailscale_1.104.5_amd64.tgz`
- **SHA256 (amd64):** `720cbbccbfc03d8b55df72afc19e5a72e31b0f65934700aa6fa38074d4ad7bf7`

### 🚀 What's Changed in Tailscale v1.104.5
- Connectivity stalls affecting Tailscale SSH , Tailscale Serve , and tsnet on lossy networks are resolved.
- Tailscale SSH sessions no longer disconnect when a check mode approval expires.
- An issue that could cause Tailscale SSH restarts to hang or background tasks to terminate is resolved.
- Connection reliability is improved when the network reports an unreachable destination.

---

