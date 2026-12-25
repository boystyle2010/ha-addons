# Base image đa kiến trúc (aarch64 + amd64) - thay thế hoàn toàn build.yaml đã bị loại bỏ
FROM ghcr.io/home-assistant/base:3.24

# Kiến trúc: TARGETARCH do BuildKit tự điền (arm64/amd64), BUILD_ARCH là dự phòng, cuối cùng là uname -m
ARG TARGETARCH
ARG BUILD_ARCH

# Phiên bản Cloudflared thật (bot sẽ tự cập nhật dòng này)
ARG CLOUDFLARED_VERSION=2026.12.2
# SHA-256 of that version (the bot updates them together): a different file stops the build
ARG CLOUDFLARED_SHA256_ARM64=4dcab96c353485a9b7f3919c2762f2875560553469460c821a696b6f16e2d947
ARG CLOUDFLARED_SHA256_AMD64=758796d8fdea3c095a6899865e50a7a80b99d12d63a6e0e881ac14dcb1da51c2

# Cài đặt các gói cần thiết
RUN apk update && apk upgrade --no-cache && \
    apk add --no-cache curl ca-certificates tzdata jq

# Tự động chọn đúng binary theo cấu trúc phần cứng (aarch64 -> arm64 | amd64 -> amd64)
RUN ARCH_CHECK="${TARGETARCH:-${BUILD_ARCH}}" && \
    if [ -z "${ARCH_CHECK}" ]; then ARCH_CHECK="$(uname -m)"; fi && \
    case "${ARCH_CHECK}" in \
        aarch64|arm64) CF_ARCH="arm64"; EXPECTED="${CLOUDFLARED_SHA256_ARM64}" ;; \
        amd64|x86_64)  CF_ARCH="amd64"; EXPECTED="${CLOUDFLARED_SHA256_AMD64}" ;; \
        *) echo "Unsupported architecture: ${ARCH_CHECK}" && exit 1 ;; \
    esac && \
    echo "Downloading Cloudflared v${CLOUDFLARED_VERSION} for architecture: ${CF_ARCH} (Host: ${ARCH_CHECK})" && \
    BIN="cloudflared-linux-${CF_ARCH}" && \
    curl -fL --retry 5 --retry-delay 3 "https://github.com/cloudflare/cloudflared/releases/download/${CLOUDFLARED_VERSION}/${BIN}" \
    -o /usr/bin/cloudflared && \
    echo "${EXPECTED}  /usr/bin/cloudflared" | sha256sum -c - && \
    chmod +x /usr/bin/cloudflared

# Copy script khởi chạy và làm sạch định dạng dòng
COPY run.sh /run.sh
RUN sed -i 's/\r$//' /run.sh && chmod a+x /run.sh

# No HEALTHCHECK: cloudflared is PID 1 (run.sh ends with exec), so the container stops by itself if it dies.
# A Docker healthcheck made the Supervisor wait for the first check (about 30 s) before the add-on counted as started.

# Ép chạy trực tiếp qua bashio để tránh lỗi syntax "(" của /bin/sh
CMD [ "/usr/bin/with-contenv", "bashio", "/run.sh" ]
