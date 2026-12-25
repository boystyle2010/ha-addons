#!/usr/bin/with-contenv bashio

SOCK="/var/run/tailscale/tailscaled.sock"

# 1. Đọc cấu hình từ UI của Home Assistant (Có giá trị dự phòng khi ẩn trong Unused Options)
AUTH_KEY=$(bashio::config 'auth_key' '')
HOSTNAME=$(bashio::config 'hostname' '')
if bashio::var.is_empty "${HOSTNAME}"; then
    HOSTNAME=$(bashio::info.hostname 2>/dev/null || echo "hass-pi5-pro")
fi
LOGIN_SERVER=$(bashio::config 'login_server' 'https://controlplane.tailscale.com')
ACCEPT_DNS=$(bashio::config 'accept_dns' 'false')
ACCEPT_ROUTES=$(bashio::config 'accept_routes' 'false')
EXIT_NODE_ADV=$(bashio::config 'advertise_exit_node' 'false')
CONNECTOR=$(bashio::config 'advertise_connector' 'false')
ALWAYS_DERP=$(bashio::config 'always_use_derp' 'false')
ENABLE_SSH=$(bashio::config 'enable_ssh' 'false')
SNAT_ROUTES=$(bashio::config 'snat_subnet_routes' 'true')
STATEFUL=$(bashio::config 'stateful_filtering' 'false')
USERSPACE=$(bashio::config 'userspace_networking' 'false')
LOG_SUPPRESS=$(bashio::config 'log_suppression' 'true')
LOG_UPLOAD=$(bashio::config 'log_upload' 'false')
TAILDROP=$(bashio::config 'taildrop' 'false')
SHARE_MODE=$(bashio::config 'share_homeassistant' 'disabled')
SHARE_PORT=$(bashio::config 'share_on_port' '443')
EXTRA_ARGS=$(bashio::config 'extra_args' '')

USE_EXIT_NODE=""
if bashio::config.has_value 'exit_node'; then
    USE_EXIT_NODE=$(bashio::config 'exit_node')
fi

ROUTES_LIST=""
if bashio::config.has_value 'advertise_routes'; then
    ROUTES_LIST=$(bashio::config 'advertise_routes | join(",")')
fi

TAGS_LIST=""
if bashio::config.has_value 'advertise_tags'; then
    for TAG in $(bashio::config 'advertise_tags'); do
        if [[ "${TAG}" =~ ^tag:[A-Za-z][A-Za-z0-9-]*$ ]]; then
            TAGS_LIST="${TAGS_LIST:+${TAGS_LIST},}${TAG}"
        else
            bashio::log.warning "Bỏ qua tag không hợp lệ '${TAG}' (phải có dạng tag:ten-tag)."
        fi
    done
fi

if [ -n "${USE_EXIT_NODE}" ] && bashio::var.true "${EXIT_NODE_ADV}"; then
    bashio::log.warning "Không thể vừa quảng bá exit node vừa dùng exit node khác. Bỏ qua tùy chọn 'exit_node'."
    USE_EXIT_NODE=""
fi

if bashio::var.true "${ALWAYS_DERP}"; then
    export TS_DEBUG_ALWAYS_USE_DERP=true
fi
if ! bashio::var.true "${LOG_UPLOAD}"; then
    export TS_NO_LOGS_NO_SUPPORT=true
fi

# 2. Tối ưu hóa cổng mạng (UDP GRO Forwarding)
if ! bashio::var.true "${USERSPACE}"; then
    # Chưa có mạng lúc khởi động thì lệnh ip lỗi: bỏ qua bước tối ưu, không để add-on dừng (bashio bật errexit + pipefail)
    NETDEV=$(ip -o route get 8.8.8.8 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "dev") {print $(i + 1); exit}}' || true)
    if [ -n "${NETDEV}" ]; then
        bashio::log.info "Đang tối ưu hóa thông lượng UDP GRO trên cổng mạng ${NETDEV}..."
        ethtool -K "${NETDEV}" rx-udp-gro-forwarding on rx-gro-list off 2>/dev/null || true
    fi
fi

# 3. Khởi tạo thư mục lưu trữ trạng thái bền vững
mkdir -p /data/state /var/run/tailscale /run/nginx

TAILSCALED_PID=""
WEB_PID=""
NGINX_PID=""
TAILDROP_PID=""
UP_PID=""
FG_PID=""

