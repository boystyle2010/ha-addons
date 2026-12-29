# Changelog

## 1.0.14
_Released: 2026-12-29_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.13` ➡️ **`v1.0.14`**
- **Tailscale Engine:** `v1.106.6` *(arm64 & amd64 verified)*
- **Alpine Base Image:** Upgraded from `Alpine 3.24` ➡️ **`Alpine 3.25`**
- **Official Links:** [GitHub Release v1.106.6](https://github.com/tailscale/tailscale/releases/tag/v1.106.6) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.6_arm64.tgz`
- **SHA256 (arm64):** `76acc25127c51ea02241030e996e986144d8b9e1097140bba84bd37853ed0c28`
- **Package:** `tailscale_1.106.6_amd64.tgz`
- **SHA256 (amd64):** `c5913f5e0ffe507759df6bdc318c6668b808dd798dd48ccdb085403c3b702eb7`

### 🚀 What's Changed in Tailscale v1.106.6
- An issue causing MagicSock to report an error on IPv4-only networks is resolved.

---

## 1.0.13
_Released: 2026-12-25_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.12` ➡️ **`v1.0.13`**
- **Tailscale Engine:** `v1.106.6` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release v1.106.6](https://github.com/tailscale/tailscale/releases/tag/v1.106.6) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔧 What's Changed in the Add-on
- **Behavior change:** when `advertise_exit_node` is not set, the exit node now stays off, as in the default configuration. Before, a missing option turned it on. If you use this device as an exit node, make sure `advertise_exit_node: true` is in the add-on configuration.
- **Fix:** the add-on starts without a network connection instead of stopping.
- **Fix:** when `tailscaled` does not answer, it is retried and only counted as one failed check, instead of ending the add-on at once.
- **Fix:** the add-on stops at once while a Tailscale command hangs.
- **Security:** a missing, unreadable or different SHA-256 file stops the build of the image.

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.6_arm64.tgz`
- **SHA256 (arm64):** `76acc25127c51ea02241030e996e986144d8b9e1097140bba84bd37853ed0c28`
- **Package:** `tailscale_1.106.6_amd64.tgz`
- **SHA256 (amd64):** `c5913f5e0ffe507759df6bdc318c6668b808dd798dd48ccdb085403c3b702eb7`

### 🚀 What's Changed in Tailscale v1.106.6
- No engine change: Tailscale is the same `v1.106.6` as in `v1.0.12` of the add-on.

---

## 1.0.12
_Released: 2026-12-15_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.11` ➡️ **`v1.0.12`**
- **Tailscale Engine:** Updated from `v1.106.5` ➡️ **`v1.106.6`** *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release v1.106.6](https://github.com/tailscale/tailscale/releases/tag/v1.106.6) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.6_arm64.tgz`
- **SHA256 (arm64):** `76acc25127c51ea02241030e996e986144d8b9e1097140bba84bd37853ed0c28`
- **Package:** `tailscale_1.106.6_amd64.tgz`
- **SHA256 (amd64):** `c5913f5e0ffe507759df6bdc318c6668b808dd798dd48ccdb085403c3b702eb7`

### 🚀 What's Changed in Tailscale v1.106.6
- An issue causing MagicSock to report an error on IPv4-only networks is resolved.

---

## 1.0.11
_Released: 2026-12-12_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.10` ➡️ **`v1.0.11`**
- **Tailscale Engine:** Updated from `v1.106.4` ➡️ **`v1.106.5`** *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release v1.106.5](https://github.com/tailscale/tailscale/releases/tag/v1.106.5) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.5_arm64.tgz`
- **SHA256 (arm64):** `1b73d75f98f3cbc86783b6a8354e1c1935946b025703311cf3dee2ba473b0c14`
- **Package:** `tailscale_1.106.5_amd64.tgz`
- **SHA256 (amd64):** `260dac5f494b7cac5f15afcf52231295e225d7d4200d3cee5af8ba53bc6ccf60`

### 🚀 What's Changed in Tailscale v1.106.5
- tailscale status --json reports "LastProtocol": "wg-v1-ts-pqh-v1" if the most recent connection to a peer used ML-KEM-768 ( Noise IKhfs ), including after a session ends.
- An issue where a node could route traffic as a connector without enforcing Tailnet Lock signing checks is resolved.
- An issue that caused the Windows client GUI to crash on exit, including when it closed during an upgrade, is resolved.
- The macOS standalone version no longer supports tailscale serve for Unix sockets or paths.
- The macOS standalone version supports read-only CLI access for non-admins and full access for users designated as the operator.
- Tailscale container images use Alpine 3.24 as their base image, which addresses the following vulnerabilities: CVE-2026-107494, CVE-2026-121482, CVE-2026-84786, CVE-2026-88823, CVE-2026-107493, CVE-2026-140044, CVE-2026-84785, CVE-2026-88822.
- Users with the Network admin role can create, edit, and delete Tailscale Services .
- Users with the Network admin and IT admin role can approve Service hosts.
- ProxyGroup pods can pull the proxy image from a private registry. The operator adds the imagePullSecrets from the Helm chart to the ServiceAccounts it creates for ProxyGroups, as it does for Service, Ingress, Connector, and PeerRelay proxies. Pull secrets that you later remove from the chart stay on these ServiceAccounts.
- The operator keeps annotations and pull secrets that other controllers add to the ServiceAccounts it creates for ProxyGroups . Previously, it removed all annotations from them, which could cause an update loop on OpenShift 4.16 and later with the integrated image registry.

---

## 1.0.10
_Released: 2026-12-04_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.9` ➡️ **`v1.0.10`**
- **Tailscale Engine:** Updated from `v1.106.3` ➡️ **`v1.106.4`** *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release v1.106.4](https://github.com/tailscale/tailscale/releases/tag/v1.106.4) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.4_arm64.tgz`
- **SHA256 (arm64):** `60f9338104b1fef6cb1a9bfc2343ada46af245f31ec725851df267b8fa4d987d`
- **Package:** `tailscale_1.106.4_amd64.tgz`
- **SHA256 (amd64):** `b2ed0c7b6109669d690ceef57e9112a0fc24f45c5cafacdc2ae999a91d1050f1`

### 🚀 What's Changed in Tailscale v1.106.4
- tailscale status --verbose shows a hybrid-pq label, and tailscale status --json reports "Protocol": "wg-v1-ts-pqh-v1" , when the connection to another node is using ML-KEM-768 ( Noise IKhfs ).
- The About... option in the system tray menu shows Tailscale version information.

---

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

## 1.0.8
_Released: 2026-11-22_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.7` ➡️ **`v1.0.8`**
- **Tailscale Engine:** `v1.104.7` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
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

## 1.0.7
_Released: 2026-11-22_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.6` ➡️ **`v1.0.7`**
- **Tailscale Engine:** `v1.104.7` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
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

## 1.0.6
_Released: 2026-11-12_

### 📦 Component & Version Matrix
- **Add-on Release:** `v1.0.6`
- **Tailscale Engine:** `v1.104.7` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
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
