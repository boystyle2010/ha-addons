# Changelog

## 1.0.13
_Released: 2026-12-25_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v1.0.12` ➡️ **`v1.0.13`**
- **Tailscale Engine:** `v1.106.6` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Official Links:** [GitHub Release v1.106.6](https://github.com/tailscale/tailscale/releases/tag/v1.106.6) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.7_arm64.tgz`
- **SHA256 (arm64):** `Verified via pkgs.tailscale.com`
- **Package:** `tailscale_1.106.7_amd64.tgz`
- **SHA256 (amd64):** `Verified via pkgs.tailscale.com`

### 🚀 What's Changed in Tailscale v1.106.7
- An issue that prevented the Android app from starting is resolved.
- Tailscale network flow logs and configuration audit logs can be streamed to Google Security Operations (SecOps) .

---

## Tailscale v1.106.6
_Released: 2026-12-15_

### 📦 Component & Version Matrix
- **Tailscale Engine:** `v1.106.6` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24`
- **Official Links:** [GitHub Release v1.106.6](https://github.com/tailscale/tailscale/releases/tag/v1.106.6) • [Official Tailscale Changelog](https://tailscale.com/changelog#client)

### 🔐 Binary Integrity (aarch64 & amd64)
- **Package:** `tailscale_1.106.6_arm64.tgz`
- **SHA256 (arm64):** `76acc25127c51ea02241030e996e986144d8b9e1097140bba84bd37853ed0c28`
- **Package:** `tailscale_1.106.6_amd64.tgz`
- **SHA256 (amd64):** `c5913f5e0ffe507759df6bdc318c6668b808dd798dd48ccdb085403c3b702eb7`

### 🚀 What's Changed in Tailscale v1.106.6
- An issue causing MagicSock to report an error on IPv4-only networks is resolved.

---

## Tailscale v1.106.5
_Released: 2026-12-11_

### 📦 Component & Version Matrix
- **Tailscale Engine:** `v1.106.5` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24`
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

## Tailscale v1.106.4
_Released: 2026-12-04_

### 📦 Component & Version Matrix
- **Tailscale Engine:** `v1.106.4` *(arm64 & amd64 verified)*
- **Alpine Base Image:** `Alpine 3.24`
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