cleanup() {
    # Tín hiệu thứ hai không được chạy lại cleanup bên trong chính nó
    trap '' TERM INT
    bashio::log.info "Đang dừng tiến trình Tailscale Pro an toàn..."
    [ -n "${FG_PID}" ] && kill -TERM "${FG_PID}" 2>/dev/null || true
    [ -n "${UP_PID}" ] && kill -TERM "${UP_PID}" 2>/dev/null || true
    [ -n "${TAILDROP_PID}" ] && kill -TERM "${TAILDROP_PID}" 2>/dev/null || true
    [ -n "${NGINX_PID}" ] && kill -TERM "${NGINX_PID}" 2>/dev/null || true
    [ -n "${WEB_PID}" ] && kill -TERM "${WEB_PID}" 2>/dev/null || true
    if [ -n "${TAILSCALED_PID}" ]; then
        kill -TERM "${TAILSCALED_PID}" 2>/dev/null || true
        wait "${TAILSCALED_PID}" 2>/dev/null || true
    fi
    exit 0
}
trap cleanup SIGTERM SIGINT

# Chạy một lệnh có thể treo và chờ nó: bash chỉ xử lý SIGTERM ngay khi đang 'wait', không phải khi lệnh chạy ở foreground
run_wait() {
    local rc=0
    "$@" &
    FG_PID=$!
    wait "${FG_PID}" || rc=$?
    FG_PID=""
    return "${rc}"
}

TAILSCALED_ARGS=(
    "--state=/data/state/tailscaled.state"
    "--statedir=/data/state"
    "--socket=${SOCK}"
    "--port=41641"
)
if bashio::var.true "${USERSPACE}"; then
    bashio::log.info "Chế độ userspace networking: sẽ không tạo card mạng tailscale0."
    TAILSCALED_ARGS+=("--tun=userspace-networking")
else
    TAILSCALED_ARGS+=("--tun=tailscale0")
fi

