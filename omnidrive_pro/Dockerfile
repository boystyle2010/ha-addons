# OmniDrive Pro add-on (1.0.0+): the same Go web server + API and the same UI as the Docker image
# (boystyle2010/omnidrive-pro-docker), started in Home Assistant mode (Ingress port, accounts from the add-on
# configuration, Supervisor). They are taken from the published Docker image: one source, already built and tested
# there (Tailwind CSS, front-end libraries, UI build id). The Go program is static (CGO_ENABLED=0), so it runs on
# the Home Assistant base image. ODP_IMAGE pins a released version; the workflow moves it to each new release (a test branch may pin :dev-<commit>; a plain :dev may stay cached by Home Assistant).
ARG ODP_IMAGE=ghcr.io/boystyle2010/omnidrive-pro-docker:1.1.33
FROM ${ODP_IMAGE} AS odp

# Base image đa kiến trúc (aarch64 + amd64)
FROM ghcr.io/home-assistant/base:3.24

# Dấu vân tay phiên bản các gói Alpine quan trọng (Samba, OpenSSH, vsftpd, OpenSSL...). Workflow cập nhật giá trị
# này mỗi khi Alpine phát hành bản vá -> lớp cài gói bên dưới được build lại với 'apk upgrade'.
ARG APK_FINGERPRINT=2f32e677bd828a2e

# Samba (SMB), OpenSSH (SFTP), vsftpd (FTP) + tools of the API / Terminal (git, zip, openssl...). No nginx, no Python.
RUN echo "Packages: ${APK_FINGERPRINT}" \
    && apk update && apk upgrade --no-cache && apk add --no-cache \
    jq \
    bash \
    tzdata \
    curl \
    git \
    zip \
    unzip \
    samba \
    samba-common-tools \
    openssh \
    vsftpd \
    shadow \
    openssl \
    && mkdir -p /var/webdav_root /data/wpro /var/run/vsftpd/empty /etc/ssh

# Web server + API ("omnidrive", "omnidrive api") and the built UI (served at /.fancyindex/)
COPY --from=odp /usr/local/bin/omnidrive /usr/local/bin/omnidrive
COPY --from=odp /usr/share/omnidrive/ui/ /usr/share/omnidrive/ui/
RUN /usr/local/bin/omnidrive -h 2>&1 | grep -q -- '-ingress-listen' \
    || { echo "ODP_IMAGE has no Home Assistant mode (-ingress-listen): use an omnidrive-pro-docker image with the add-on mode"; exit 1; }

COPY run.sh /
RUN sed -i 's/\r$//' /run.sh && chmod a+x /run.sh

CMD [ "/run.sh" ]
