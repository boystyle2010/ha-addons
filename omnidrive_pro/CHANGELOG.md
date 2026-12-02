# Changelog

## 4.0.0
_Released: 2026-12-02_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v3.0.3` ➡️ **`v4.0.0`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` ➡️ **`Alpine 3.24`** *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r0` ➡️ **`1.30.8-r1`**
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:4.0.0` (`sha256:c8a8a30f1f88ac48e04bd1a232cb85eabc259019d0702dafef7884e266c00f63`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:4.0.0` (`sha256:9768c2887971e2a060d8963229b2876b5f9426d488f96fef79593971e90a3ade`)

### 🚀 What's Changed
- Upgraded Nginx to `1.30.8-r1` on Home Assistant Alpine Base `3.24`.
- Refreshed multi-protocol engines (WebDAV, Samba, OpenSSH, vsftpd) with latest upstream security patches.

---

## 3.0.3
_Released: 2026-11-30_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v3.0.2` ➡️ **`v3.0.3`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r0`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:3.0.3` (`sha256:18b02e21de1779adcbee437d8d0468b303e234a185163523b88e0a4d5ba1b890`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:3.0.3` (`sha256:02832f2a6858a5b650d38c3790b8a91c47906225b6378d8f4b2b6605860f4160`)

### 🚀 What's Changed
- **Web UI library:** `marked` `18.3.0` ➡️ **`18.4.0`**

---

## 3.0.2
_Released: 2026-11-27_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v3.0.1` ➡️ **`v3.0.2`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r0`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:3.0.2` (`sha256:86384d05befed21185d7c141da9a8ce2037826cbe365cf06ccd8d9914d793a24`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:3.0.2` (`sha256:084d89df06597ec8e1557c216abde0996e95df7e91f1f5cb1eb2577e1aea5441`)

### 🚀 What's Changed
- **Security & Core Engine:** Hardened RBAC (`admin`/`user`), enforced `allowed_users`/`read_only` isolation, blocked `X-WPro-Ingress` spoofing, and added graceful service shutdown.

---

## 3.0.1
_Released: 2026-11-27_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v3.0.0` ➡️ **`v3.0.1`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r0`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:3.0.1` (`sha256:979a9536fb179643deb731831ddf9bd471c164cdf5e85619672f571a0fb63144`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:3.0.1` (`sha256:3de170c7a4258243449ab7c15470cba0673cce71ef8b65dcc4f4d68e24d56614`)

### 🚀 What's Changed
- **Security & Core Engine:** Hardened RBAC (`admin`/`user`), enforced `allowed_users`/`read_only` isolation, blocked `X-WPro-Ingress` spoofing, and added graceful service shutdown.

---

## 3.0.0
_Released: 2026-11-25_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v2.0.5` ➡️ **`v3.0.0`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` ➡️ **`Alpine 3.24`** *(Home Assistant official base)*
- **Nginx Engine:** `1.30.7-r0` ➡️ **`1.30.8-r0`**
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:3.0.0` (`sha256:eacc0b4993a5b9fc42695d273e7e4aa4fe4f519f5034faab9157537a0e5abbbf`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:3.0.0` (`sha256:7e0ea59b20f25552fce4b6f8becc60ff6031a743c52d100a70de1d72ac2a5d18`)

### 🚀 What's Changed
- Upgraded Nginx to `1.30.8-r0` on Home Assistant Alpine Base `3.24`.
- Refreshed multi-protocol engines (WebDAV, Samba, OpenSSH, vsftpd) with latest upstream security patches.