# Khởi chạy tailscaled kèm bộ lọc Log Suppression (dùng Process Substitution để giữ đúng PID của tailscaled)
bashio::log.info "Đang khởi chạy tiến trình nền tailscaled..."
if bashio::var.true "${LOG_SUPPRESS}"; then
    tailscaled "${TAILSCALED_ARGS[@]}" > >(awk '
        NR <= 200 { print; fflush(); next }
        NR == 201 { print "[Tailscale Pro] Log suppression enabled: suppressing further tailscaled output after 200 lines (turn off Log suppression in configuration to view all logs)."; fflush() }
    ') 2>&1 &
    TAILSCALED_PID=$!
else
    tailscaled "${TAILSCALED_ARGS[@]}" &
    TAILSCALED_PID=$!
fi

# Đợi socket sẵn sàng (tối đa 15 giây)
WAIT_COUNT=0
while [ ! -S "${SOCK}" ]; do
    if ! kill -0 "${TAILSCALED_PID}" 2>/dev/null; then
        bashio::log.error "tailscaled đã thoát ngay khi khởi động."
        exit 1
    fi
    sleep 1
    WAIT_COUNT=$((WAIT_COUNT + 1))
    if [ "${WAIT_COUNT}" -ge 15 ]; then
        bashio::log.error "Không thể khởi tạo socket tailscaled! Đang thoát..."
        kill -TERM "${TAILSCALED_PID}" 2>/dev/null || true
        exit 1
    fi
done

# 4. Khởi chạy giao diện Web UI cho Home Assistant Ingress (Cổng 5252 -> 5253)
bashio::log.info "Đang khởi chạy máy chủ Web UI nội bộ cho Home Assistant Ingress (Cổng 5252)..."
tailscale --socket="${SOCK}" set --webclient=false 2>/dev/null || true
tailscale --socket="${SOCK}" web --listen=127.0.0.1:5253 &
WEB_PID=$!

cat > /etc/nginx/http.d/ingress.conf <<'EOF'
server {
    listen 5252;
    allow 127.0.0.1;
    allow 172.30.32.2;
    deny all;

    access_log off;

    location / {
        proxy_pass http://127.0.0.1:5253;
        proxy_http_version 1.1;
        proxy_set_header Host "127.0.0.1:5253";
        proxy_set_header Origin "http://127.0.0.1:5253";
        proxy_set_header Referer "http://127.0.0.1:5253/";
        proxy_set_header X-Forwarded-For "";
        proxy_set_header X-Forwarded-Host "";
        proxy_set_header X-Forwarded-Proto "";
        proxy_buffering off;
    }
}
EOF
rm -f /etc/nginx/http.d/default.conf
nginx -g "daemon off;" &
NGINX_PID=$!

# 5. Xây dựng tham số cấu hình Tailscale
UP_ARGS=(
    "--hostname=${HOSTNAME}"
    "--reset"
)

if ! bashio::var.is_empty "${LOGIN_SERVER}" && [ "${LOGIN_SERVER}" != "https://controlplane.tailscale.com" ]; then
    UP_ARGS+=("--login-server=${LOGIN_SERVER}")
fi

if ! bashio::var.is_empty "${AUTH_KEY}"; then
    UP_ARGS+=("--authkey=${AUTH_KEY}")
fi

if bashio::var.true "${EXIT_NODE_ADV}"; then
    UP_ARGS+=("--advertise-exit-node")
fi

if bashio::var.true "${CONNECTOR}"; then
    UP_ARGS+=("--advertise-connector")
fi

if [ -n "${ROUTES_LIST}" ]; then
    UP_ARGS+=("--advertise-routes=${ROUTES_LIST}")
fi

if [ -n "${TAGS_LIST}" ]; then
    UP_ARGS+=("--advertise-tags=${TAGS_LIST}")
fi

if [ -n "${USE_EXIT_NODE}" ]; then
    UP_ARGS+=("--exit-node=${USE_EXIT_NODE}")
fi

if bashio::var.true "${ACCEPT_ROUTES}"; then
    UP_ARGS+=("--accept-routes")
else
    UP_ARGS+=("--accept-routes=false")
fi

if bashio::var.true "${ACCEPT_DNS}"; then
    UP_ARGS+=("--accept-dns")
else
    UP_ARGS+=("--accept-dns=false")
fi

if bashio::var.true "${ENABLE_SSH}"; then
    UP_ARGS+=("--ssh")
fi

if bashio::var.false "${SNAT_ROUTES}"; then
    UP_ARGS+=("--snat-subnet-routes=false")
fi

if bashio::var.true "${STATEFUL}"; then
    UP_ARGS+=("--stateful-filtering")
fi

if ! bashio::var.is_empty "${EXTRA_ARGS}"; then
    # shellcheck disable=SC2206
    UP_ARGS+=(${EXTRA_ARGS})
fi

# 6. Kết nối Tailscale
SAFE_ARGS="${UP_ARGS[*]}"
if ! bashio::var.is_empty "${AUTH_KEY}"; then
    SAFE_ARGS="${SAFE_ARGS//"${AUTH_KEY}"/***}"
fi
bashio::log.info "Đang áp dụng cấu hình Tailscale Pro: ${SAFE_ARGS}"
tailscale --socket="${SOCK}" up "${UP_ARGS[@]}" &
UP_PID=$!

# Hàm thiết lập Serve / Funnel, Taildrop và Taildrive sau khi kết nối thành công
apply_post_connect_features() {
    # 6.1. Serve / Funnel
    case "${SHARE_MODE}" in
        serve|funnel)
            if [ "${SHARE_MODE}" = "funnel" ] && ! [[ "${SHARE_PORT}" =~ ^(443|8443|10000)$ ]]; then
                bashio::log.warning "Funnel chỉ hỗ trợ cổng 443, 8443 hoặc 10000 (đang đặt ${SHARE_PORT}). Bỏ qua chia sẻ."
            else
                tailscale --socket="${SOCK}" serve reset >/dev/null 2>&1 || true
                if run_wait tailscale --socket="${SOCK}" "${SHARE_MODE}" --bg --https="${SHARE_PORT}" "http://127.0.0.1:8123"; then
                    bashio::log.info "✅ Đã bật ${SHARE_MODE} cho Home Assistant trên cổng ${SHARE_PORT}."
                else
                    bashio::log.warning "Không bật được ${SHARE_MODE}. Hãy kiểm tra HTTPS Certificates trong Tailscale Admin Console."
                fi
            fi
            ;;
        *)
            tailscale --socket="${SOCK}" serve reset >/dev/null 2>&1 || true
            ;;
    esac

    # 6.2. Taildrop (Nhận file lưu vào /share/taildrop)
    if bashio::var.true "${TAILDROP}"; then
        mkdir -p /share/taildrop
        if [ -z "${TAILDROP_PID}" ] || ! kill -0 "${TAILDROP_PID}" 2>/dev/null; then
            bashio::log.info "📂 Đang kích hoạt dịch vụ nhận file Taildrop (Lưu tại /share/taildrop)..."
            tailscale --socket="${SOCK}" file get --loop --verbose --conflict=rename /share/taildrop &
            TAILDROP_PID=$!
        fi
    fi

    # 6.3. Taildrive shares
    declare -A DRIVE_MAP=(
        ["addons"]="/addons"
        ["addon_configs"]="/addon_configs"
        ["backup"]="/backup"
        ["config"]="/homeassistant"
        ["media"]="/media"
        ["share"]="/share"
        ["ssl"]="/ssl"
    )
    for SHARE_NAME in "${!DRIVE_MAP[@]}"; do
        SHARE_PATH="${DRIVE_MAP[$SHARE_NAME]}"
        if [ ! -d "${SHARE_PATH}" ] && [ "${SHARE_NAME}" = "config" ] && [ -d "/config" ]; then
            SHARE_PATH="/config"
        fi
        if bashio::config.true "taildrive.${SHARE_NAME}"; then
            if [ -d "${SHARE_PATH}" ]; then
                tailscale --socket="${SOCK}" drive share "${SHARE_NAME}" "${SHARE_PATH}" >/dev/null 2>&1 && \
                    bashio::log.info "🗂️ Đã chia sẻ Taildrive: ${SHARE_NAME} -> ${SHARE_PATH}" || \
                    bashio::log.warning "Không thể chia sẻ Taildrive '${SHARE_NAME}' (Hãy kiểm tra quyền ACLs trên Tailscale Admin)."
            fi
        else
            tailscale --socket="${SOCK}" drive unshare "${SHARE_NAME}" >/dev/null 2>&1 || true
        fi
    done
}

