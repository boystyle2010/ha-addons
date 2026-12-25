#!/usr/bin/with-contenv bashio
set -e

ADDON_VERSION=$(bashio::app.version)
# Shown in the Web UI (About); the Docker image sets it in its Dockerfile
export APP_VERSION="$ADDON_VERSION"
bashio::log.info "--------------------------------------------------------"
bashio::log.info " Initializing OmniDrive Pro v${ADDON_VERSION} (Multi-Protocol)"
bashio::log.info "--------------------------------------------------------"

CONFIG_PATH=/data/options.json
UI_DIR=/usr/share/omnidrive/ui
ROOT_DIR=/var/webdav_root
WEBDAV_PORT=8090
INGRESS_PORT=8099
API_PORT=8098
WPRO_DATA=/data/wpro

mkdir -p "$WPRO_DATA"
touch "$WPRO_DATA/audit.jsonl"
[ ! -f "$WPRO_DATA/shares.json" ] && echo "{}" > "$WPRO_DATA/shares.json"
# SFTP / FTP accounts may pass through this folder but not list it or read the log, the share links' tokens or accounts
chmod 711 "$WPRO_DATA"
chmod 640 "$WPRO_DATA/audit.jsonl" && chmod 600 "$WPRO_DATA/shares.json"

# Theo dõi PID các dịch vụ nền để dừng êm khi Supervisor tắt Add-on
SMBD_PID=""
SSHD_PID=""
VSFTPD_PID=""
API_PID=""
WEB_PID=""

cleanup() {
    # smbd passes the signal on to its whole process group, this script too: without this, cleanup would start again
    # inside itself and its 'wait' never end (the container was then killed after the stop timeout)
    trap '' TERM INT
    bashio::log.info "Shutting down OmniDrive Pro services gracefully..."
    [ -n "${WEB_PID}" ]    && kill -TERM "${WEB_PID}" 2>/dev/null || true
    [ -n "${API_PID}" ]    && kill -TERM "${API_PID}" 2>/dev/null || true
    [ -n "${SMBD_PID}" ]   && kill -TERM "${SMBD_PID}" 2>/dev/null || true
    [ -n "${SSHD_PID}" ]   && kill -TERM "${SSHD_PID}" 2>/dev/null || true
    [ -n "${VSFTPD_PID}" ] && kill -TERM "${VSFTPD_PID}" 2>/dev/null || true
    wait 2>/dev/null || true
    exit 0
}
trap cleanup SIGTERM SIGINT

# Chạy một dịch vụ nền và tự khởi động lại nếu nó bị dừng/crash (watchdog của Supervisor chỉ kiểm tra cổng 8090).
# Cách dùng: supervise "<tên>" <quiet:0|1> lệnh [tham số...]   -> PID của vòng giám sát nằm trong $SUPERVISE_PID
# quiet=1: output của dịch vụ không đưa ra log thường xuyên mà ghi vào một file tạm; khi dịch vụ dừng, vài dòng cuối
# (ví dụ "500 OOPS: ..." của vsftpd) được in kèm cảnh báo để biết lý do. Cùng một lỗi chỉ in lại khi nội dung thay đổi.
supervise() {
    local name="$1" quiet="$2"; shift 2
    (
        child=""
        out="/tmp/omnidrive-svc-$(printf '%s' "$name" | tr -c 'A-Za-z0-9' '_').log"
        last_err=""
        trap 'trap "" TERM INT; [ -n "$child" ] && kill -TERM "$child" 2>/dev/null; wait 2>/dev/null; exit 0' TERM INT
        delay=2
        while true; do
            started=$(date +%s)
            # quiet: stdin/stdout/stderr đều là file log (mở đọc-ghi). vsftpd ghi lỗi "500 OOPS" vào fd 0 (kênh điều khiển
            # FTP) chứ không phải stderr, nên nếu fd 0 là /dev/null thì lý do dừng bị mất.
            if [ "$quiet" = "1" ]; then : > "$out"; "$@" 0<>"$out" 1>&0 2>&0 & else "$@" </dev/null & fi
            child=$!
            rc=0; wait "$child" || rc=$?
            child=""
            # Crash ngay sau khi khởi động -> tăng dần thời gian chờ (tối đa 60s) để không spam log
            if [ $(( $(date +%s) - started )) -lt 30 ]; then delay=$(( delay * 2 )); [ "$delay" -gt 60 ] && delay=60; else delay=2; fi
            err=""
            [ "$quiet" = "1" ] && [ -s "$out" ] && err=$(tail -n 5 "$out" | tr -d '\r')
            if [ -n "$err" ] && [ "$err" != "$last_err" ]; then
                bashio::log.warning "${name} stopped (exit code ${rc}); restarting in ${delay}s. Last output:"
                printf '%s\n' "$err" | sed 's/^/          | /'
                last_err="$err"
            else
                bashio::log.warning "${name} stopped (exit code ${rc}); restarting in ${delay}s..."
            fi
            # The pause is the "child" too: TERM ends it at once instead of after up to 60 s
            sleep "$delay" & child=$!
            wait "$child" || true
            child=""
        done
    ) &
    SUPERVISE_PID=$!
}

