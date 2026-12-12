# Changelog

## 6.0.0
_Released: 2026-12-10_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v5.0.3` ➡️ **`v6.0.0`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` ➡️ **`Alpine 3.24`** *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r2` ➡️ **`1.30.9-r0`**
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.11-r0`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:6.0.0` (`sha256:dc89dcd5058c2cf69cf1c25f6f2b332a3bf76907fad26c925c5eac0ef47fe23e`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:6.0.0` (`sha256:938a182c8cd42beb5edaa4ec6fff2e231867fd2a14342aa47db4a1fd0223dbe7`)

### 🚀 What's Changed
- Upgraded Nginx to `1.30.9-r0` on Home Assistant Alpine Base `3.24`.
- Refreshed multi-protocol engines (WebDAV, Samba, OpenSSH, vsftpd) with latest upstream security patches.

---

## 5.0.3
_Released: 2026-12-09_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v5.0.2` ➡️ **`v5.0.3`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r2`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.11-r0`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:5.0.3` (`sha256:1a27f971e2a6c874df2695e8acdd06c6690e0f9c6b245d76e557a354e2084555`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:5.0.3` (`sha256:48aaf99a7b2e0211ae7ea7003587a21d8f30830473bdca9fecc9237c8a8c1159`)

### 🚀 What's Changed
- **Security:** Rebuilt on the latest Alpine `3.24` security updates (Samba `4.23.8-r0`, OpenSSH, vsftpd, OpenSSL, Python `3.14.11-r0`).
- **Web UI library:** `js-yaml` `5.5.1` ➡️ **`5.6.0`**

---

## 5.0.2
_Released: 2026-12-08_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v5.0.1` ➡️ **`v5.0.2`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r2`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:5.0.2` (`sha256:47043d7550c45ddb395a86fb0ccd872dc0f9ff5a253c5a9b36f46a030d9fc657`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:5.0.2` (`sha256:0496bb258272b4e7aa59a57ed6407480e1950e07a280c39733433ca631abeac1`)

### 🚀 What's Changed
- **Security:** Rebuilt on the latest Alpine `3.24` security updates (Samba `4.23.8-r0`, OpenSSH, vsftpd, OpenSSL, Python `3.14.10-r2`).
- **Web UI library:** `marked` `18.4.0` ➡️ **`18.4.1`**

---

## 5.0.1
_Released: 2026-12-07_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v5.0.0` ➡️ **`v5.0.1`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r2`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:5.0.1` (`sha256:deae21ab6692129e9495991f8e195976cbfdd974dd20dcdbe0500ddc0c781a5f`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:5.0.1` (`sha256:1751092e9fe808546d9ed71da7237ae977268781768904ae7e1c837596c54c39`)

### 🚀 What's Changed
- **Web UI library:** `js-yaml` `5.5.0` ➡️ **`5.5.1`**

---

## 5.0.0
_Released: 2026-12-06_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v4.0.1` ➡️ **`v5.0.0`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` ➡️ **`Alpine 3.24`** *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r1` ➡️ **`1.30.8-r2`**
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:5.0.0` (`sha256:f2aa173e67c31d2d3cf9d83f9aa7c02b2ab861232953aca3c32a37c89018fd6e`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:5.0.0` (`sha256:6d9f3d864ff871414770cbb53be22715f1b088709057d9b8d370b92798a2a089`)

### 🚀 What's Changed
- Upgraded Nginx to `1.30.8-r2` on Home Assistant Alpine Base `3.24`.
- Refreshed multi-protocol engines (WebDAV, Samba, OpenSSH, vsftpd) with latest upstream security patches.