bashio::log.info "✅ Tailscale Pro đã hoạt động và bắt đầu chế độ giám sát sức khỏe đường truyền (Health Monitor)!"

# 7. Vòng lặp kiểm tra sức khỏe đường truyền & tự phục hồi (mỗi 60 giây)
FAIL_COUNT=0
FEATURES_APPLIED=0
while kill -0 "${TAILSCALED_PID}" 2>/dev/null; do
    run_wait sleep 60 || true

    if ! kill -0 "${WEB_PID}" 2>/dev/null; then
        bashio::log.warning "Tiến trình Web UI bị dừng, đang khởi chạy lại..."
        tailscale --socket="${SOCK}" web --listen=127.0.0.1:5253 &
        WEB_PID=$!
    fi

    STATE=$(tailscale --socket="${SOCK}" status --json 2>/dev/null | jq -r '.BackendState // "Unknown"' 2>/dev/null) || STATE=""
    # tailscaled không trả lời: tính là một lần lỗi, không để add-on thoát ngay
    [ -n "${STATE}" ] || STATE="Unknown"

    if [ "${STATE}" == "Running" ]; then
        FAIL_COUNT=0
        if [ "${FEATURES_APPLIED}" -eq 0 ]; then
            apply_post_connect_features || true
            FEATURES_APPLIED=1
        fi
    elif [ "${STATE}" == "NeedsLogin" ] || [ "${STATE}" == "Starting" ]; then
        bashio::log.warning "Tailscale đang ở trạng thái '${STATE}'. Vui lòng kiểm tra Auth Key hoặc đăng nhập qua Web UI."
    else
        FAIL_COUNT=$((FAIL_COUNT + 1))
        bashio::log.warning "⚠️ Đường truyền Tailscale không ổn định (Trạng thái: ${STATE} - Lần ${FAIL_COUNT}/3). Đang thử kích hoạt lại..."
        # 'up' chờ tới khi kết nối được: giới hạn để vòng giám sát còn chạy tiếp
        run_wait timeout 30 tailscale --socket="${SOCK}" up "${UP_ARGS[@]}" || true

        if [ "${FAIL_COUNT}" -ge 3 ]; then
            bashio::log.error "❌ Đường truyền bị treo quá 3 lần liên tiếp. Đang thoát để Home Assistant Watchdog khởi động lại mới hoàn toàn!"
            kill -TERM "${TAILSCALED_PID}" 2>/dev/null || true
            exit 1
        fi
    fi
done

bashio::log.error "Tiến trình tailscaled đã dừng đột ngột!"
exit 1