# 1. Read configuration from Home Assistant UI
UNIFIED_ROOT=$(bashio::config 'unified_root')
SMB_ENABLED=$(bashio::config 'smb_enabled')
SFTP_ENABLED=$(bashio::config 'sftp_enabled')
FTP_ENABLED=$(bashio::config 'ftp_enabled')
SSL=$(bashio::config 'ssl')
CERTFILE=$(bashio::config 'certfile')
KEYFILE=$(bashio::config 'keyfile')
MAX_UPLOAD=$(bashio::config 'max_upload_size')
FANCY_UI=$(bashio::config 'fancy_ui')
SHOW_DOTFILES=$(bashio::config 'show_dotfiles')
LOG_LEVEL=$(bashio::config 'log_level')
ROOT_ACCESS=$(bashio::config 'root_access')
ENABLE_TERMINAL=$(bashio::config 'enable_terminal')
LOCK_ROOT=$(bashio::config 'lock_root')
TRUSTED_PROXIES=$(bashio::config 'trusted_proxies' 2>/dev/null || true)
if [ -z "$TRUSTED_PROXIES" ] || [ "$TRUSTED_PROXIES" = "null" ]; then TRUSTED_PROXIES="172.30.33.0/24,127.0.0.1"; fi
# Giá trị mặc định cũ (172.16.0.0/12) tin cả gateway Docker -> client LAN có thể giả mạo X-Forwarded-For
if [ "${TRUSTED_PROXIES// /}" = "172.16.0.0/12,127.0.0.0/8" ]; then
    TRUSTED_PROXIES="172.30.33.0/24,127.0.0.1"
    bashio::log.warning "trusted_proxies still had the old, too broad default (172.16.0.0/12). Using ${TRUSTED_PROXIES} (Home Assistant add-ons such as Cloudflared / NPM) instead. Set it explicitly to override."
fi

export ROOT_ACCESS ENABLE_TERMINAL LOCK_ROOT

# Không cho tiến trình không phải root (Web Terminal) đọc token Supervisor hay mật khẩu trong options.json
chmod -R go-rwx /run/s6/container_environment 2>/dev/null || true
chmod 600 "$CONFIG_PATH" 2>/dev/null || true

# Thông tin hiển thị trong "Connect Hub" (footer.html đọc qua /__wpro_api/protocols)
LAN_IP=$(bashio::config 'lan_ip' 2>/dev/null || true)
[ "$LAN_IP" = "null" ] && LAN_IP=""
if [ -z "$LAN_IP" ]; then
    LAN_IP=$(curl -fsS --max-time 5 -H "Authorization: Bearer ${SUPERVISOR_TOKEN}" http://supervisor/network/info 2>/dev/null \
        | jq -r '[.data.interfaces[]? | select((.connected // true) and ((.ipv4.address // []) | length > 0))] | ((map(select(.primary))[0]) // .[0]) | .ipv4.address[0] // empty' 2>/dev/null \
        | cut -d/ -f1 || true)
fi
[ "$LAN_IP" = "null" ] && LAN_IP=""
if [ -z "$LAN_IP" ]; then
    bashio::log.warning "Could not detect the LAN IP automatically (needs 'hassio_api: true' in config.yaml). Set 'lan_ip' in the add-on configuration, otherwise the Connect Hub shows the address you browse with."
fi
PUBLIC_URL=$(bashio::config 'public_url' 2>/dev/null || true)
[ "$PUBLIC_URL" = "null" ] && PUBLIC_URL=""

