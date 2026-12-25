#!/usr/bin/with-contenv bashio

HOST_ARCH=$(uname -m)
bashio::log.info "==================================================="
bashio::log.info " Starting Cloudflared Pro Add-on (Arch: ${HOST_ARCH})"
bashio::log.info " Binary version: $(cloudflared --version)"
bashio::log.info "==================================================="

TOKEN=$(bashio::config 'tunnel_token')
PROTOCOL=$(bashio::config 'protocol')
LOG_LEVEL=$(bashio::config 'log_level')
METRICS_PORT=$(bashio::config 'metrics_port')
EDGE_IP_RAW=$(bashio::config 'edge_ip_version')
RETRIES=$(bashio::config 'retries')
GRACE_PERIOD=$(bashio::config 'grace_period')

case "${EDGE_IP_RAW}" in
    "IPv4"|"4")
        EDGE_IP="4"
        ;;
    "IPv6"|"6")
        EDGE_IP="6"
        ;;
    *)
        EDGE_IP="auto"
        ;;
esac

ARGS=("tunnel" "--no-autoupdate")
ARGS+=("--protocol" "${PROTOCOL}")
ARGS+=("--loglevel" "${LOG_LEVEL}")
ARGS+=("--edge-ip-version" "${EDGE_IP}")
ARGS+=("--retries" "${RETRIES}")
ARGS+=("--grace-period" "${GRACE_PERIOD}")

bashio::log.info "Connection settings: Protocol=${PROTOCOL} | Edge IP=${EDGE_IP_RAW} (${EDGE_IP}) | Retries=${RETRIES}"

if [ -n "${METRICS_PORT}" ] && [ "${METRICS_PORT}" != "0" ] && [ "${METRICS_PORT}" != "null" ]; then
    ARGS+=("--metrics" "0.0.0.0:${METRICS_PORT}")
    bashio::log.info "Prometheus Metrics & Healthcheck enabled on port: ${METRICS_PORT}"
else
    ARGS+=("--metrics" "127.0.0.1:49999")
    bashio::log.info "Internal Healthcheck endpoint enabled on 127.0.0.1:49999/ready"
fi

if bashio::config.true 'post_quantum'; then
    ARGS+=("--post-quantum")
    bashio::log.info "Post-Quantum Cryptography enabled."
fi

# custom_flags: one list item per flag (a value may follow after a space or "="). Read item by item so that
# characters such as * or ? are never expanded by the shell.
if bashio::config.has_value 'custom_flags'; then
    # bashio prints one item per line, the last one without a line end ('custom_flags|.[]' printed them several times)
    while IFS= read -r item || [ -n "${item}" ]; do
        [ -z "${item}" ] && continue
        read -r -a parts <<< "${item}"
        for part in "${parts[@]}"; do
            case "${part}" in
                --token|--token=*)
                    bashio::log.warning "Ignoring '--token' in custom_flags: use the tunnel_token option instead."
                    [ "${part}" != "--token" ] || break    # the rest of this item is the token
                    ;;
                *)
                    ARGS+=("${part}")
                    ;;
            esac
        done
    done < <(bashio::config 'custom_flags')
fi

# Chứng chỉ đăng nhập Cloudflare (toàn quyền DNS/tunnel của tài khoản) và credentials được giữ trong /data,
# thư mục riêng của add-on, KHÔNG để trong /share (mọi add-on khác và người dùng Samba/WebDAV đều đọc được).
CF_DIR="/data/cloudflared"
CF_HOME="${CF_DIR}/home"                       # cloudflared keeps its login certificate in $HOME/.cloudflared
CERT_FILE="${CF_HOME}/.cloudflared/cert.pem"
CRED_FILE="${CF_DIR}/credentials.json"
CONFIG_FILE="${CF_DIR}/config.yml"
OLD_DIR="/share/cloudflared"

# bashio runs this script with errexit, nounset and pipefail: a command that may fail needs its own message, or the
# add-on stops without saying why.

# drop_if_same <file in /share> <file in /data> <what it is>: deletes the copy in /share when /data has the same one,
# else only warns (it may belong to another tunnel or account).
drop_if_same() {
    if cmp -s "$1" "$2"; then
        if rm -f "$1"; then
            bashio::log.notice "Deleted $1: the add-on's private storage already has the same $3."
        else
            bashio::log.warning "Could not delete $1 ($3). Delete it yourself: other add-ons and file-sharing users can read it."
        fi
    else
        bashio::log.warning "$1 ($3) is not used by the add-on, and other add-ons and file-sharing users can read it. Delete that file if you do not need it."
    fi
}

