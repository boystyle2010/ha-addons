# Changelog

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

---

## 4.0.1
_Released: 2026-12-03_

### 📦 Component & Version Matrix
- **Add-on Release:** Bumped from `v4.0.0` ➡️ **`v4.0.1`**
- **Supported Architectures:** `aarch64` (ARM64) & `amd64` (x86_64) *(Pre-built GHCR Package)*
- **Alpine Base Image:** `Alpine 3.24` *(Home Assistant official base)*
- **Nginx Engine:** `1.30.8-r1`
- **Protocol Stack:** `Samba 4.23.8-r0` • `OpenSSH 10.3_p1-r2` • `vsftpd 3.0.5-r3` • `Python 3.14.10-r2`

### 🔐 Package Integrity (GHCR Multi-Arch)
- **ARM64 (`aarch64`):** `ghcr.io/boystyle2010/omnidrive_pro-aarch64:4.0.1` (`sha256:9ddd47c7f3534d2d9c2a8d96bb7d213f29683a42c1c5953fce68937c77d28f07`)
- **AMD64 (`x86_64`):** `ghcr.io/boystyle2010/omnidrive_pro-amd64:4.0.1` (`sha256:2c05369b474d06c46a025ddc10c120e40cb6a4837e4943b9096f518cd3af3a6c`)

### 🚀 What's Changed
- **Web UI library:** `dompurify` `3.5.0` ➡️ **`3.5.1`**

---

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