host_port() {
    local p
    p=$(bashio::app.port "$1" 2>/dev/null || bashio::addon.port "$1" 2>/dev/null || true)
    if [[ "$p" =~ ^[0-9]+$ ]]; then echo "$p"; else echo "${1%/*}"; fi
}
SMB_PORT=$(host_port 445/tcp)
SFTP_PORT=$(host_port 2222/tcp)
FTP_PORT=$(host_port 2121/tcp)
EXT_PORT=$(host_port 8090/tcp)
SHARE_ZIP_MAX_MB=$(bashio::config 'share_zip_max_mb' 2>/dev/null || true)
if ! [[ "$SHARE_ZIP_MAX_MB" =~ ^[0-9]+$ ]]; then SHARE_ZIP_MAX_MB=2048; fi
export WPRO_PLATFORM=ha
INGRESS_TOKEN=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d " \n")
export INGRESS_TOKEN
EXTERNAL_PORT="$EXT_PORT"
export LAN_IP PUBLIC_URL SMB_PORT SFTP_PORT FTP_PORT EXT_PORT EXTERNAL_PORT SHARE_ZIP_MAX_MB
bashio::log.info "Connect Hub: LAN_IP='${LAN_IP}' PUBLIC_URL='${PUBLIC_URL}'"

# Shares of the configuration that are turned on, one a line: "ok <index>" or "skip <name>: <reason>". Used for the links
# below and, copied into it, by wpro_smbconf.sh. Not served: names Samba uses itself (a second [OmniDrive] section would
# take over its "wide links = yes", so plain users could follow links out of the share), a name listed twice (Samba
# ignores upper / lower case and merges both), an empty / unusable name or path. Same function as in entrypoint.sh of
# omnidrive-pro-docker, same rules as its web server (skippedShares): change all of them.
share_list() {
    jq -r '
        def bad: test("[\\x00-\\x1f\\x7f]");
        reduce ((.shares // []) | to_entries[]) as $e ({seen: {}, out: []};
            if $e.value.enabled == false then . else
                (($e.value.name // "") | tostring) as $name | (($e.value.path // "") | tostring) as $path
                | ($name | gsub("^\\s+|\\s+$"; "") | ascii_downcase) as $key
                | (if $key == "" or $key == "." or $key == ".." or ($name | bad or test("[\\[\\]/]")) then "the name is empty or has characters that are not allowed"
                   elif $key | IN("global", "homes", "printers", "omnidrive") then "the name is reserved"
                   elif ($path | (startswith("/") | not) or bad) then "the path is empty or not an absolute path"
                   elif .seen[$key] then "another share has the same name (upper / lower case does not count)"
                   else "" end) as $why
                | if $why == "" then .seen[$key] = true | .out += ["ok \($e.key)"]
                  else .out += ["skip \($name | tojson): \($why)"] end
            end)
        | .out[]' "$CONFIG_PATH"
}

# 2. Prepare the unified root directory (/var/webdav_root)
mkdir -p "$ROOT_DIR"
find "${ROOT_DIR:?}" -mindepth 1 -maxdepth 1 -type l -delete

SHARE_LIST=$(share_list)
while read -r state i; do
    [ "$state" = "skip" ] && bashio::log.warning "SHARE NOT SERVED: ${i}. Change this entry under 'shares' in the add-on Configuration tab and restart the add-on."
    [ "$state" = "ok" ] || continue
    SHARE_NAME=$(jq -r ".shares[$i].name" "$CONFIG_PATH")
    SHARE_PATH=$(jq -r ".shares[$i].path" "$CONFIG_PATH")

    if [ ! -d "$SHARE_PATH" ] && ! mkdir -p "$SHARE_PATH"; then
        bashio::log.warning "Share '${SHARE_NAME}': cannot create the folder ${SHARE_PATH}, no link made for it."
        continue
    fi
    # ln would put the link INSIDE a real folder of that name
    if [ -e "${ROOT_DIR}/${SHARE_NAME}" ] && [ ! -L "${ROOT_DIR}/${SHARE_NAME}" ]; then
        bashio::log.warning "Share '${SHARE_NAME}': ${ROOT_DIR}/${SHARE_NAME} is a real file or folder, no link made for it. Move or rename it and restart."
        continue
    fi
    ln -sfn "$SHARE_PATH" "${ROOT_DIR}/${SHARE_NAME}"
done <<< "$SHARE_LIST"


# 3. Accounts (users[] of the configuration -> /data/wpro/users.json, system / SFTP / FTP / SMB passwords):
# "omnidrive users -platform ha" (was wpro_users.py). The configuration keeps no hash; an empty password keeps the
# stored one.
addgroup -S omnidrive 2>/dev/null || true

if bashio::var.true "$SMB_ENABLED"; then
    mkdir -p /var/lib/samba /data/wpro/samba
    chmod 700 /data/wpro/samba
    if [ ! -L /var/lib/samba/private ]; then
        cp -a /var/lib/samba/private/. /data/wpro/samba/ 2>/dev/null || true
        rm -rf /var/lib/samba/private
        ln -s /data/wpro/samba /var/lib/samba/private
    fi
fi

set +e
SMB_ENABLED_RESOLVED="$SMB_ENABLED" /usr/local/bin/omnidrive users -platform ha -config "$CONFIG_PATH" -data-dir "$WPRO_DATA" -root "$ROOT_DIR"
USERS_RC=$?
set -e
[ "$USERS_RC" -eq 0 ] || bashio::exit.nok "Account provisioning failed (see the error above)."

ADMIN_USERS=$(cat /data/wpro/admin_users.txt 2>/dev/null | tr -s ' ' | xargs || true)
# "omnidrive users" already refuses this; checked here too because an empty list means "everyone" to Samba
[ -n "$ADMIN_USERS" ] || bashio::exit.nok "No admin account: OmniDrive Pro will not start without one. Open the add-on Configuration tab -> users, add an account with role: admin and a password, save and start the add-on again."

# Sau khi áp dụng, xóa trắng ô mật khẩu trong cấu hình add-on
CLEAR_FILE=/data/wpro/clear_pw.json
rm -f /data/wpro/cleared_users.json
if [ -s "$CLEAR_FILE" ] && [ "$(jq 'length' "$CLEAR_FILE" 2>/dev/null || echo 0)" -gt 0 ]; then
    NEW_OPTS=$(jq -c --slurpfile cl "$CLEAR_FILE" '.users |= map(if (.username as $u | ($cl[0] | index($u)) != null) then .password = "" else . end)' "$CONFIG_PATH" 2>/dev/null || true)
    if [ -n "$NEW_OPTS" ] && curl -fsS --max-time 10 -X POST \
            -H "Authorization: Bearer ${SUPERVISOR_TOKEN}" -H "Content-Type: application/json" \
            -d "{\"options\": ${NEW_OPTS}}" http://supervisor/addons/self/options >/dev/null 2>&1; then
        cp "$CLEAR_FILE" /data/wpro/cleared_users.json 2>/dev/null || true
        # The Supervisor writes options.json only when the add-on starts: keep this run's copy the same as the stored
        # configuration, or a later change from the Web UI (Shared folders sends the whole options) would put the
        # password back.
        if printf '%s' "$NEW_OPTS" | jq . > "${CONFIG_PATH}.tmp" 2>/dev/null; then
            chmod 600 "${CONFIG_PATH}.tmp" && mv -f "${CONFIG_PATH}.tmp" "$CONFIG_PATH"
        else
            rm -f "${CONFIG_PATH}.tmp"
        fi
        bashio::log.info "Password field(s) in the configuration were emptied (the real password is stored by the add-on)."
    else
        bashio::log.warning "Could not empty the password field in the configuration automatically. You can empty it by hand; it will NOT be re-applied."
    fi
fi

# Root lock
if bashio::var.true "$LOCK_ROOT"; then
    chmod 0555 "$ROOT_DIR" || true
else
    chmod 0775 "$ROOT_DIR" || true
fi

# 4. SMB / Samba (port 445): smb.conf is written by /usr/local/bin/wpro_smbconf.sh, here at start and again by the
# API when a folder is turned on / off or made read-only in Settings -> Shared folders (with --reload). Same file as
# the Docker image's entrypoint.sh (vfs_fruit for the iPhone Files app / Finder), with root as the file owner.
# Links: every share runs as root, so a link inside a share pointing outside it would take its users to folders they may
# not open, even /data (accounts, passwords). "wide links" is therefore off, like in the web server; only [OmniDrive]
# (admins) has it on: its entries are links to the shares. Clients may not make links either (SMB3 unix extensions are
# on by default since Samba 4.23).
if bashio::var.true "$SMB_ENABLED"; then
    mkdir -p /var/lib/samba/private /var/log/samba /run/samba
    ROOT_WRITABLE="yes"
    bashio::var.true "$LOCK_ROOT" && ROOT_WRITABLE="no"
    SMB_LOG_LEVEL=1
    # iPhone / iPad Files app and macOS Finder: without vfs_fruit the Files app lists the shares but cannot open them
    SMB_APPLE="   vfs objects = catia fruit streams_xattr
   fruit:aapl = yes
   fruit:nfs_aces = no
   fruit:metadata = stream
   fruit:model = MacSamba
   fruit:posix_rename = yes
   fruit:veto_appledouble = no
   fruit:wipe_intentionally_left_blank_rfork = yes
   fruit:delete_empty_adfiles = yes"
    {
        echo '#!/bin/bash'
        echo '# Generated by run.sh: writes /etc/samba/smb.conf from the shares in options.json'
        printf '%s=%q\n' ROOT_DIR "$ROOT_DIR" CONFIG_PATH "$CONFIG_PATH" ROOT_WRITABLE "$ROOT_WRITABLE" \
            SMB_LOG_LEVEL "$SMB_LOG_LEVEL" SMB_APPLE "$SMB_APPLE"
        declare -f share_list
        cat <<'SMBCONF'
ADMIN_USERS=$(cat /data/wpro/admin_users.txt 2>/dev/null | tr -s ' ' | xargs || true)
ALL_USERS=$(cat /data/wpro/all_users.txt 2>/dev/null | tr -s ' ' | xargs || true)
OUT=/etc/samba/smb.conf.tmp
cat <<EOF > "$OUT"
[global]
   workgroup = WORKGROUP
   server string = OmniDrive Pro (Home Assistant)
   security = user
   map to guest = Never
   smb encrypt = desired
   min protocol = SMB2
   unix extensions = no
   smb3 unix extensions = no
   follow symlinks = yes
   wide links = no
   force user = root
   force group = root
   create mask = 0664
   directory mask = 0775
   load printers = no
   printing = bsd
   printcap name = /dev/null
   disable spoolss = yes
   log level = ${SMB_LOG_LEVEL}
${SMB_APPLE}
EOF

# An empty "valid users" lets every account in: a share nobody may open is left out instead
[ -z "$ADMIN_USERS" ] || cat <<EOF >> "$OUT"

[OmniDrive]
   path = ${ROOT_DIR}
   browseable = yes
   writable = ${ROOT_WRITABLE}
   guest ok = no
   valid users = ${ADMIN_USERS}
   wide links = yes
EOF

while read -r state i; do
    [ "$state" = "ok" ] || continue    # skipped ones: logged at start by run.sh
    SHARE_NAME=$(jq -r ".shares[$i].name" "$CONFIG_PATH")
    SHARE_PATH=$(jq -r ".shares[$i].path" "$CONFIG_PATH")
    READ_ONLY=$(jq -r ".shares[$i].read_only" "$CONFIG_PATH")
    ADMIN_ONLY=$(jq -r ".shares[$i].admin_only" "$CONFIG_PATH")
    ALLOWED_STR=$(jq -r "(.shares[$i].allowed_users // []) | map(select(. != null and . != \"\")) | join(\" \")" "$CONFIG_PATH")
    WRITABLE="yes"
    [ "$READ_ONLY" = "true" ] && WRITABLE="no"
    if [ "$ADMIN_ONLY" = "true" ]; then
        VALID_USERS="$ADMIN_USERS"
    elif [ -n "$ALLOWED_STR" ]; then
        VALID_USERS=$(printf '%s %s\n' "$ADMIN_USERS" "$ALLOWED_STR" | tr ' ' '\n' | awk 'NF && !seen[$0]++' | tr '\n' ' ' | xargs)
    else
        VALID_USERS="$ALL_USERS"
    fi
    [ -n "$VALID_USERS" ] || continue
    cat <<EOF >> "$OUT"

[${SHARE_NAME}]
   path = ${SHARE_PATH}
   browseable = yes
   writable = ${WRITABLE}
   guest ok = no
   valid users = ${VALID_USERS}
   force user = root
   force group = root
EOF
done < <(share_list)

mv -f "$OUT" /etc/samba/smb.conf
# --reload [share ...]: smbd re-reads smb.conf; clients connected to a changed share are dropped so they reconnect
# with the new settings (closing only the share leaves the iPhone Files app on "Content Unavailable")
if [ "${1:-}" = "--reload" ]; then
    shift
    smbcontrol smbd reload-config >/dev/null 2>&1 || true
    for share in "$@"; do
        smbstatus -S --json 2>/dev/null | jq -r --arg s "$share" '.tcons[]? | select(.service == $s) | .server_id.pid' 2>/dev/null \
            | sort -u | while read -r pid; do
                [ -n "$pid" ] && [ "$pid" != "$$" ] && kill -TERM "$pid" 2>/dev/null || true
            done
    done
fi
SMBCONF
    } > /usr/local/bin/wpro_smbconf.sh
    chmod 700 /usr/local/bin/wpro_smbconf.sh
    /usr/local/bin/wpro_smbconf.sh

    # Wrong passwords: Samba has no limit of its own and SMB uses the same password as the web sign-in. After smb_lockout
    # wrong ones in 5 minutes the account is refused over SMB (only there) for 5 minutes. Samba counts per account, not
    # per device: 0 turns it off if a device with an old saved password keeps locking someone out.
    SMB_LOCKOUT=$(bashio::config 'smb_lockout' 2>/dev/null || true)
    [[ "$SMB_LOCKOUT" =~ ^[0-9]{1,3}$ ]] || SMB_LOCKOUT=20
    SMB_LOCKOUT=$((10#$SMB_LOCKOUT))
    if ! { pdbedit -P "reset count minutes" -C 5 && pdbedit -P "lockout duration" -C 5 \
            && pdbedit -P "bad lockout attempt" -C "$SMB_LOCKOUT"; } >/dev/null 2>&1; then
        bashio::log.warning "Could not set the SMB wrong-password limit."
    elif [ "$SMB_LOCKOUT" = 0 ]; then
        bashio::log.warning "smb_lockout=0: no limit on wrong passwords over SMB."
    fi

    supervise "Samba (smbd)" 1 smbd --foreground --no-process-group
    SMBD_PID=$SUPERVISE_PID
fi

# 5. Start SFTP / OpenSSH Server (Port 2222) - Chỉ cho phép tài khoản admin (AllowUsers)
if bashio::var.true "$SFTP_ENABLED"; then
    ssh-keygen -A >/dev/null 2>&1
    mkdir -p /run/sshd
    # Not locked into the root folder (it holds links, which lead nowhere inside a chroot): admins only, as their own (not
    # root) account; no shell, no forwarding.
    # Wrong passwords: 4 a connection, each such connection adds 60 s; from 180 s on the address is refused until they
    # have passed (the built-in values, 6 tries / 5 s / 15 s, allow about 70 guesses a minute)
    cat <<EOF > /etc/ssh/sshd_config
Port 2222
Protocol 2
PermitRootLogin no
AllowUsers ${ADMIN_USERS}
PasswordAuthentication yes
MaxAuthTries 4
PerSourcePenalties authfail:60s min:180s max:600s
PubkeyAuthentication yes
ChallengeResponseAuthentication no
UsePAM no
Subsystem sftp internal-sftp
DisableForwarding yes
PermitTTY no
PermitUserRC no
ForceCommand internal-sftp -d ${ROOT_DIR}
EOF
    supervise "SFTP (sshd)" 1 /usr/sbin/sshd -D -e
    SSHD_PID=$SUPERVISE_PID
    bashio::log.info "SFTP enabled on port 2222 (Admin accounts only: ${ADMIN_USERS})."
fi

# 6. Start FTP / vsftpd Server - Sửa lỗi symlink với chroot_local_user=NO & giới hạn chỉ tài khoản admin
if bashio::var.true "$FTP_ENABLED"; then
    mkdir -p /var/run/vsftpd/empty /etc/vsftpd
    printf '%s\n' ${ADMIN_USERS} > /etc/vsftpd/allowed_users
    chmod 600 /etc/vsftpd/allowed_users
    # Data ports: each transfer needs one. Only the ones Home Assistant really opened, or a client gets a dead port
    # (network settings saved before 21003-21009 existed do not contain them)
    PASV_MAX=20999
    while [ "$PASV_MAX" -lt 21009 ]; do
        PASV_NEXT=$((PASV_MAX + 1))
        PASV_HOST=$(bashio::app.port "${PASV_NEXT}/tcp" 2>/dev/null || bashio::addon.port "${PASV_NEXT}/tcp" 2>/dev/null || true)
        [ "$PASV_HOST" = "$PASV_NEXT" ] || break
        PASV_MAX=$PASV_NEXT
    done
    if [ "$PASV_MAX" -lt 21000 ]; then
        PASV_MAX=21002
        bashio::log.warning "FTP: port 21000 is not open on the same number in the add-on's Network section (or could not be read): using 21000-21002, transfers may hang."
    elif [ "$PASV_MAX" -lt 21009 ]; then
        bashio::log.warning "FTP: only the data ports 21000-${PASV_MAX} are open, which limits the number of transfers at the same time. Open the others up to 21009 in the add-on's Network section."
    fi
    # Wrong passwords: vsftpd cannot lock an account; it answers each one after 5 s, closes after 3, and one address
    # has at most 12 connections (else guesses run in parallel without limit)
    cat <<EOF > /etc/vsftpd/vsftpd.conf
listen=YES
listen_ipv6=NO
listen_port=2121
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
local_root=${ROOT_DIR}
chroot_local_user=NO
userlist_enable=YES
userlist_deny=NO
userlist_file=/etc/vsftpd/allowed_users
pasv_enable=YES
pasv_min_port=21000
pasv_max_port=${PASV_MAX}
seccomp_sandbox=NO
delay_failed_login=5
max_login_fails=3
max_per_ip=12
EOF
    PASV_ADDR=$(bashio::config 'ftp_pasv_address' 2>/dev/null || true)
    [ "$PASV_ADDR" = "null" ] && PASV_ADDR=""
    [ -z "$PASV_ADDR" ] && PASV_ADDR="$LAN_IP"
    if [[ "$PASV_ADDR" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
        echo "pasv_address=${PASV_ADDR}" >> /etc/vsftpd/vsftpd.conf
        bashio::log.info "FTP passive address: ${PASV_ADDR}"
    else
        bashio::log.warning "FTP passive address unknown: set 'ftp_pasv_address' (LAN IP of Home Assistant) or FTP clients may hang when listing folders."
    fi

    FTP_TLS_MODE=$(bashio::config 'ftp_tls' 2>/dev/null || true)
    FTP_TLS_MODE="${FTP_TLS_MODE,,}"
    case "$FTP_TLS_MODE" in optional|required|off) ;; *) FTP_TLS_MODE="optional" ;; esac
    if [ "$FTP_TLS_MODE" != "off" ]; then
        FTP_CRT=""; FTP_KEY=""
        if [ -f "/ssl/${CERTFILE}" ] && [ -f "/ssl/${KEYFILE}" ]; then
            FTP_CRT="/ssl/${CERTFILE}"; FTP_KEY="/ssl/${KEYFILE}"
        else
            FTP_CRT="/data/wpro/ftp-cert.pem"; FTP_KEY="/data/wpro/ftp-key.pem"
            if [ ! -s "$FTP_CRT" ] || [ ! -s "$FTP_KEY" ]; then
                openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=omnidrive-pro" \
                    -keyout "$FTP_KEY" -out "$FTP_CRT" >/dev/null 2>&1 || true
                chmod 600 "$FTP_KEY" 2>/dev/null || true
            fi
        fi
        if [ -s "$FTP_CRT" ] && [ -s "$FTP_KEY" ]; then
            FORCE="NO"
            [ "$FTP_TLS_MODE" = "required" ] && FORCE="YES"
            cat <<EOF >> /etc/vsftpd/vsftpd.conf
ssl_enable=YES
rsa_cert_file=${FTP_CRT}
rsa_private_key_file=${FTP_KEY}
allow_anon_ssl=NO
force_local_logins_ssl=${FORCE}
force_local_data_ssl=${FORCE}
ssl_sslv2=NO
ssl_sslv3=NO
ssl_tlsv1=NO
ssl_ciphers=HIGH
require_ssl_reuse=NO
EOF
            bashio::log.info "FTPS (explicit TLS) enabled, mode: ${FTP_TLS_MODE} (Admin accounts only: ${ADMIN_USERS})."
        elif [ "$FTP_TLS_MODE" = "required" ]; then
            bashio::exit.nok "ftp_tls=required but no TLS certificate could be created."
        else
            bashio::log.warning "Could not create an FTPS certificate: FTP stays unencrypted."
        fi
    else
        bashio::log.warning "ftp_tls=off: FTP passwords and files are sent in clear text."
    fi
    supervise "FTP (vsftpd)" 1 vsftpd /etc/vsftpd/vsftpd.conf
    VSFTPD_PID=$SUPERVISE_PID
fi

# 7. SSL/TLS for the Web UI and WebDAV on port 8090 (Ingress stays plain HTTP inside the Supervisor network)
if bashio::var.true "$SSL"; then
    if [ ! -f "/ssl/${CERTFILE}" ] || [ ! -f "/ssl/${KEYFILE}" ]; then
        bashio::exit.nok "SSL certificate not found at /ssl/${CERTFILE} or /ssl/${KEYFILE}"
    fi
    bashio::log.info "Security mode: HTTPS (SSL/TLS) enabled on port ${WEBDAV_PORT}."
fi

git config --system --add safe.directory '*' || true

# 8. API (sign-in, permissions, /__wpro_api/*): "omnidrive api -platform ha" on 127.0.0.1 (was the Python API).
# Accounts in users.json, Ingress requests (X-WPro-Ingress = INGRESS_TOKEN) are the first admin, Shared folders and
# "restart the add-on" go through the Supervisor.
export RUN_AS_ROOT="$ROOT_ACCESS"
API_ARGS=(api -platform ha -listen "127.0.0.1:${API_PORT}" -root "${ROOT_DIR}" -data "${WPRO_DATA}" -config "$CONFIG_PATH"
          -users "${WPRO_DATA}/users.json" -mnt /nonexistent -host-root /nonexistent
          -default-dirs "/homeassistant,/addon_configs,/addons,/backup,/media,/share,/ssl")
if ! /usr/local/bin/omnidrive "${API_ARGS[@]}" -check; then
    bashio::exit.nok "API configuration error, see above."
fi
supervise "OmniDrive API" 0 /usr/local/bin/omnidrive "${API_ARGS[@]}"
API_PID=$SUPERVISE_PID
bashio::log.info "Started OmniDrive Pro API on 127.0.0.1:${API_PORT}"

# 9. Web server (was nginx): port 8090 (sign-in, WebDAV, share links) + Ingress port 8099 (only from the
# Supervisor's Ingress proxy 172.30.32.2, no sign-in: Home Assistant already signed the person in).
mkdir -p "${WPRO_DATA}/webdav" && chmod 700 "${WPRO_DATA}/webdav"
WEB_ARGS=(-listen ":${WEBDAV_PORT}" -ingress-listen ":${INGRESS_PORT}" -ingress-from 172.30.32.2
          -root "${ROOT_DIR}" -ui "${UI_DIR}" -api "127.0.0.1:${API_PORT}" -audit "${WPRO_DATA}/audit.jsonl"
          -max-upload "${MAX_UPLOAD}" -props "${WPRO_DATA}/webdav/props.db")
bashio::var.true "$SHOW_DOTFILES" && WEB_ARGS+=(-show-dotfiles)
bashio::var.true "$FANCY_UI" || WEB_ARGS+=(-fancy=false)
bashio::var.true "$LOCK_ROOT" && WEB_ARGS+=(-lock-root)
# log_level was nginx's: warn / error = no access log (one line per request)
case "${LOG_LEVEL,,}" in warn|error) WEB_ARGS+=(-access-log=false) ;; esac
bashio::var.true "$SSL" && WEB_ARGS+=(-tls-cert "/ssl/${CERTFILE}" -tls-key "/ssl/${KEYFILE}")
if [ "${TRUSTED_PROXIES,,}" != "none" ]; then
    TP=""
    IFS=',' read -ra _TP <<< "$TRUSTED_PROXIES"
    for _cidr in "${_TP[@]}"; do
        _cidr="${_cidr// /}"
        if [[ "$_cidr" =~ ^[0-9a-fA-F:./]+$ ]]; then
            TP+="${TP:+,}${_cidr}"
        elif [ -n "$_cidr" ]; then
            bashio::log.warning "Ignoring invalid trusted_proxies entry: ${_cidr}"
        fi
    done
    if [ -n "$TP" ]; then
        WEB_ARGS+=(-trusted-proxies "$TP" -real-ip-header X-Forwarded-For)
        bashio::log.info "Real client IP enabled for port ${WEBDAV_PORT} (trusted proxies: ${TP})."
    fi
fi
# Sites allowed to show the Web UI (port 8090) in a frame; Ingress needs nothing. OmniDrive 1.1.35+ (older: no such limit)
FRAME_ANCESTORS=$(bashio::config 'frame_ancestors' 2>/dev/null || true)
[ "$FRAME_ANCESTORS" = "null" ] && FRAME_ANCESTORS=""
if [ -n "$FRAME_ANCESTORS" ] && { /usr/local/bin/omnidrive -h 2>&1 || true; } | grep -q -- '-frame-ancestors'; then
    WEB_ARGS+=(-frame-ancestors "$FRAME_ANCESTORS")
fi
if ! /usr/local/bin/omnidrive "${WEB_ARGS[@]}" -check; then
    bashio::exit.nok "Web server configuration error, see above."
fi

bashio::log.info "OmniDrive Pro v${ADDON_VERSION} is ready on port ${WEBDAV_PORT} and Ingress!"
/usr/local/bin/omnidrive "${WEB_ARGS[@]}" &
WEB_PID=$!
wait "${WEB_PID}"