# import_secret <file in /share> <file in /data> <what it is>: moves it to /data unless /data already has one.
import_secret() {
    [ -f "$1" ] || return 0
    if [ -f "$2" ]; then
        drop_if_same "$@"
    elif cp "$1" "$2.tmp" && chmod 600 "$2.tmp" && mv -f "$2.tmp" "$2"; then
        bashio::log.notice "Copied $1 ($3) to the add-on's private storage."
        drop_if_same "$@"
    else
        rm -f "$2.tmp" || true
        bashio::log.error "Could not move $1 ($3) to the add-on's private storage. It is still readable by other add-ons and file-sharing users."
    fi
}

# Chuyển dữ liệu cũ (hoặc credentials bạn tự đặt vào) từ /share/cloudflared sang /data/cloudflared. Also with a
# tunnel_token: the files are secrets whether this run uses them or not.
if mkdir -p "${CF_HOME}/.cloudflared" && chmod 700 "${CF_DIR}" "${CF_HOME}" "${CF_HOME}/.cloudflared"; then
    import_secret "${OLD_DIR}/credentials.json" "${CRED_FILE}" "tunnel credentials"
    import_secret "${OLD_DIR}/home/.cloudflared/cert.pem" "${CERT_FILE}" "Cloudflare login certificate"
    for f in "${OLD_DIR}"/home/.cloudflared/*.json; do
        [ ! -f "${f}" ] || drop_if_same "${f}" "${CRED_FILE}" "tunnel credentials"
    done
    for f in "${CRED_FILE}" "${CERT_FILE}"; do
        [ ! -f "${f}" ] || chmod 600 "${f}" || bashio::log.warning "Could not make ${f} private (chmod 600)."
    done
else
    bashio::log.error "Could not prepare the add-on's private storage ${CF_DIR}."
fi
# Giữ thư mục nếu người dùng còn file khác
rmdir "${OLD_DIR}/home/.cloudflared" "${OLD_DIR}/home" "${OLD_DIR}" 2>/dev/null || true

if bashio::config.has_value 'tunnel_token'; then
    bashio::log.info "Operating Mode: Remote Managed Tunnel (Zero Trust Token)"
    # Token qua biến môi trường thay vì dòng lệnh (không lộ trong danh sách tiến trình 'ps')
    export TUNNEL_TOKEN="${TOKEN}"
    ARGS+=("run")
else
    bashio::log.info "Operating Mode: Local Configuration (managed by this add-on)"
    # Routes written there by old versions
    rm -f "${OLD_DIR}/config.yml" 2>/dev/null || true
    rmdir "${OLD_DIR}" 2>/dev/null || true
    EXT_HOST=$(bashio::config 'external_hostname')
    [ "${EXT_HOST}" = "null" ] && EXT_HOST=""
    HOST_COUNT=$(bashio::config 'additional_hosts|length' 2>/dev/null || echo 0)
    [[ "${HOST_COUNT}" =~ ^[0-9]+$ ]] || HOST_COUNT=0

    # No hostname left: the tunnel must not start with the routes of an earlier configuration
    if [ -z "${EXT_HOST}" ] && [ "${HOST_COUNT}" -eq 0 ]; then
        rm -f "${CONFIG_FILE}" || bashio::log.warning "Could not delete the old routes ${CONFIG_FILE}; they are not used."
        bashio::log.fatal "No Tunnel Token provided, and nothing to expose: the tunnel is not started. Set tunnel_token, or external_hostname / additional_hosts. DNS records made earlier stay in Cloudflare until you delete them there."
        exit 1
    fi

    TUNNEL_NAME=$(bashio::config 'tunnel_name')
    if [ -z "${TUNNEL_NAME}" ] || [ "${TUNNEL_NAME}" = "null" ]; then TUNNEL_NAME="homeassistant"; fi

    # Where do hostnames that are not listed go? (safe default: 404)
    CATCH_ALL=$(bashio::config 'catch_all_service')
    if bashio::config.true 'nginx_proxy_manager'; then
        CATCH_ALL="http://a0d7b954-nginxproxymanager:80"
        bashio::log.info "Nginx Proxy Manager enabled: unlisted hostnames go to ${CATCH_ALL}"
    elif [ -z "${CATCH_ALL}" ] || [ "${CATCH_ALL}" = "null" ]; then
        CATCH_ALL="http_status:404"
    fi

    # Step 1: log in to Cloudflare once (the URL appears in this log), then create the tunnel.
    if [ ! -f "${CRED_FILE}" ]; then
        if [ ! -f "${CERT_FILE}" ]; then
            bashio::log.notice "First start: open the URL shown below in a browser, log in to Cloudflare and choose your domain. You have 10 minutes."
            HOME="${CF_HOME}" timeout 600 cloudflared tunnel login || true
            if [ ! -f "${CERT_FILE}" ]; then
                bashio::log.fatal "Cloudflare login was not completed. Restart the add-on to try again, or use the tunnel_token option."
                exit 1
            fi
        fi
        bashio::log.info "Creating tunnel '${TUNNEL_NAME}'..."
        if ! CREATE_OUT=$(HOME="${CF_HOME}" cloudflared tunnel create "${TUNNEL_NAME}" 2>&1); then
            bashio::log.error "${CREATE_OUT}"
            bashio::log.fatal "Could not create the tunnel. If a tunnel named '${TUNNEL_NAME}' already exists, choose another tunnel_name or delete it in the Cloudflare dashboard."
            exit 1
        fi
        NEW_ID=$(printf '%s' "${CREATE_OUT}" | grep -oE '[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}' | head -1 || true)
        if [ -z "${NEW_ID}" ] || [ ! -f "${CF_HOME}/.cloudflared/${NEW_ID}.json" ]; then
            bashio::log.error "${CREATE_OUT}"
            bashio::log.fatal "Tunnel created, but its credentials file was not found."
            exit 1
        fi
        cp "${CF_HOME}/.cloudflared/${NEW_ID}.json" "${CRED_FILE}"
        chmod 600 "${CRED_FILE}"
    fi

    TUNNEL_ID=$(jq -r '.TunnelID // empty' "${CRED_FILE}" 2>/dev/null || true)
    if [ -z "${TUNNEL_ID}" ]; then
        bashio::log.fatal "${CRED_FILE} is not a valid tunnel credentials file."
        exit 1
    fi

    # Step 2: write the routing file from the options.
    bashio::log.info "Generating Ingress rules for tunnel ${TUNNEL_ID}"
    # Written next to it and moved into place, so a write that fails never leaves half a file
    DNS_HOSTS=()
    [ -n "${EXT_HOST}" ] && DNS_HOSTS+=("${EXT_HOST}")
    CONFIG_TEXT="tunnel: ${TUNNEL_ID}
credentials-file: ${CRED_FILE}
ingress:"
    [ -n "${EXT_HOST}" ] && CONFIG_TEXT+="
  - hostname: \"${EXT_HOST}\"
    service: http://homeassistant:8123"
    for host in $(bashio::config 'additional_hosts|keys'); do
        H_NAME=$(bashio::config "additional_hosts[${host}].hostname")
        H_SVC=$(bashio::config "additional_hosts[${host}].service")
        H_TLS=$(bashio::config "additional_hosts[${host}].no_tls_verify")
        H_HEADER=$(bashio::config "additional_hosts[${host}].http_host_header")
        [ "${H_HEADER}" = "null" ] && H_HEADER=""
        DNS_HOSTS+=("${H_NAME}")

        CONFIG_TEXT+="
  - hostname: \"${H_NAME}\"
    service: ${H_SVC}"
        if [ "${H_TLS}" = "true" ] || [ -n "${H_HEADER}" ]; then
            CONFIG_TEXT+="
    originRequest:"
            [ "${H_TLS}" = "true" ] && CONFIG_TEXT+="
      noTLSVerify: true"
            [ -n "${H_HEADER}" ] && CONFIG_TEXT+="
      httpHostHeader: \"${H_HEADER}\""
        fi
    done
    CONFIG_TEXT+="
  - service: ${CATCH_ALL}"
    if ! { printf '%s\n' "${CONFIG_TEXT}" > "${CONFIG_FILE}.tmp" && mv -f "${CONFIG_FILE}.tmp" "${CONFIG_FILE}"; }; then
        bashio::log.fatal "Could not write ${CONFIG_FILE}. The tunnel is not started, because the routes on disk may be old ones."
        exit 1
    fi

    # Step 3: point each hostname at the tunnel (needs the login certificate from step 1).
    # An existing DNS record that points somewhere else is only replaced when overwrite_dns is enabled.
    DNS_FLAGS=()
    if bashio::config.true 'overwrite_dns'; then
        DNS_FLAGS+=("--overwrite-dns")
        bashio::log.warning "overwrite_dns is enabled: existing DNS records with the same names will be replaced."
    fi
    if [ -f "${CERT_FILE}" ]; then
        for H in "${DNS_HOSTS[@]}"; do
            if DNS_OUT=$(HOME="${CF_HOME}" cloudflared tunnel route dns "${DNS_FLAGS[@]}" "${TUNNEL_ID}" "${H}" 2>&1); then
                bashio::log.info "DNS record ready: ${H}"
            else
                bashio::log.warning "Could not set the DNS record for ${H}: $(printf '%s' "${DNS_OUT}" | tail -n 1)"
                bashio::log.warning "If a record with this name already exists, delete it in Cloudflare, enable overwrite_dns, or point it yourself (CNAME to ${TUNNEL_ID}.cfargotunnel.com)."
            fi
        done
    else
        bashio::log.info "DNS records are not updated automatically (no login certificate). Make sure each hostname has a CNAME to ${TUNNEL_ID}.cfargotunnel.com."
    fi

    ARGS+=("--config" "${CONFIG_FILE}" "run")
fi

exec /usr/bin/cloudflared "${ARGS[@]}"
