#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

SCRIPT_DIR="$PWD"
OS_NAME="$(uname)"
ARCH_NAME="$(uname -m)"
BIN_DIR="${OS_NAME}/${ARCH_NAME}"
if [ ! -d "$BIN_DIR" ]; then
    if [ -f "$BIN_DIR" ]; then
        _arch_target="$(tr -d '[:space:]' < "$BIN_DIR")"
        if [ -n "$_arch_target" ] && [ -d "${OS_NAME}/${_arch_target}" ]; then
            BIN_DIR="${OS_NAME}/${_arch_target}"
        fi
    elif [ "$OS_NAME" = 'Darwin' ] && [ -d "${OS_NAME}/x86_64" ]; then
        BIN_DIR="${OS_NAME}/x86_64"
    fi
fi
SSHPASS_BIN="${BIN_DIR}/sshpass"

version="$1"
major=$(printf '%s' "$version" | cut -d. -f1)
minor=$(printf '%s' "$version" | cut -d. -f2)
patch=$(printf '%s' "$version" | cut -d. -f3)
minor=${minor:-0}
patch=${patch:-0}

color_R=$(tput setaf 9 2>/dev/null || true)
color_G=$(tput setaf 10 2>/dev/null || true)
color_B=$(tput setaf 12 2>/dev/null || true)
color_Y=$(tput setaf 208 2>/dev/null || true)
color_N=$(tput sgr0 2>/dev/null || true)

ERROR_REPORTED=0
PROXY_PID=""
PROXY_STARTED=0
ACTIVE_CHILD_PID=""

SSH_KEY_ALGOS="+ssh-rsa"
if ssh -Q key 2>/dev/null | grep -qx 'ssh-dss'; then
    SSH_KEY_ALGOS="+ssh-rsa,ssh-dss"
fi
SSH_PUBKEY_KEY=""
SSH_PUBKEY_OPT=""
if ssh -G -o "PubkeyAcceptedAlgorithms=${SSH_KEY_ALGOS}" 127.0.0.1 > /dev/null 2>&1; then
    SSH_PUBKEY_KEY="PubkeyAcceptedAlgorithms"
    SSH_PUBKEY_OPT="-o PubkeyAcceptedAlgorithms=${SSH_KEY_ALGOS}"
elif ssh -G -o "PubkeyAcceptedKeyTypes=${SSH_KEY_ALGOS}" 127.0.0.1 > /dev/null 2>&1; then
    SSH_PUBKEY_KEY="PubkeyAcceptedKeyTypes"
    SSH_PUBKEY_OPT="-o PubkeyAcceptedKeyTypes=${SSH_KEY_ALGOS}"
fi
SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o HostKeyAlgorithms=${SSH_KEY_ALGOS} ${SSH_PUBKEY_OPT} -o ConnectTimeout=5"

echo_code() {
    echo "${color_B}    ${1}${color_N}"
}

echo_text() {
    echo "${color_G}[*] ${1}${color_N}"
}

echo_warn() {
    echo "${color_Y}[WARNING] ${1}${color_N}"
}

echo_input() {
    echo "${color_Y}[Input] ${1}${color_N}"
}

echo_error() {
    ERROR_REPORTED=1
    echo "${color_R}[ERROR] ${1}${color_N}"
}

pause() {
    echo_input "Press Enter/Return to continue (or press Ctrl+C to cancel)"
    read
}

is_uint() {
    case "$1" in
        ''|*[!0-9]*) return 1 ;;
        *) return 0 ;;
    esac
}

has_record_plist() {
    for _f in "$1"/*_record.plist; do
        [ -s "$_f" ] && return 0
    done
    return 1
}

sanitize_folder_component() {
    printf '%s' "$1" | tr '/:\\\r\n' '_____' | sed -E 's/^[[:space:].]+//; s/[[:space:]]+$//'
}

cleanup_temp() {
    rm -f /tmp/sshrd-*-$$* > /dev/null 2>&1 || true
}

detach_ramdisk_mounts() {
    if [ "$OS_NAME" = 'Darwin' ]; then
        if mount 2>/dev/null | grep -q ' on /tmp/SSHRD '; then
            hdiutil detach -force /tmp/SSHRD > /dev/null 2>&1 || true
        fi
        if mount 2>/dev/null | grep -q ' on /tmp/12rd '; then
            hdiutil detach -force /tmp/12rd > /dev/null 2>&1 || true
        fi
    fi
}

stop_proxy() {
    if [ -n "$PROXY_PID" ]; then
        kill "$PROXY_PID" > /dev/null 2>&1 || true
        PROXY_PID=""
    fi
    if [ "$PROXY_STARTED" -eq 1 ]; then
        killall iproxy > /dev/null 2>&1 || true
        if [ "$OS_NAME" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        PROXY_STARTED=0
    fi
}

start_proxy() {
    local device_port="$1"
    PROXY_STARTED=1
    if [ "$OS_NAME" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    if [ -n "$PROXY_PID" ]; then
        kill "$PROXY_PID" > /dev/null 2>&1 || true
        PROXY_PID=""
    fi
    killall iproxy > /dev/null 2>&1 || true
    sleep 0.1
    "$BIN_DIR/iproxy" 2222 "$device_port" > /dev/null 2>&1 &
    PROXY_PID=$!
    if command -v lsof > /dev/null 2>&1; then
        local _i=0
        while [ "$_i" -lt 20 ]; do
            if ! kill -0 "$PROXY_PID" 2>/dev/null; then
                break
            fi
            if lsof -nP -a -p "$PROXY_PID" -iTCP:2222 -sTCP:LISTEN > /dev/null 2>&1; then
                break
            fi
            sleep 0.1
            _i=$((_i + 1))
        done
    else
        sleep 1
    fi
}

start_ramdisk_proxy() {
    if [ -e sshramdisk/device_port_44 ]; then
        start_proxy 44
    else
        start_proxy 22
    fi
}

start_normal_proxy() {
    start_proxy 22
}

ssh_run() {
    local pass="$1"
    local user="$2"
    shift 2
    "$SSHPASS_BIN" -p "$pass" ssh -p 2222 $SSH_OPTS "${user}@127.0.0.1" "$@"
}

ramdisk_ssh() {
    ssh_run alpine root "$@"
}

scp_get() {
    local pass="$1"
    local remote_path="$2"
    local local_target="$3"
    local dest_file="$local_target"
    if [ -d "$local_target" ]; then
        dest_file="${local_target%/}/$(basename "$remote_path")"
    fi
    "$SSHPASS_BIN" -p "$pass" scp -O -p -P 2222 $SSH_OPTS "root@127.0.0.1:${remote_path}" "$local_target" > /dev/null 2>&1 || \
    "$SSHPASS_BIN" -p "$pass" scp -p -P 2222 $SSH_OPTS "root@127.0.0.1:${remote_path}" "$local_target" > /dev/null 2>&1 || \
    (ssh_run "$pass" root "cat '${remote_path}'" > "$dest_file" 2>/dev/null && [ -s "$dest_file" ]) || { rm -f "$dest_file"; return 1; }
}

scp_put() {
    local pass="$1"
    local local_file="$2"
    local remote_target="$3"
    local remote_file="$remote_target"
    case "$remote_target" in
        */) remote_file="${remote_target}$(basename "$local_file")" ;;
    esac
    "$SSHPASS_BIN" -p "$pass" scp -O -p -P 2222 $SSH_OPTS "$local_file" "root@127.0.0.1:${remote_target}" > /dev/null 2>&1 || \
    "$SSHPASS_BIN" -p "$pass" scp -p -P 2222 $SSH_OPTS "$local_file" "root@127.0.0.1:${remote_target}" > /dev/null 2>&1 || \
    ssh_run "$pass" root "cat > '${remote_file}'" < "$local_file" 2>/dev/null
}

scp_get_dir() {
    local pass="$1"
    local remote_dir="$2"
    local local_parent="$3"
    local remote_parent
    local remote_base
    remote_parent="$(dirname "$remote_dir")"
    remote_base="$(basename "$remote_dir")"
    "$SSHPASS_BIN" -p "$pass" scp -O -r -P 2222 $SSH_OPTS "root@127.0.0.1:${remote_dir}" "$local_parent" > /dev/null 2>&1 || \
    "$SSHPASS_BIN" -p "$pass" scp -r -P 2222 $SSH_OPTS "root@127.0.0.1:${remote_dir}" "$local_parent" > /dev/null 2>&1 || \
    ( set -o pipefail; ssh_run "$pass" root "tar -cf - -C '${remote_parent}' '${remote_base}'" 2>/dev/null | tar -xf - -C "$local_parent" 2>/dev/null )
}

ramdisk_scp_from() {
    scp_get alpine "$1" "$2"
}

ramdisk_scp_to() {
    scp_put alpine "$1" "$2"
}

ramdisk_scp_from_dir() {
    scp_get_dir alpine "$1" "$2"
}

remote_has_glob() {
    local pass="$1"
    local pattern="$2"
    ssh_run "$pass" root "for _f in ${pattern}; do [ -s \"\$_f\" ] && exit 0; done; exit 1"
}

remote_list_glob() {
    local pass="$1"
    local pattern="$2"
    ssh_run "$pass" root "for _f in ${pattern}; do [ -s \"\$_f\" ] && printf '%s\n' \"\$_f\"; done" 2>/dev/null | tr -d '\r'
}

fetch_plist_xml() {
    local pass="$1"
    local remote_path="$2"
    local local_tmp="$3"
    rm -f "$local_tmp"
    if ! scp_get "$pass" "$remote_path" "$local_tmp" || [ ! -s "$local_tmp" ]; then
        rm -f "$local_tmp"
        return 1
    fi
    if [ "$OS_NAME" = 'Darwin' ]; then
        /usr/bin/plutil -convert xml1 "$local_tmp" > /dev/null 2>&1 || true
    elif command -v plistutil > /dev/null 2>&1; then
        plistutil -i "$local_tmp" -o "$local_tmp" > /dev/null 2>&1 || true
    fi
    return 0
}

read_plist_string() {
    local plist_file="$1"
    local key="$2"
    grep -A1 "<key>${key}</key>" "$plist_file" 2>/dev/null | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/' | head -1 | tr -d '\r\n' || true
}

read_ramdisk_serial() {
    local allow_mount="${1:-0}"
    local rd_ver
    local rd_major
    local sn=""
    rd_ver="$(ramdisk_ssh "/usr/bin/sw_vers -productVersion" 2>/dev/null | tr -d '\r\n' || true)"
    rd_major="${rd_ver%%.*}"
    if is_uint "$rd_major" && [ "$rd_major" -ge 15 ]; then
        if [ "$allow_mount" = "1" ] && ! ramdisk_ssh "test -x /mnt1/usr/sbin/ioreg" 2>/dev/null; then
            ramdisk_ssh "/usr/bin/mount_filesystems || true" > /dev/null 2>&1 || true
        fi
        sn="$(ramdisk_ssh "/mnt1/usr/sbin/ioreg -l 2>/dev/null | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4" 2>/dev/null | tr -d '\r\n' || true)"
        if [ -z "$sn" ]; then
            sn="$(ramdisk_ssh "/usr/sbin/ioreg -l 2>/dev/null | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4" 2>/dev/null | tr -d '\r\n' || true)"
        fi
    else
        sn="$(ramdisk_ssh "/usr/sbin/ioreg -l 2>/dev/null | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4" 2>/dev/null | tr -d '\r\n' || true)"
        if [ -z "$sn" ]; then
            sn="$(ramdisk_ssh "/mnt1/usr/sbin/ioreg -l 2>/dev/null | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4" 2>/dev/null | tr -d '\r\n' || true)"
        fi
    fi
    sanitize_folder_component "$sn"
}

resolve_ramdisk_activation_dir() {
    ramdisk_ssh 'for d in /mnt2/containers/Data/System/*/Library; do [ -d "$d/activation_records" ] && echo "$d/activation_records" && exit 0; done; for d in /mnt2/containers/Data/System/*/Library; do [ -d "$d/internal" ] && echo "$d/activation_records" && exit 0; done' 2>/dev/null | tr -d '\r' | head -1
}

print_commcenter_phones() {
    local cc_tmp="/tmp/sshrd-commcenter-$$.plist"
    if fetch_plist_xml alpine "/mnt2/wireless/Library/Preferences/com.apple.commcenter.plist" "$cc_tmp"; then
        local p_cdma p_net p_num p_sim phones=""
        p_cdma="$(read_plist_string "$cc_tmp" "CDMANetworkPhoneNumber")"
        p_net="$(read_plist_string "$cc_tmp" "NetworkPhoneNumber")"
        p_num="$(read_plist_string "$cc_tmp" "PhoneNumber")"
        p_sim="$(read_plist_string "$cc_tmp" "SIMPhoneNumber")"
        rm -f "$cc_tmp"
        for _p in "$p_num" "$p_net" "$p_sim" "$p_cdma"; do
            if [ -n "$_p" ]; then
                if [ -z "$phones" ]; then
                    phones="$_p"
                else
                    phones="$phones $_p"
                fi
            fi
        done
        if [ -n "$phones" ]; then
            echo_text "Possible Phone Number(s): $phones"
        fi
    fi
}

run_ssh_with_idle_retry() {
    local max_attempts="$1"
    local idle_limit="$2"
    local remote_cmd="$3"
    local attempt=1
    local log_file="/tmp/sshrd-retry-$$.log"
    while [ "$attempt" -le "$max_attempts" ]; do
        rm -f "$log_file"
        : > "$log_file"
        "$SSHPASS_BIN" -p alpine ssh -p 2222 $SSH_OPTS -o ServerAliveInterval=5 -o ServerAliveCountMax=2 root@127.0.0.1 "$remote_cmd" > "$log_file" 2>&1 &
        local cmd_pid=$!
        ACTIVE_CHILD_PID="$cmd_pid"
        local last_size=0
        local printed_bytes=0
        local idle_half_secs=0
        local max_half_secs=$((idle_limit * 2))
        local timed_out=0
        while kill -0 "$cmd_pid" 2>/dev/null; do
            sleep 0.5
            local curr_size
            curr_size=$(wc -c < "$log_file" 2>/dev/null | tr -d '[:space:]')
            curr_size=${curr_size:-0}
            if [ "$curr_size" -gt "$last_size" ]; then
                if [ "$curr_size" -gt "$printed_bytes" ]; then
                    tail -c +$((printed_bytes + 1)) "$log_file" 2>/dev/null || true
                    printed_bytes="$curr_size"
                fi
                last_size="$curr_size"
                idle_half_secs=0
            else
                idle_half_secs=$((idle_half_secs + 1))
                if [ "$idle_half_secs" -ge "$max_half_secs" ]; then
                    timed_out=1
                    pkill -P "$cmd_pid" 2>/dev/null || true
                    kill "$cmd_pid" 2>/dev/null || true
                    sleep 0.2
                    pkill -9 -P "$cmd_pid" 2>/dev/null || true
                    kill -9 "$cmd_pid" 2>/dev/null || true
                    break
                fi
            fi
        done
        local exit_code=0
        wait "$cmd_pid" 2>/dev/null || exit_code=$?
        ACTIVE_CHILD_PID=""
        local final_size
        final_size=$(wc -c < "$log_file" 2>/dev/null | tr -d '[:space:]')
        final_size=${final_size:-0}
        if [ "$final_size" -gt "$printed_bytes" ]; then
            tail -c +$((printed_bytes + 1)) "$log_file" 2>/dev/null || true
        fi
        rm -f "$log_file"
        if [ "$timed_out" -eq 0 ] && [ "$exit_code" -eq 0 ]; then
            return 0
        fi
        if [ "$attempt" -lt "$max_attempts" ]; then
            if [ "$timed_out" -eq 1 ]; then
                echo_warn "No SSH output for ${idle_limit}s, retrying (${attempt}/${max_attempts})..."
            else
                echo_warn "SSH connection failed (exit ${exit_code}), retrying in ${idle_limit}s (${attempt}/${max_attempts})..."
                sleep "$idle_limit"
            fi
            start_normal_proxy
        fi
        attempt=$((attempt + 1))
    done
    return 1
}

query_irecovery_info() {
    local irec_out
    irec_out="$("$BIN_DIR/irecovery" -q 2>/dev/null || true)"
    if [ -z "$irec_out" ]; then
        echo_error "No device detected in Recovery or DFU mode"
        exit 1
    fi
    check="$(printf '%s\n' "$irec_out" | grep '^CPID:' | head -1 | sed 's/^CPID: //' | tr -d '\r\n')"
    replace="$(printf '%s\n' "$irec_out" | grep '^MODEL:' | head -1 | sed 's/^MODEL: //' | tr -d '\r\n')"
    deviceid="$(printf '%s\n' "$irec_out" | grep '^PRODUCT:' | head -1 | sed 's/^PRODUCT: //' | tr -d '\r\n')"
    irec_mode="$(printf '%s\n' "$irec_out" | grep '^MODE:' | head -1 | sed 's/^MODE: //' | tr -d '\r\n')"
    local ecid_raw
    ecid_raw="$(printf '%s\n' "$irec_out" | grep '^ECID:' | head -1 | sed 's/^ECID: //' | tr -d '\r\n')"
    if [ -n "$ecid_raw" ]; then
        ecid="$(printf "%d" "$ecid_raw" 2>/dev/null || printf '%s' "$ecid_raw")"
    else
        ecid=""
    fi
}

extract_manifest_path() {
    local manifest_file="$1"
    local model="$2"
    local pattern="$3"
    awk "/${model}/{x=1}x&&/${pattern}/{print;exit}" "$manifest_file" | grep '<string>' | cut -d\> -f2 | cut -d\< -f1 | head -1 | tr -d '\r\n'
}

extract_ramdisk_path() {
    local manifest_file="$1"
    local path=""
    local idx
    for idx in 0 1 2 3 4 5; do
        if [ "$OS_NAME" = 'Darwin' ]; then
            path="$(/usr/bin/plutil -extract "BuildIdentities.${idx}.Manifest.RestoreRamDisk.Info.Path" xml1 -o - "$manifest_file" 2>/dev/null | grep '<string>' | cut -d\> -f2 | cut -d\< -f1 | head -1 | tr -d '\r\n' || true)"
        else
            path="$("$BIN_DIR/PlistBuddy" "$manifest_file" -c "Print BuildIdentities:${idx}:Manifest:RestoreRamDisk:Info:Path" 2>/dev/null | sed 's/"//g' | head -1 | tr -d '\r\n' || true)"
        fi
        if [ -n "$path" ]; then
            printf '%s' "$path"
            return 0
        fi
    done
    return 1
}

decrypt_kbag_ivkey() {
    local im4p_file="$1"
    local kbag kbag_line iv key
    kbag="$("$BIN_DIR/img4" -i "$im4p_file" -b | head -n 1 | tr -d '\r\n')"
    kbag_line="$("$BIN_DIR/gaster" decrypt_kbag "$kbag" | tail -n 1 | tr -d '\r\n')"
    iv="$(printf '%s' "$kbag_line" | cut -d ',' -f 1 | cut -d ' ' -f 2)"
    key="$(printf '%s' "$kbag_line" | cut -d ' ' -f 4)"
    printf '%s%s' "$iv" "$key"
}

ERR_HANDLER() {
    local status=$?
    if [ -n "$ACTIVE_CHILD_PID" ]; then
        pkill -P "$ACTIVE_CHILD_PID" > /dev/null 2>&1 || true
        kill "$ACTIVE_CHILD_PID" > /dev/null 2>&1 || true
        ACTIVE_CHILD_PID=""
    fi
    cleanup_temp
    if [ "$status" -eq 0 ]; then
        exit 0
    fi
    if [ "$ERROR_REPORTED" -eq 0 ]; then
        echo_error "An error occurred"
    fi
    stop_proxy
    detach_ramdisk_mounts
    exit "$status"
}

trap ERR_HANDLER EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

if [ -z "$1" ] || [ -n "$2" ]; then
    echo_text "Basic usage:"
    echo_code "./sshrd.sh <ramdisk version>"
    echo_code "./sshrd.sh boot"
    echo_code "./sshrd.sh ssh"
    echo_text "See README.md for more information"
    exit 1
fi

if [ ! -e sshtars/ssh.tar ] && [ "$OS_NAME" = 'Linux' ]; then
    gzip -d -k sshtars/ssh.tar.gz
    gzip -d -k sshtars/t2ssh.tar.gz
    gzip -d -k sshtars/atvssh.tar.gz
    gzip -d -k sshtars/iram.tar.gz
fi

if [ "$OS_NAME" = 'Darwin' ]; then
    /usr/bin/xattr -cr "$OS_NAME" > /dev/null 2>&1 || true
fi

chmod -R 777 "$OS_NAME" userdata > /dev/null 2>&1 || true

if [ "$1" = 'clean' ]; then
    detach_ramdisk_mounts
    rm -rf sshramdisk work 12rd sshtars/*.tar ssh_config SystemVersion.plist com.apple.commcenter.plist dump.raw .DS_Store */.DS_Store */*/.DS_Store
    echo_text "Removed temporary files"
    exit 0
elif [ "$1" = 'dump-blobs' ]; then
    mkdir -p userdata/shsh2
    start_ramdisk_proxy
    version="$(ramdisk_ssh "sw_vers -productVersion" 2>/dev/null | tr -d '\r\n' || true)"
    version="${version%%.*}"
    if ! is_uint "$version"; then
        echo_error "Failed to read ramdisk iOS version over SSH"
        stop_proxy
        exit 1
    fi
    if [ "$version" -ge 16 ]; then
        device=rdisk2
        echo_text "If your device is on 16.0+, it is recommended to use Legacy iOS Kit to dump fully useful blobs, go here for more details: https://github.com/LukeZGD/Legacy-iOS-Kit/wiki/Saving-onboard-SHSH-blobs-of-current-iOS-version"; pause
    else
        device=rdisk1
    fi
    dump_raw="/tmp/sshrd-dump-$$.raw"
    blob_file="userdata/shsh2/$(date '+%Y-%m-%d_%H-%M-%S').shsh2"
    rm -f "$dump_raw"
    if ! ( set -o pipefail; ramdisk_ssh "cat /dev/$device" | dd of="$dump_raw" bs=256 count=$((0x4000)) ) || [ ! -s "$dump_raw" ]; then
        rm -f "$dump_raw"
        echo_error "Failed to dump onboard blobs from /dev/$device"
        stop_proxy
        exit 1
    fi
    if ! "$BIN_DIR/img4tool" --convert -s "$blob_file" "$dump_raw" || [ ! -s "$blob_file" ]; then
        rm -f "$dump_raw" "$blob_file"
        echo_error "Failed to convert dumped blobs into SHSH2 format"
        stop_proxy
        exit 1
    fi
    stop_proxy
    rm -f "$dump_raw"
    echo_text "Onboard blobs dumped as $blob_file"
    exit 0
elif [ "$1" = 'reboot' ]; then
    start_ramdisk_proxy
    if ! ramdisk_ssh "echo ok" > /dev/null 2>&1; then
        echo_error "Cannot connect to device via SSH ramdisk"
        stop_proxy
        exit 1
    fi
    ramdisk_ssh "/sbin/reboot" > /dev/null 2>&1 || true
    sleep 1
    stop_proxy
    echo_text "Device should now reboot"
    exit 0
elif [ "$1" = 'ssh' ]; then
    echo_text "For accessing device with FileZilla, note the following:"
    echo_code "Host: sftp://127.0.0.1   User: root   Password: alpine   Port: 2222"
    echo_text "Mount filesystems (make sure ramdisk version is correct):"
    echo_code "10.3 and above: /usr/bin/mount_filesystems"
    echo_code "10.0-10.2.1: mount_hfs /dev/disk0s1s1 /mnt1 && /usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 && mount_hfs /dev/disk0s1s2 /mnt2"
    echo_code "7.0-9.3.5: mount_hfs /dev/disk0s1s1 /mnt1 && mount_hfs /dev/disk0s1s2 /mnt2"
    echo_text "Rename system snapshot (when first time modifying /mnt1 on 11.3-14.8.1):"
    echo_code '/usr/bin/snaputil -n "$(/usr/bin/snaputil -l /mnt1)" orig-fs /mnt1'
    echo_text "Erase device without updating (9.0+):"
    echo_code "/usr/sbin/nvram oblit-inprogress=5"
    echo_text "Reboot:"
    echo_code "/sbin/reboot"
    echo_text "Remove Setup.app (up to 13.2.3 or 12.4.4; on 10.0+ the device must be erased afterwards, on 11.3+ also rename system snapshot):"
    echo_code "rm -rf /mnt1/Applications/Setup.app"
    if [ -e sshramdisk/device_port_44 ]; then
        echo_text "If stuck here, unplug and replug device, run ./sshrd.sh ssh again"
    fi
    start_ramdisk_proxy
    "$SSHPASS_BIN" -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1 || true
    stop_proxy
    exit 0
elif [ "$1" = '--backup-activation-openssh' ] || [ "$1" = '--restore-activation-openssh' ]; then
    action="$1"
    echo_text "Using OpenSSH on the normally booted device"
    start_normal_proxy

    read -p "$(echo_text "Use default password 'alpine'? (y/n): ")" use_default
    if [ "$use_default" = "n" ] || [ "$use_default" = "N" ]; then
        read -s -p "$(echo_text "Enter SSH password: ")" SSH_PASS
        echo
    else
        SSH_PASS="alpine"
        echo_text "Using default password: alpine"
    fi
    if [ -z "$SSH_PASS" ]; then
        SSH_PASS="alpine"
    fi

    ssh_device() {
        ssh_run "$SSH_PASS" root "$@"
    }
    scp_from_device() {
        scp_get "$SSH_PASS" "$1" "$2"
    }
    scp_to_device() {
        scp_put "$SSH_PASS" "$1" "$2"
    }

    version_plist="/tmp/sshrd-openssh-sysver-$$.plist"
    if ! ssh_device "test -f /System/Library/CoreServices/SystemVersion.plist" || \
       ! fetch_plist_xml "$SSH_PASS" "/System/Library/CoreServices/SystemVersion.plist" "$version_plist"; then
        echo_error "[ERROR] Failed to read SystemVersion.plist through OpenSSH"
        stop_proxy
        exit 1
    fi

    device_version="$(read_plist_string "$version_plist" "ProductVersion")"
    device_build_version="$(read_plist_string "$version_plist" "ProductBuildVersion")"
    rm -f "$version_plist"
    if [ -z "$device_version" ]; then
        echo_error "[ERROR] ProductVersion is missing from SystemVersion.plist"
        stop_proxy
        exit 1
    fi

    device_major="$(printf '%s' "$device_version" | cut -d. -f1)"
    device_minor="$(printf '%s' "$device_version" | cut -d. -f2)"
    device_minor=${device_minor:-0}
    if ! is_uint "$device_major" || ! is_uint "$device_minor"; then
        echo_error "[ERROR] Invalid iOS version in SystemVersion.plist: $device_version"
        stop_proxy
        exit 1
    fi
    case "$device_major" in
        7)
            activation_dir="/private/var/root/Library/Lockdown/activation_records"
            activation_owner="root:mobile"
            ;;
        8)
            activation_dir="/private/var/mobile/Library/mad/activation_records"
            activation_owner="mobile:mobile"
            ;;
        9)
            if [ "$device_minor" -lt 3 ]; then
                activation_dir="/private/var/mobile/Library/mad/activation_records"
                activation_owner="mobile:mobile"
            else
                activation_dir="$(ssh_device 'for directory in /private/var/containers/Data/System/*/Library; do [ -d "$directory/activation_records" ] && echo "$directory/activation_records" && exit; done; for directory in /private/var/containers/Data/System/*/Library; do [ -d "$directory/internal" ] && echo "$directory/activation_records" && exit; done' | tr -d '\r' | head -1)"
                activation_owner="mobile:nobody"
            fi
            ;;
        *)
            if [ "$device_major" -gt 9 ]; then
                activation_dir="$(ssh_device 'for directory in /private/var/containers/Data/System/*/Library; do [ -d "$directory/activation_records" ] && echo "$directory/activation_records" && exit; done; for directory in /private/var/containers/Data/System/*/Library; do [ -d "$directory/internal" ] && echo "$directory/activation_records" && exit; done' | tr -d '\r' | head -1)"
                activation_owner="mobile:nobody"
            else
                echo_error "[ERROR] Unsupported iOS version: $device_version"
                stop_proxy
                exit 1
            fi
            ;;
    esac
    if [ -z "$activation_dir" ]; then
        echo_error "[ERROR] Failed to resolve the activation_records directory for iOS $device_version"
        stop_proxy
        exit 1
    fi

    commcenter_path="/private/var/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
    ic_info_path="/private/var/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    IDEVICEINFO_BIN=""
    if [ -x "$BIN_DIR/ideviceinfo" ]; then
        IDEVICEINFO_BIN="$BIN_DIR/ideviceinfo"
    elif command -v ideviceinfo > /dev/null 2>&1; then
        IDEVICEINFO_BIN="$(command -v ideviceinfo)"
    fi
    serial_number=""
    device_udid=""
    device_name=""
    device_model=""
    idevice_version=""
    if [ -n "$IDEVICEINFO_BIN" ]; then
        serial_number=$("$IDEVICEINFO_BIN" -k SerialNumber 2>/dev/null | tr -d '\r\n' || true)
        if [ -z "$serial_number" ]; then
            serial_number=$("$IDEVICEINFO_BIN" -s -k SerialNumber 2>/dev/null | tr -d '\r\n' || true)
        fi
        device_udid=$("$IDEVICEINFO_BIN" -s -k UniqueDeviceID 2>/dev/null | tr -d '\r\n' || true)
        if [ -z "$device_udid" ]; then
            device_udid=$("$IDEVICEINFO_BIN" -k UniqueDeviceID 2>/dev/null | tr -d '\r\n' || true)
        fi
        device_name=$("$IDEVICEINFO_BIN" -s -k DeviceName 2>/dev/null | tr -d '\r\n' || true)
        if [ -z "$device_name" ]; then
            device_name=$("$IDEVICEINFO_BIN" -k DeviceName 2>/dev/null | tr -d '\r\n' || true)
        fi
        device_model=$("$IDEVICEINFO_BIN" -s -k ProductType 2>/dev/null | tr -d '\r\n' || true)
        if [ -z "$device_model" ]; then
            device_model=$("$IDEVICEINFO_BIN" -k ProductType 2>/dev/null | tr -d '\r\n' || true)
        fi
        idevice_version=$("$IDEVICEINFO_BIN" -s -k ProductVersion 2>/dev/null | tr -d '\r\n' || true)
        if [ -z "$idevice_version" ]; then
            idevice_version=$("$IDEVICEINFO_BIN" -k ProductVersion 2>/dev/null | tr -d '\r\n' || true)
        fi
    fi
    if [ -n "$serial_number" ]; then
        device_identifier="$(sanitize_folder_component "$serial_number")"
    else
        safe_name="$(sanitize_folder_component "${device_name:-UnknownDevice}")"
        safe_model="$(sanitize_folder_component "${device_model:-UnknownModel}")"
        safe_version="$(sanitize_folder_component "${idevice_version:-$device_version}")"
        [ -n "$safe_name" ] || safe_name="UnknownDevice"
        [ -n "$safe_model" ] || safe_model="UnknownModel"
        [ -n "$safe_version" ] || safe_version="UnknownVersion"
        device_identifier="${safe_name}-${safe_model}-${safe_version}"
        echo_text "SerialNumber unavailable from ideviceinfo; using folder name: $device_identifier"
    fi
    backup_dir="userdata/activation_records/$device_identifier"
    echo_text "Device Version: $device_version ($device_build_version)"
    echo_text "Activation record path: $activation_dir"

    if [ "$action" = '--backup-activation-openssh' ]; then
        mkdir -p "$backup_dir"
        if [ -n "$device_udid" ]; then
            printf '%s\n' "$device_udid" > "$backup_dir/.device_udid"
        fi
        rm -f "$backup_dir"/*_record.plist \
            "$backup_dir/com.apple.commcenter.device_specific_nobackup.plist" \
            "$backup_dir/IC-Info.sisv"

        activation_path=$(ssh_device "for file in '$activation_dir'/*_record.plist; do [ -f \"\$file\" ] && echo \"\$file\" && break; done" | tr -d '\r' | head -1)
        if [ -z "$activation_path" ] || ! scp_from_device "$activation_path" "$backup_dir/" > /dev/null 2>&1; then
            echo_error "[ERROR] activation_record.plist does not exist at $activation_dir"
            stop_proxy
            exit 1
        fi
        if ! scp_from_device "$commcenter_path" "$backup_dir/" > /dev/null 2>&1; then
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
            stop_proxy
            exit 1
        fi
        if ! scp_from_device "$ic_info_path" "$backup_dir/" > /dev/null 2>&1; then
            echo_error "[ERROR] IC-Info.sisv does not exist on device"
            stop_proxy
            exit 1
        fi
        if ! has_record_plist "$backup_dir" || \
           [ ! -s "$backup_dir/com.apple.commcenter.device_specific_nobackup.plist" ] || \
           [ ! -s "$backup_dir/IC-Info.sisv" ]; then
            echo_error "[ERROR] Failed to save one or more activation files"
            stop_proxy
            exit 1
        fi
        echo_text "Activation files saved to $backup_dir through OpenSSH"
    else
        if [ ! -d "$backup_dir" ] && [ -n "$device_udid" ]; then
            for candidate_dir in userdata/activation_records/*; do
                if [ -d "$candidate_dir" ] && [ -s "$candidate_dir/.device_udid" ] && \
                   [ "$(tr -d '\r\n' < "$candidate_dir/.device_udid")" = "$device_udid" ]; then
                    backup_dir="$candidate_dir"
                    break
                fi
            done
        fi
        if [ ! -d "$backup_dir" ]; then
            only_backup=""
            backup_count=0
            for candidate_dir in userdata/activation_records/*; do
                [ -d "$candidate_dir" ] || continue
                candidate_activation=""
                for candidate_file in "$candidate_dir"/*_record.plist; do
                    if [ -s "$candidate_file" ]; then
                        candidate_activation="$candidate_file"
                        break
                    fi
                done
                if [ -n "$candidate_activation" ] && \
                   [ -s "$candidate_dir/com.apple.commcenter.device_specific_nobackup.plist" ] && \
                   [ -s "$candidate_dir/IC-Info.sisv" ]; then
                    only_backup="$candidate_dir"
                    backup_count=$((backup_count + 1))
                fi
            done
            if [ "$backup_count" -eq 1 ]; then
                backup_dir="$only_backup"
                echo_warn "SerialNumber is unavailable; using the only complete activation backup: $backup_dir"
            fi
        fi
        activation_file=""
        for candidate in "$backup_dir"/*_record.plist; do
            if [ -s "$candidate" ]; then
                activation_file="$candidate"
                break
            fi
        done
        if [ -z "$activation_file" ] || \
           [ ! -s "$backup_dir/com.apple.commcenter.device_specific_nobackup.plist" ] || \
           [ ! -s "$backup_dir/IC-Info.sisv" ]; then
            echo_error "[ERROR] Activation files not found or incomplete in $backup_dir"
            stop_proxy
            exit 1
        fi

        activation_base="$(basename "$activation_file")"
        ssh_device "mkdir -p '$activation_dir' /private/var/wireless/Library/Preferences /private/var/mobile/Library/FairPlay/iTunes_Control/iTunes"
        scp_to_device "$activation_file" "/tmp/${activation_base}"
        scp_to_device "$backup_dir/com.apple.commcenter.device_specific_nobackup.plist" "/tmp/com.apple.commcenter.device_specific_nobackup.plist"
        scp_to_device "$backup_dir/IC-Info.sisv" "/tmp/IC-Info.sisv"
        ssh_device "mv -f '/tmp/${activation_base}' '$activation_dir/${activation_base}' && chmod 666 '$activation_dir/${activation_base}' && chown $activation_owner '$activation_dir/${activation_base}' || true"
        ssh_device "mv -f /tmp/com.apple.commcenter.device_specific_nobackup.plist '$commcenter_path' && chmod 600 '$commcenter_path' && chown _wireless:_wireless '$commcenter_path' || true"
        ssh_device "mv -f /tmp/IC-Info.sisv '$ic_info_path' && chmod 664 '$ic_info_path' && chown mobile:mobile '$ic_info_path' || true"
        if ! remote_has_glob "$SSH_PASS" "'$activation_dir'/*_record.plist" || \
           ! ssh_device "test -s '$commcenter_path' -a -s '$ic_info_path'"; then
            echo_error "[ERROR] Failed to restore one or more activation files"
            stop_proxy
            exit 1
        fi
        echo_text "Activation files restored to the iOS $device_version paths through OpenSSH"
    fi

    stop_proxy
    exit 0
elif [ "$1" = '--backup-activation' ]; then
    start_ramdisk_proxy
    if ! ramdisk_ssh "test -e /mnt2/tmp" 2>/dev/null; then
        ramdisk_ssh "/usr/bin/mount_filesystems || true"
    fi
    serial_number="$(read_ramdisk_serial 1)"
    if [ -z "$serial_number" ]; then
        echo_error "Failed to read device serial number"
        stop_proxy
        exit 1
    fi
    if has_record_plist "userdata/activation_records/$serial_number" || [ -s "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" ] || [ -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
        echo_warn "Activation files exist, proceeding will overwrite previous files"; pause
    fi
    mkdir -p "userdata/activation_records/$serial_number"
    rm -f "userdata/activation_records/$serial_number"/*_record.plist \
        "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" \
        "userdata/activation_records/$serial_number/IC-Info.sisv"
    rec_files="$(remote_list_glob alpine "/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist")"
    if [ -n "$rec_files" ]; then
        while IFS= read -r _rf; do
            [ -n "$_rf" ] || continue
            ramdisk_scp_from "$_rf" "userdata/activation_records/$serial_number" || true
        done <<EOF
$rec_files
EOF
    else
        echo_error "activation_record.plist does not exist on device"
    fi
    if ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
        ramdisk_scp_from "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" "userdata/activation_records/$serial_number" || true
    else
        echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
    fi
    if ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
        ramdisk_scp_from "/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv" "userdata/activation_records/$serial_number" || true
        if [ ! -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
            echo_error "IC-Info.sisv is currently undownloadable, delete /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv, reboot to lock screen, this will generate a downloadable IC-Info.sisv, boot SSH ramdisk and try again"
        fi
    else
        echo_error "IC-Info.sisv does not exist on device"
    fi
    backup_ok=0
    if has_record_plist "userdata/activation_records/$serial_number" && [ -s "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" ] && [ -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
        echo_text "Activation files saved to userdata/activation_records/$serial_number"
        backup_ok=1
    else
        echo_error "Failed to save one or more activation files, if caused by undownloadable IC-Info.sisv, follow the instruction above, otherwise make sure device is activated properly"
    fi
    print_commcenter_phones
    stop_proxy
    [ "$backup_ok" -eq 1 ] && exit 0 || exit 1
elif [ "$1" = '--restore-activation' ]; then
    start_ramdisk_proxy
    if ! ramdisk_ssh "test -e /mnt2/tmp" 2>/dev/null; then
        ramdisk_ssh "/usr/bin/mount_filesystems || true"
    fi
    serial_number="$(read_ramdisk_serial 1)"
    if [ -z "$serial_number" ] || [ ! -e "userdata/activation_records/$serial_number" ]; then
        echo_error "Activation files not found"
        stop_proxy
        exit 1
    fi
    if ! has_record_plist "userdata/activation_records/$serial_number"; then
        echo_error "activation_record.plist not found"
    else
        remote_act_dir="$(resolve_ramdisk_activation_dir)"
        if [ -z "$remote_act_dir" ]; then
            echo_error "Failed to locate activation_records container on device"
        else
            ramdisk_ssh "mkdir -p /mnt2/tmp '$remote_act_dir'"
            for _rec in "userdata/activation_records/$serial_number"/*_record.plist; do
                [ -s "$_rec" ] || continue
                _rec_base="$(basename "$_rec")"
                ramdisk_scp_to "$_rec" "/mnt2/tmp/${_rec_base}"
                ramdisk_ssh "mv -vf '/mnt2/tmp/${_rec_base}' '${remote_act_dir}/${_rec_base}' && chmod 666 '${remote_act_dir}/${_rec_base}' && /usr/sbin/chown mobile:nobody '${remote_act_dir}/${_rec_base}'"
            done
        fi
    fi
    if [ ! -s "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" ]; then
        echo_error "com.apple.commcenter.device_specific_nobackup.plist not found"
    else
        ramdisk_ssh "mkdir -p /mnt2/tmp /mnt2/wireless/Library/Preferences"
        ramdisk_scp_to "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" "/mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist"
        ramdisk_ssh "mv -vf /mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        ramdisk_ssh "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        ramdisk_ssh "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
    fi
    if [ ! -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
        echo_error "IC-Info.sisv not found"
    else
        ramdisk_ssh "mkdir -p /mnt2/tmp /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
        ramdisk_scp_to "userdata/activation_records/$serial_number/IC-Info.sisv" "/mnt2/tmp/IC-Info.sisv"
        ramdisk_ssh "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv || true"
        if ramdisk_ssh "test -f /mnt2/tmp/IC-Info.sisv"; then
            ramdisk_ssh "mkdir -p /mnt2/mobile/Media/Downloads && mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Media/Downloads/IC-Info.sisv && mv -vf /mnt2/mobile/Media/Downloads/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        ramdisk_ssh "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        ramdisk_ssh "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    fi
    restore_ok=0
    if remote_has_glob alpine "/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && \
       ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && \
       ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
        echo_text "Activation files restored to device"
        restore_ok=1
    else
        echo_error "Failed to restore one or more activation files, please check userdata/activation_records/$serial_number folder and these paths on device:"
        echo_code "/mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist (or pod_record.plist)"
        echo_code "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        echo_code "/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    fi
    stop_proxy
    [ "$restore_ok" -eq 1 ] && exit 0 || exit 1
elif [ "$1" = '--backup-activation-hfs' ]; then
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 0)"
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    sysver_tmp="/tmp/sshrd-sysver-$$.plist"
    if ! fetch_plist_xml alpine "/mnt1/System/Library/CoreServices/SystemVersion.plist" "$sysver_tmp"; then
        echo_error "Failed to mount filesystems as HFS+, probably iOS 10.3+, run ./sshrd.sh --backup-activation"
        stop_proxy
        exit 1
    fi
    device_build_version="$(read_plist_string "$sysver_tmp" "ProductBuildVersion")"
    device_version="$(read_plist_string "$sysver_tmp" "ProductVersion")"
    rm -f "$sysver_tmp"
    device_major="$(printf '%s' "$device_version" | cut -d. -f1)"
    device_minor="$(printf '%s' "$device_version" | cut -d. -f2)"
    device_minor=${device_minor:-0}
    echo_text "Device Version: ${device_version} (${device_build_version})"
    if ! is_uint "$device_major" || ! is_uint "$device_minor"; then
        echo_error "Unsupported iOS version for HFS backup: $device_version"
        stop_proxy
        exit 1
    fi
    if ([ "$device_major" -eq 8 ] && [ "$device_minor" -lt 3 ]) || [ "$device_major" -eq 7 ]; then
        echo_warn "On 64-bit iOS 7.0-8.2, activation_record.plist cannot be restored through SSH ramdisk, which will cause bootloop. This means only com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv will be restored, and the device will not be able to activate properly. Do not proceed if this is not what you expected"
        pause
    fi
    if [ "$device_major" -eq 10 ] && [ "$device_minor" -lt 3 ]; then
        if [ -z "$serial_number" ]; then
            echo_error "Failed to read device serial number"
            stop_proxy
            exit 1
        fi
        if has_record_plist "userdata/activation_records/$serial_number" || [ -s "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" ] || [ -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
            echo_warn "Activation files exist, proceeding will overwrite previous files"; pause
        fi
        mkdir -p "userdata/activation_records/$serial_number"
        rm -f "userdata/activation_records/$serial_number"/*_record.plist \
            "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" \
            "userdata/activation_records/$serial_number/IC-Info.sisv"
        ramdisk_ssh "/usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 || true"
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        rec_files="$(remote_list_glob alpine "/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist")"
        if [ -n "$rec_files" ]; then
            while IFS= read -r _rf; do
                [ -n "$_rf" ] || continue
                ramdisk_scp_from "$_rf" "userdata/activation_records/$serial_number" || true
            done <<EOF
$rec_files
EOF
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_scp_from "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" "userdata/activation_records/$serial_number" || true
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            ramdisk_scp_from "/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv" "userdata/activation_records/$serial_number" || true
            if [ ! -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
                echo_error "IC-Info.sisv is currently undownloadable, delete /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv, reboot to lock screen, this will generate a downloadable IC-Info.sisv, boot SSH ramdisk and try again"
            fi
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        backup_ok=0
        if has_record_plist "userdata/activation_records/$serial_number" && [ -s "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" ] && [ -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
            echo_text "Activation files saved to userdata/activation_records/$serial_number"
            backup_ok=1
        else
            echo_error "Failed to save one or more activation files, if caused by undownloadable IC-Info.sisv, follow the instruction above, otherwise make sure device is activated properly"
        fi
        print_commcenter_phones
        stop_proxy
        [ "$backup_ok" -eq 1 ] && exit 0 || exit 1
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -eq 3 ]; then
        echo_warn "On 9.3.x activation_record.plist won't be recognized, you will need to hacktivate the device later, do not proceed if this is not what you expected"; pause
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if remote_has_glob alpine "/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
            ramdisk_ssh "mv -v /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_ssh "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            ramdisk_ssh "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        ramdisk_ssh "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        move_ok=0
        if remote_has_glob alpine "/mnt2/mobile/Media/*_record.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
            move_ok=1
        else
            echo_error "Failed to move one or more activation files, make sure device is activated properly"
        fi
        stop_proxy
        [ "$move_ok" -eq 1 ] && exit 0 || exit 1
    elif ([ "$device_major" -eq 9 ] && [ "$device_minor" -lt 3 ]) || [ "$device_major" -eq 8 ]; then
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if remote_has_glob alpine "/mnt2/mobile/Library/mad/activation_records/*_record.plist"; then
            ramdisk_ssh "mv -v /mnt2/mobile/Library/mad/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_ssh "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            ramdisk_ssh "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        ramdisk_ssh "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        move_ok=0
        if remote_has_glob alpine "/mnt2/mobile/Media/*_record.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
            move_ok=1
        else
            echo_error "Failed to move one or more activation files, make sure device is activated properly"
        fi
        stop_proxy
        [ "$move_ok" -eq 1 ] && exit 0 || exit 1
    elif [ "$device_major" -eq 7 ]; then
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if remote_has_glob alpine "/mnt2/root/Library/Lockdown/activation_records/*_record.plist"; then
            ramdisk_ssh "mv -v /mnt2/root/Library/Lockdown/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_ssh "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            ramdisk_ssh "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        ramdisk_ssh "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        move_ok=0
        if remote_has_glob alpine "/mnt2/mobile/Media/*_record.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
            move_ok=1
        else
            echo_error "Failed to move one or more activation files, make sure device is activated properly"
        fi
        stop_proxy
        [ "$move_ok" -eq 1 ] && exit 0 || exit 1
    else
        echo_error "Unsupported iOS version for HFS backup: $device_version"
        stop_proxy
        exit 1
    fi
elif [ "$1" = '--restore-activation-hfs' ]; then
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 0)"
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    sysver_tmp="/tmp/sshrd-sysver-$$.plist"
    if ! fetch_plist_xml alpine "/mnt1/System/Library/CoreServices/SystemVersion.plist" "$sysver_tmp"; then
        echo_error "Failed to mount filesystems as HFS+, probably iOS 10.3+, run ./sshrd.sh --restore-activation"
        stop_proxy
        exit 1
    fi
    device_build_version="$(read_plist_string "$sysver_tmp" "ProductBuildVersion")"
    device_version="$(read_plist_string "$sysver_tmp" "ProductVersion")"
    rm -f "$sysver_tmp"
    device_major="$(printf '%s' "$device_version" | cut -d. -f1)"
    device_minor="$(printf '%s' "$device_version" | cut -d. -f2)"
    device_minor=${device_minor:-0}
    echo_text "Device Version: ${device_version} (${device_build_version})"
    if ! is_uint "$device_major" || ! is_uint "$device_minor"; then
        echo_error "Unsupported iOS version for HFS restore: $device_version"
        stop_proxy
        exit 1
    fi
    if [ "$device_major" -eq 10 ] && [ "$device_minor" -lt 3 ]; then
        if [ -z "$serial_number" ] || [ ! -e "userdata/activation_records/$serial_number" ]; then
            echo_error "Activation files not found"
            stop_proxy
            exit 1
        fi
        ramdisk_ssh "/usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 || true"
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        ramdisk_ssh "/usr/bin/plutil -key CacheExtra -key a6vjPkzcRjrsXmniFsm0dg -true /mnt2/mobile/Library/Caches/com.apple.MobileGestalt.plist"
        if ! has_record_plist "userdata/activation_records/$serial_number"; then
            echo_error "activation_record.plist not found"
        else
            remote_act_dir="$(resolve_ramdisk_activation_dir)"
            if [ -z "$remote_act_dir" ]; then
                echo_error "Failed to locate activation_records container on device"
            else
                ramdisk_ssh "mkdir -p /mnt2/tmp '$remote_act_dir'"
                for _rec in "userdata/activation_records/$serial_number"/*_record.plist; do
                    [ -s "$_rec" ] || continue
                    _rec_base="$(basename "$_rec")"
                    ramdisk_scp_to "$_rec" "/mnt2/tmp/${_rec_base}"
                    ramdisk_ssh "mv -vf '/mnt2/tmp/${_rec_base}' '${remote_act_dir}/${_rec_base}' && chmod 666 '${remote_act_dir}/${_rec_base}' && /usr/sbin/chown mobile:nobody '${remote_act_dir}/${_rec_base}'"
                done
            fi
        fi
        if [ ! -s "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" ]; then
            echo_error "com.apple.commcenter.device_specific_nobackup.plist not found"
        else
            ramdisk_ssh "mkdir -p /mnt2/tmp /mnt2/wireless/Library/Preferences"
            ramdisk_scp_to "userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist" "/mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "mv -vf /mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        fi
        if [ ! -s "userdata/activation_records/$serial_number/IC-Info.sisv" ]; then
            echo_error "IC-Info.sisv not found"
        else
            ramdisk_ssh "mkdir -p /mnt2/tmp /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            ramdisk_scp_to "userdata/activation_records/$serial_number/IC-Info.sisv" "/mnt2/tmp/IC-Info.sisv"
            ramdisk_ssh "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        restore_ok=0
        if remote_has_glob alpine "/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && \
           ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "Activation files restored to device"
            restore_ok=1
        else
            echo_error "Failed to restore one or more activation files, please check userdata/activation_records/$serial_number folder and these paths on device:"
            echo_code "/mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist (or pod_record.plist)"
            echo_code "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            echo_code "/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        stop_proxy
        [ "$restore_ok" -eq 1 ] && exit 0 || exit 1
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -eq 3 ]; then
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if remote_has_glob alpine "/mnt2/mobile/Media/*_record.plist"; then
            remote_act_dir="$(resolve_ramdisk_activation_dir)"
            if [ -z "$remote_act_dir" ]; then
                echo_error "Failed to locate activation_records container on device"
            else
                ramdisk_ssh "mkdir -p '$remote_act_dir'"
                ramdisk_ssh "mv -vf /mnt2/mobile/Media/*_record.plist '${remote_act_dir}/'"
                ramdisk_ssh "chmod 666 '${remote_act_dir}'/*_record.plist"
                ramdisk_ssh "/usr/sbin/chown mobile:nobody '${remote_act_dir}'/*_record.plist"
            fi
        else
            echo_error "activation_record.plist is not found in /mnt2/mobile/Media"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_ssh "mkdir -p /mnt2/wireless/Library/Preferences"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            ramdisk_ssh "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        restore_ok=0
        if remote_has_glob alpine "/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && \
           ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "Activation files restored to device"
            restore_ok=1
        else
            echo_error "Failed to restore one or more activation files, please import activation_record.plist, com.apple.commcenter.device_specific_nobackup.plist, IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        echo_warn "On 9.3.x activation_record.plist won't be recognized, to hacktivate device, add key a6vjPkzcRjrsXmniFsm0dg in CacheExtra item in com.apple.MobileGestalt.plist, you may use xplist to do this. Move the file to /mnt2/mobile/Media instead of directly downloading it"
        stop_proxy
        [ "$restore_ok" -eq 1 ] && exit 0 || exit 1
    elif ([ "$device_major" -eq 8 ] && [ "$device_minor" -ge 3 ]) || ([ "$device_major" -eq 9 ] && [ "$device_minor" -lt 3 ]); then
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if remote_has_glob alpine "/mnt2/mobile/Media/*_record.plist"; then
            ramdisk_ssh "mkdir -p /mnt2/mobile/Library/mad/activation_records"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Library/mad/activation_records/"
            ramdisk_ssh "chmod 666 /mnt2/mobile/Library/mad/activation_records/*_record.plist"
            ramdisk_ssh "/usr/sbin/chown mobile:nobody /mnt2/mobile/Library/mad/activation_records/*_record.plist"
        else
            echo_error "activation_record.plist is not found in /mnt2/mobile/Media"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_ssh "mkdir -p /mnt2/wireless/Library/Preferences"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            ramdisk_ssh "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        restore_ok=0
        if remote_has_glob alpine "/mnt2/mobile/Library/mad/activation_records/*_record.plist" && \
           ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "Activation files restored to device"
            restore_ok=1
        else
            echo_error "Failed to restore one or more activation files, please import activation_record.plist, com.apple.commcenter.device_specific_nobackup.plist, IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        stop_proxy
        [ "$restore_ok" -eq 1 ] && exit 0 || exit 1
    elif ([ "$device_major" -eq 8 ] && [ "$device_minor" -lt 3 ]) || [ "$device_major" -eq 7 ]; then
        echo_warn "Restoring activation_record.plist through SSH ramdisk is not supported on 64-bit iOS 7.0-8.2, which will cause bootloop, and DO NOT do this manually! Only com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv will be restored"; pause
        ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if ramdisk_ssh "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            ramdisk_ssh "mkdir -p /mnt2/wireless/Library/Preferences"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            ramdisk_ssh "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if ramdisk_ssh "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            ramdisk_ssh "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            ramdisk_ssh "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            ramdisk_ssh "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        restore_ok=0
        if ramdisk_ssh "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && \
           ramdisk_ssh "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv restored to device"
            restore_ok=1
        else
            echo_error "Failed to restore one or more activation files, please import com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        stop_proxy
        [ "$restore_ok" -eq 1 ] && exit 0 || exit 1
    else
        echo_error "Unsupported iOS version for HFS restore: $device_version"
        stop_proxy
        exit 1
    fi
elif [ "$1" = '--dump-factorydata' ]; then
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    if [ -z "$serial_number" ]; then
        echo_error "Failed to read device serial number"
        stop_proxy
        exit 1
    fi

    echo_text "[*] Mounting FactoryData volume to /mnt5"
    if ! ramdisk_ssh "test -d /mnt5/FactoryData/System/Library/Caches/com.apple.factorydata" 2>/dev/null; then
        ramdisk_ssh "mkdir -p /mnt5 && /sbin/mount_apfs /dev/disk0s1s5 /mnt5" 2>&1 || true
    fi
    if ! ramdisk_ssh "test -d /mnt5/FactoryData/System/Library/Caches/com.apple.factorydata" 2>/dev/null; then
        ramdisk_ssh 'hw=""; for d in /dev/disk1s* /dev/disk0s1s*; do [ -b "$d" ] || continue; if [ "$(/System/Library/Filesystems/apfs.fs/apfs.util -p "$d" 2>/dev/null)" = "Hardware" ]; then hw="$d"; break; fi; done; [ -n "$hw" ] && (/sbin/umount /mnt5 2>/dev/null || true) && /sbin/mount_apfs "$hw" /mnt5' 2>&1 || true
    fi
    if ! ramdisk_ssh "test -d /mnt5/FactoryData/System/Library/Caches/com.apple.factorydata" 2>/dev/null; then
        ramdisk_ssh "(/sbin/umount /mnt5 2>/dev/null || true) && /sbin/mount_apfs /dev/disk1s5 /mnt5" 2>&1 || true
    fi

    if ! ramdisk_ssh "test -d /mnt5/FactoryData/System/Library/Caches/com.apple.factorydata"; then
        echo_error "[ERROR] FactoryData path not found on device"
        stop_proxy
        exit 1
    fi

    mkdir -p "userdata/factorydata_backup/$serial_number"
    tmp_fd="userdata/factorydata_backup/$serial_number/.com.apple.factorydata.tmp.$$"
    rm -rf "$tmp_fd"
    mkdir -p "$tmp_fd"
    echo_text "[*] Downloading FactoryData folder to userdata/factorydata_backup/$serial_number/"
    if ! ramdisk_scp_from_dir "/mnt5/FactoryData/System/Library/Caches/com.apple.factorydata" "$tmp_fd" || \
       [ ! -d "$tmp_fd/com.apple.factorydata" ] || \
       [ -z "$(ls -A "$tmp_fd/com.apple.factorydata" 2>/dev/null)" ]; then
        rm -rf "$tmp_fd"
        echo_error "[ERROR] Failed to download FactoryData folder"
        stop_proxy
        exit 1
    fi
    rm -rf "userdata/factorydata_backup/$serial_number/com.apple.factorydata"
    mv "$tmp_fd/com.apple.factorydata" "userdata/factorydata_backup/$serial_number/com.apple.factorydata"
    rm -rf "$tmp_fd"

    echo_text "[*] FactoryData saved to userdata/factorydata_backup/$serial_number/com.apple.factorydata"
    stop_proxy
    exit 0
elif [ "$1" = '--restore-factorydata-hfs' ]; then
    start_ramdisk_proxy

    if ! ramdisk_ssh "echo test" 2>/dev/null | grep -q "test"; then
        echo_error "[ERROR] Cannot connect to device. Make sure:"
        echo_error "  1. Device is in SSH Ramdisk mode"
        echo_error "  2. Run ./sshrd.sh boot first"
        echo_error "  3. If still issues, unplug and replug device"
        stop_proxy
        exit 1
    fi

    serial_number="$(read_ramdisk_serial 0)"
    if [ -z "$serial_number" ]; then
        echo_error "[ERROR] Failed to read device serial number"
        stop_proxy
        exit 1
    fi

    ramdisk_ssh "/sbin/umount /mnt1 2>/dev/null || true"
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s1 /mnt1" 2>&1 | grep -v "Could not create property" | grep -v "Resource busy" || true

    sysver_tmp="/tmp/sshrd-sysver-$$.plist"
    if ! fetch_plist_xml alpine "/mnt1/System/Library/CoreServices/SystemVersion.plist" "$sysver_tmp"; then
        echo_error "[ERROR] Failed to mount filesystems as HFS+, probably iOS 10.3+"
        stop_proxy
        exit 1
    fi
    device_build_version="$(read_plist_string "$sysver_tmp" "ProductBuildVersion")"
    device_version="$(read_plist_string "$sysver_tmp" "ProductVersion")"
    rm -f "$sysver_tmp"
    device_major="$(printf '%s' "$device_version" | cut -d. -f1)"
    echo_text "[*] Device Version: ${device_version} (${device_build_version})"
    if ! is_uint "$device_major"; then
        echo_error "[ERROR] Invalid iOS version: $device_version"
        stop_proxy
        exit 1
    fi

    FACTORYDATA_BACKUP="userdata/factorydata_backup/$serial_number"
    if [ ! -d "$FACTORYDATA_BACKUP/com.apple.factorydata" ]; then
        FACTORYDATA_BACKUP="factorydata_backup/$serial_number"
    fi
    if [ ! -d "$FACTORYDATA_BACKUP/com.apple.factorydata" ]; then
        echo_error "[ERROR] Backup not found in userdata/factorydata_backup/$serial_number/com.apple.factorydata"
        stop_proxy
        exit 1
    fi

    if [ "$device_major" -eq 9 ]; then
        tmp_archive="/tmp/sshrd-factorydata-$$.tar.gz"
        rm -f "$tmp_archive"
        echo_text "[*] Creating archive (excluding FSCl, hop0, NvMR*)"
        tar czf "$tmp_archive" -C "$FACTORYDATA_BACKUP" \
            --exclude='FSCl-*' \
            --exclude='hop0-*' \
            --exclude='NvMR-*' \
            com.apple.factorydata 2>/dev/null

        echo_text "[*] Transferring to device"
        if ! ramdisk_scp_to "$tmp_archive" "/mnt1/factorydata_restore.tar.gz"; then
            rm -f "$tmp_archive"
            echo_error "[ERROR] Failed to upload FactoryData archive"
            stop_proxy
            exit 1
        fi
        rm -f "$tmp_archive"

        echo_text "[*] Extracting to /mnt1/System/Library/Caches/com.apple.factorydata"
        if ! ramdisk_ssh "mkdir -p /mnt1/System/Library/Caches/com.apple.factorydata && cd /mnt1/System/Library/Caches/com.apple.factorydata && tar xzf /mnt1/factorydata_restore.tar.gz --strip-components=1 && rm -f /mnt1/factorydata_restore.tar.gz && chmod 755 ."; then
            ramdisk_ssh "rm -f /mnt1/factorydata_restore.tar.gz" > /dev/null 2>&1 || true
            echo_error "[ERROR] Failed to extract FactoryData archive on device"
            stop_proxy
            exit 1
        fi

        echo_text "[*] FactoryData restored (FSCl/hop0/NvMR preserved)"
        stop_proxy
        exit 0
    else
        echo_error "[ERROR] --restore-factorydata-hfs only supports iOS 9.x"
        stop_proxy
        exit 1
    fi
elif [ "$1" = '--jailbreak-kok3shi9' ]; then
    echo_text "[*] Starting kok3shi9 jailbreak for iOS 9.2-9.3.4..."
    if [ ! -f "kok3shi9-jailbreak/freeze.tar.gz" ] || [ ! -f "kok3shi9-jailbreak/kok3shi9.tar" ] || [ ! -f "kok3shi9-jailbreak/launchctl.tar" ]; then
        echo_error "[ERROR] Missing kok3shi9-jailbreak archive files"
        exit 1
    fi

    start_ramdisk_proxy
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s1 /mnt1" 2>&1 | grep -v "Could not create property" || true

    sysver_tmp="/tmp/sshrd-sysver-$$.plist"
    if ! fetch_plist_xml alpine "/mnt1/System/Library/CoreServices/SystemVersion.plist" "$sysver_tmp"; then
        echo_error "[ERROR] Failed to mount filesystems or read SystemVersion.plist"
        stop_proxy
        exit 1
    fi

    device_build_version="$(read_plist_string "$sysver_tmp" "ProductBuildVersion")"
    device_version="$(read_plist_string "$sysver_tmp" "ProductVersion")"
    rm -f "$sysver_tmp"
    device_major="$(printf '%s' "$device_version" | cut -d. -f1)"
    device_minor="$(printf '%s' "$device_version" | cut -d. -f2)"
    device_patch="$(printf '%s' "$device_version" | cut -d. -f3)"
    device_minor=${device_minor:-0}
    device_patch=${device_patch:-0}
    echo_text "[*] Device Version: ${device_version} (${device_build_version})"

    if ! is_uint "$device_major" || ! is_uint "$device_minor" || ! is_uint "$device_patch" || \
       [ "$device_major" -ne 9 ] || [ "$device_minor" -lt 2 ] || [ "$device_minor" -gt 3 ] || ([ "$device_minor" -eq 3 ] && [ "$device_patch" -gt 4 ]); then
        echo_error "[ERROR] kok3shi9 jailbreak only supports iOS 9.2, 9.2.1, 9.3, 9.3.1, 9.3.2, 9.3.3, 9.3.4"
        echo_text "[*] Your device is on iOS $device_version"
        if [ -z "$SSHRD_GUI" ]; then
            read -p "$(echo_text "Press Enter to return...")"
        fi
        stop_proxy
        exit 1
    fi

    echo_warn "[WARNING] This will install kok3shi9 jailbreak on iOS $device_version"
    read -p "$(echo_text "Continue? (y/n): ")" confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        echo_text "[*] Cancelled"
        stop_proxy
        exit 0
    fi

    echo_text "[*] Uploading jailbreak files..."
    ramdisk_scp_to "kok3shi9-jailbreak/freeze.tar.gz" "/mnt1/freeze.tar.gz"
    ramdisk_scp_to "kok3shi9-jailbreak/kok3shi9.tar" "/mnt1/kok3shi9.tar"
    ramdisk_scp_to "kok3shi9-jailbreak/launchctl.tar" "/mnt1/launchctl.tar"

    echo_text "[*] Extracting jailbreak files..."
    ramdisk_ssh "cd /mnt1 && tar -xzvf freeze.tar.gz -C /mnt1"
    ramdisk_ssh "cd /mnt1 && tar -xvf kok3shi9.tar -C /mnt1"
    ramdisk_ssh "cd /mnt1 && tar -xvf launchctl.tar -C /mnt1"

    echo_text "[*] Jailbreak files installed successfully!"
    echo
    read -p "$(echo_text "Reboot device now? (y/n): ")" reboot_confirm
    if [ "$reboot_confirm" != "y" ] && [ "$reboot_confirm" != "Y" ]; then
        echo_text "[*] Skipping reboot. Jailbreak files are installed but not activated."
        echo_text "[*] To complete the jailbreak later, reboot device and run this option again"
        stop_proxy
        exit 0
    fi

    echo_text "[*] Sending reboot command..."
    ramdisk_ssh "/sbin/reboot" > /dev/null 2>&1 || true
    sleep 2
    echo_text "[*] Reboot command sent, device should restart soon"
    stop_proxy

    echo
    echo_warn "[*] Please wait for the device to reboot completely"
    echo_warn "[*] Make sure the device is at the lock screen or home screen"
    echo
    read -p "$(echo_text "Is the device back at the lock screen/home screen after reboot? (yes/YES): ")" boot_confirm
    if [ "$boot_confirm" != "yes" ] && [ "$boot_confirm" != "YES" ]; then
        echo_text "[*] Please reboot the device manually and run this jailbreak again"
        exit 0
    fi

    echo_text "[*] Connecting to device via USB SSH to complete jailbreak..."
    start_normal_proxy

    echo_text "[*] Running final jailbreak commands..."
    if ! run_ssh_with_idle_retry 24 5 "tar -xvzf /freeze.tar.gz -C / && rm -f /freeze.tar.gz /kok3shi9.tar /launchctl.tar"; then
        echo_error "[ERROR] Failed to complete kok3shi9 stage 2 over OpenSSH"
        stop_proxy
        exit 1
    fi

    echo_text "[*] Jailbreak completed! Cydia should now appear on your device"
    stop_proxy
    exit 0
elif [ "$1" = 'openssh' ]; then
    echo_text "[*] Starting USB SSH connection..."
    echo_text "[*] Make sure your device is jailbroken and has OpenSSH installed"
    echo
    start_normal_proxy

    SSH_USER="root"
    IDEVICEINFO_BIN=""
    if [ -x "$BIN_DIR/ideviceinfo" ]; then
        IDEVICEINFO_BIN="$BIN_DIR/ideviceinfo"
    elif command -v ideviceinfo > /dev/null 2>&1; then
        IDEVICEINFO_BIN="$(command -v ideviceinfo)"
    fi
    if [ -n "$IDEVICEINFO_BIN" ]; then
        DEVICE_VERS="$("$IDEVICEINFO_BIN" -s -k ProductVersion 2>/dev/null | tr -d '[:space:]' || true)"
        DEVICE_MAJOR="$(printf '%s' "$DEVICE_VERS" | cut -d. -f1)"
        if is_uint "$DEVICE_MAJOR" && [ "$DEVICE_MAJOR" -ge 15 ]; then
            SSH_USER="mobile"
            echo_text "[*] iOS 15+ device, connecting with the mobile user"
        fi
    fi

    echo_text "[*] SSH connection ready!"
    echo_text "[*] Host: 127.0.0.1, Port: 2222, User: $SSH_USER"
    echo_text "[*] Default password is alpine"
    echo
    read -p "$(echo_text "Use default password 'alpine'? (y/n): ")" use_default
    if [ "$use_default" = "n" ] || [ "$use_default" = "N" ]; then
        read -s -p "$(echo_text "Enter SSH password: ")" SSH_PASS
        echo
        if [ -z "$SSH_PASS" ]; then
            SSH_PASS="alpine"
            echo_text "[*] No password entered, using the default password: alpine"
        fi
    else
        SSH_PASS="alpine"
        echo_text "[*] Using default password: alpine"
    fi

    tmp_ssh_config="/tmp/sshrd-sshconfig-$$"
    cat > "$tmp_ssh_config" <<EOF
Host *
    AddKeysToAgent yes
    IdentitiesOnly yes
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    HostKeyAlgorithms ${SSH_KEY_ALGOS}
EOF
    if [ -n "$SSH_PUBKEY_KEY" ]; then
        printf '    %s %s\n' "$SSH_PUBKEY_KEY" "$SSH_KEY_ALGOS" >> "$tmp_ssh_config"
    fi

    echo
    "$SSHPASS_BIN" -p "$SSH_PASS" ssh -F "$tmp_ssh_config" -p 2222 "${SSH_USER}@127.0.0.1" || true
    rm -f "$tmp_ssh_config"
    stop_proxy
    exit 0
elif [ "$1" = 'hacktivate' ]; then
    echo_text "[*] Starting hacktivation for iOS 9.3.x..."
    echo_text "[*] Make sure your device is jailbroken and has OpenSSH installed"
    echo
    start_normal_proxy

    read -p "$(echo_text "Use default password 'alpine'? (y/n): ")" use_default
    if [ "$use_default" = "n" ] || [ "$use_default" = "N" ]; then
        read -s -p "$(echo_text "Enter SSH password: ")" SSH_PASS
        echo
        if [ -z "$SSH_PASS" ]; then
            SSH_PASS="alpine"
        fi
    else
        SSH_PASS="alpine"
        echo_text "[*] Using default password: alpine"
    fi

    ssh_hacktivate() {
        ssh_run "$SSH_PASS" root "$@"
    }

    tmp_gestalt="/tmp/sshrd-mobilegestalt-$$.plist"
    rm -f "$tmp_gestalt"
    echo_text "[*] Reading com.apple.MobileGestalt.plist..."
    if ! scp_get "$SSH_PASS" "/private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist" "$tmp_gestalt" || [ ! -s "$tmp_gestalt" ]; then
        echo_error "[ERROR] Failed to read com.apple.MobileGestalt.plist"
        stop_proxy
        exit 1
    fi

    echo_text "[*] Backing up original plist..."
    ssh_hacktivate "[ -f /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist.bak ] || cp /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist.bak"

    echo_text "[*] Adding hacktivation key to plist..."
    if [ "$OS_NAME" = 'Darwin' ] && [ -x /usr/libexec/PlistBuddy ]; then
        /usr/libexec/PlistBuddy -c "Add :CacheExtra dict" "$tmp_gestalt" > /dev/null 2>&1 || true
        if ! /usr/libexec/PlistBuddy -c "Set :CacheExtra:a6vjPkzcRjrsXmniFsm0dg true" "$tmp_gestalt" > /dev/null 2>&1 && \
           ! /usr/libexec/PlistBuddy -c "Add :CacheExtra:a6vjPkzcRjrsXmniFsm0dg bool true" "$tmp_gestalt" > /dev/null 2>&1; then
            echo_error "[ERROR] Failed to modify plist"
            rm -f "$tmp_gestalt"
            stop_proxy
            exit 1
        fi
        echo_text "[*] Hacktivation key added successfully"
    elif ! python3 - "$tmp_gestalt" << 'EOF'
import plistlib
import sys

plist_path = sys.argv[1]

try:
    with open(plist_path, 'rb') as f:
        data = plistlib.load(f)
    print("[*] Successfully loaded plist file")
except Exception as e:
    print(f"[ERROR] Failed to parse plist file: {e}")
    sys.exit(1)

if "CacheExtra" not in data:
    data["CacheExtra"] = {}
    print("[*] Created CacheExtra dictionary")
else:
    print("[*] CacheExtra already exists")

data["CacheExtra"]["a6vjPkzcRjrsXmniFsm0dg"] = True
print("[*] Added hacktivation key: a6vjPkzcRjrsXmniFsm0dg = True")

try:
    with open(plist_path, 'wb') as f:
        plistlib.dump(data, f)
    print("[*] Hacktivation key added successfully")
except Exception as e:
    print(f"[ERROR] Failed to write plist file: {e}")
    sys.exit(1)
EOF
    then
        echo_error "[ERROR] Failed to modify plist"
        rm -f "$tmp_gestalt"
        stop_proxy
        exit 1
    fi

    echo_text "[*] Uploading modified plist to device..."
    if ! scp_put "$SSH_PASS" "$tmp_gestalt" "/private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"; then
        echo_error "[ERROR] Failed to upload plist"
        rm -f "$tmp_gestalt"
        stop_proxy
        exit 1
    fi

    echo_text "[*] Setting permissions..."
    ssh_hacktivate "chown mobile:mobile /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"
    ssh_hacktivate "chmod 644 /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"

    echo_text "[*] Verifying key was added..."
    if ! ssh_hacktivate "grep -aq 'a6vjPkzcRjrsXmniFsm0dg' /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"; then
        echo_error "[ERROR] Failed to verify hacktivation key in com.apple.MobileGestalt.plist"
        rm -f "$tmp_gestalt"
        stop_proxy
        exit 1
    fi

    echo_text "[*] Hacktivation completed!"
    echo_warn "[*] Reboot the device for changes to take effect"

    read -p "$(echo_text "Reboot device now? (y/n): ")" reboot_confirm
    if [ "$reboot_confirm" = "y" ] || [ "$reboot_confirm" = "Y" ]; then
        echo_text "[*] Rebooting device..."
        ssh_hacktivate "/sbin/reboot" > /dev/null 2>&1 || true
        sleep 2
        echo_text "[*] Reboot command sent"
    else
        echo_text "[*] Please reboot manually later"
    fi

    rm -f "$tmp_gestalt"
    stop_proxy
    exit 0
elif [ "$1" = '--inject-openssh' ]; then
    echo_text "[*] Preparing OpenSSH injection..."
    if [ ! -f "openssh.tar" ]; then
        echo_error "[ERROR] openssh.tar is missing from the SSHRD_Script_501 directory."
        exit 1
    fi
    start_ramdisk_proxy
    echo_text "[*] Mounting /dev/disk0s1s1 at /mnt1..."
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property' || true"
    if ! ramdisk_ssh "test -e /mnt1/.cydia_no_stash"; then
        echo_error "[ERROR] /mnt1/.cydia_no_stash not found. Please jailbreak the device first."
        stop_proxy
        exit 1
    fi
    echo_text "[*] Uploading OpenSSH package..."
    if ! ramdisk_scp_to "openssh.tar" "/mnt1/openssh.tar"; then
        echo_error "[ERROR] Failed to upload openssh.tar"
        stop_proxy
        exit 1
    fi
    ramdisk_ssh "tar -xvf /mnt1/openssh.tar -C /mnt1 && rm -f /mnt1/openssh.tar"
    echo_text "[*] OpenSSH injection completed."
    stop_proxy
    exit 0
elif [ "$1" = '--dump-nand' ]; then
    mkdir -p userdata/disk
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    if [ -z "$serial_number" ]; then
        echo_error "Failed to read device serial number"
        stop_proxy
        exit 1
    fi
    out_file="userdata/disk/disk0_${serial_number}.gz"
    if [ -s "$out_file" ]; then
        echo_error "File exists, please rename or remove $out_file first"
        stop_proxy
        exit 1
    fi
    echo_text "Dumping /dev/disk0, this will take a long time"
    ramdisk_ssh "/sbin/umount /mnt1 /mnt2 > /dev/null 2>&1 || true"
    if ! ( set -o pipefail; ramdisk_ssh "rm -f /tmp/dd_fail; (dd if=/dev/disk0 bs=64k || touch /tmp/dd_fail) | gzip -1 - && if [ -e /tmp/dd_fail ]; then rm -f /tmp/dd_fail; exit 1; fi" | dd of="$out_file" bs=64k ) || [ ! -s "$out_file" ]; then
        rm -f "$out_file"
        echo_error "Failed to dump /dev/disk0"
        stop_proxy
        exit 1
    fi
    echo_text "/dev/disk0 dumped as $out_file"
    stop_proxy
    exit 0
elif [ "$1" = '--restore-nand' ]; then
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    in_file="userdata/disk/disk0_${serial_number}.gz"
    if [ -z "$serial_number" ] || [ ! -s "$in_file" ]; then
        echo_error "$in_file not found"
        stop_proxy
        exit 1
    fi
    echo_text "Restoring /dev/disk0, this will take a long time"
    ramdisk_ssh "/sbin/umount /mnt1 /mnt2 > /dev/null 2>&1 || true"
    if ! ( set -o pipefail; dd if="$in_file" bs=64k | ramdisk_ssh "rm -f /tmp/gz_fail; (gzip -d || touch /tmp/gz_fail) | dd of=/dev/disk0 bs=64k && if [ -e /tmp/gz_fail ]; then rm -f /tmp/gz_fail; exit 1; fi" ); then
        echo_error "Failed to restore $in_file to /dev/disk0"
        stop_proxy
        exit 1
    fi
    echo_text "$in_file restored to device"
    stop_proxy
    exit 0
elif [ "$1" = '--dump-disk0s1s1' ]; then
    mkdir -p userdata/disk
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    if [ -z "$serial_number" ]; then
        echo_error "Failed to read device serial number"
        stop_proxy
        exit 1
    fi
    out_file="userdata/disk/disk0s1s1_${serial_number}.gz"
    if [ -s "$out_file" ]; then
        echo_error "File exists, please rename or remove $out_file first"
        stop_proxy
        exit 1
    fi
    echo_text "Dumping /dev/disk0s1s1, this will take several minutes"
    ramdisk_ssh "/sbin/umount /mnt1 > /dev/null 2>&1 || true"
    if ! ( set -o pipefail; ramdisk_ssh "rm -f /tmp/dd_fail; (dd if=/dev/disk0s1s1 bs=64k || touch /tmp/dd_fail) | gzip -1 - && if [ -e /tmp/dd_fail ]; then rm -f /tmp/dd_fail; exit 1; fi" | dd of="$out_file" bs=64k ) || [ ! -s "$out_file" ]; then
        rm -f "$out_file"
        echo_error "Failed to dump /dev/disk0s1s1"
        stop_proxy
        exit 1
    fi
    echo_text "/dev/disk0s1s1 dumped as $out_file"
    stop_proxy
    exit 0
elif [ "$1" = '--restore-disk0s1s1' ]; then
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    in_file="userdata/disk/disk0s1s1_${serial_number}.gz"
    if [ -z "$serial_number" ] || [ ! -s "$in_file" ]; then
        echo_error "$in_file not found"
        stop_proxy
        exit 1
    fi
    echo_text "Restoring /dev/disk0s1s1, this will take several minutes"
    ramdisk_ssh "/sbin/umount /mnt1 > /dev/null 2>&1 || true"
    if ! ( set -o pipefail; dd if="$in_file" bs=64k | ramdisk_ssh "rm -f /tmp/gz_fail; (gzip -d || touch /tmp/gz_fail) | dd of=/dev/disk0s1s1 bs=64k && if [ -e /tmp/gz_fail ]; then rm -f /tmp/gz_fail; exit 1; fi" ); then
        echo_error "Failed to restore $in_file to /dev/disk0s1s1"
        stop_proxy
        exit 1
    fi
    echo_text "$in_file restored to device"
    stop_proxy
    exit 0
elif [ "$1" = '--dump-disk0s1s2' ]; then
    mkdir -p userdata/disk
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    if [ -z "$serial_number" ]; then
        echo_error "Failed to read device serial number"
        stop_proxy
        exit 1
    fi
    out_file="userdata/disk/disk0s1s2_${serial_number}.gz"
    if [ -s "$out_file" ]; then
        echo_error "File exists, please rename or remove $out_file first"
        stop_proxy
        exit 1
    fi
    echo_text "Dumping /dev/disk0s1s2, this will take a long time"
    ramdisk_ssh "/sbin/umount /mnt2 > /dev/null 2>&1 || true"
    if ! ( set -o pipefail; ramdisk_ssh "rm -f /tmp/dd_fail; (dd if=/dev/disk0s1s2 bs=64k || touch /tmp/dd_fail) | gzip -1 - && if [ -e /tmp/dd_fail ]; then rm -f /tmp/dd_fail; exit 1; fi" | dd of="$out_file" bs=64k ) || [ ! -s "$out_file" ]; then
        rm -f "$out_file"
        echo_error "Failed to dump /dev/disk0s1s2"
        stop_proxy
        exit 1
    fi
    echo_text "/dev/disk0s1s2 dumped as $out_file"
    stop_proxy
    exit 0
elif [ "$1" = '--restore-disk0s1s2' ]; then
    start_ramdisk_proxy
    serial_number="$(read_ramdisk_serial 1)"
    in_file="userdata/disk/disk0s1s2_${serial_number}.gz"
    if [ -z "$serial_number" ] || [ ! -s "$in_file" ]; then
        echo_error "$in_file not found"
        stop_proxy
        exit 1
    fi
    echo_text "Restoring /dev/disk0s1s2, this will take a long time"
    ramdisk_ssh "/sbin/umount /mnt2 > /dev/null 2>&1 || true"
    if ! ( set -o pipefail; dd if="$in_file" bs=64k | ramdisk_ssh "rm -f /tmp/gz_fail; (gzip -d || touch /tmp/gz_fail) | dd of=/dev/disk0s1s2 bs=64k && if [ -e /tmp/gz_fail ]; then rm -f /tmp/gz_fail; exit 1; fi" ); then
        echo_error "Failed to restore $in_file to /dev/disk0s1s2"
        stop_proxy
        exit 1
    fi
    echo_text "$in_file restored to device"
    stop_proxy
    exit 0
elif [ "$1" = '--brute-force' ]; then
    echo_warn "Only compatible with iOS 7-8"; pause
    start_ramdisk_proxy
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    ramdisk_ssh "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    sysver_tmp="/tmp/sshrd-sysver-$$.plist"
    if ! fetch_plist_xml alpine "/mnt1/System/Library/CoreServices/SystemVersion.plist" "$sysver_tmp"; then
        echo_error "Failed to mount filesystems or read SystemVersion.plist"
        stop_proxy
        exit 1
    fi
    device_build_version="$(read_plist_string "$sysver_tmp" "ProductBuildVersion")"
    device_version="$(read_plist_string "$sysver_tmp" "ProductVersion")"
    rm -f "$sysver_tmp"
    device_major="$(printf '%s' "$device_version" | cut -d. -f1)"
    echo_text "Device Version: ${device_version} (${device_build_version})"
    if ! is_uint "$device_major" || ([ "$device_major" -ne 7 ] && [ "$device_major" -ne 8 ]); then
        echo_error "Incompatible version, unlimited passcode attempts is not supported"
        stop_proxy
        exit 1
    fi
    ramdisk_ssh "cp -vf /com.apple.springboard.plist /mnt1"
    ramdisk_ssh "if [ -f /mnt2/mobile/Library/Preferences/com.apple.springboard.plist ] && [ ! -L /mnt2/mobile/Library/Preferences/com.apple.springboard.plist ] && [ ! -e /mnt2/mobile/Library/Preferences/com.apple.springboard.plist.bak ]; then mv -vf /mnt2/mobile/Library/Preferences/com.apple.springboard.plist /mnt2/mobile/Library/Preferences/com.apple.springboard.plist.bak; fi"
    ramdisk_ssh "ln -vsf /com.apple.springboard.plist /mnt2/mobile/Library/Preferences/com.apple.springboard.plist"
    ramdisk_ssh "rm -rf /mnt2/mobile/Library/SpringBoard/LockoutStateJournal.plist"
    echo_text "Now the device should get unlimited passcode attempts"
    stop_proxy
    exit 0
elif [ "$1" = '--install-trollstore' ]; then
    echo_warn "Only compatible with iOS 14.0-16.6.1, 16.7 (20H18), 17.0"; pause
    start_ramdisk_proxy
    if ! ramdisk_ssh "test -e /mnt2/tmp" 2>/dev/null; then
        ramdisk_ssh "/usr/bin/mount_filesystems || true"
    fi
    ramdisk_ssh "/usr/bin/trollstoreinstaller Tips"
    stop_proxy
    exit 0
elif [ "$1" = '--exit-recovery' ]; then
    query_irecovery_info
    echo_text "CPID: ${check}   MODEL: ${replace}   PRODUCT: ${deviceid}   ECID: ${ecid}"
    if [ "$irec_mode" != 'Recovery' ]; then
        echo_error "Device is not in Recovery mode (current mode: ${irec_mode:-unknown})"
        exit 1
    fi
    "$BIN_DIR/irecovery" -n
    exit 0
elif [ "$1" = 'reset' ]; then
    start_ramdisk_proxy
    ramdisk_ssh "/usr/sbin/nvram oblit-inprogress=5"
    echo_text "Device should show a progress bar and erase all data after rebooting"
    echo_text "If running this command by mistake, SSH into device, run /usr/sbin/nvram -c"
    stop_proxy
    exit 0
elif [ "$1" = '--remove-setup' ]; then
    echo_warn "This feature is only for hello screen devices, on iOS 10+ the device will be erased, and on iOS 11.3+ system snapshot will be renamed to orig-fs, proceed at your own risk"; pause
    start_ramdisk_proxy
    ramdisk_version=$(ramdisk_ssh "sw_vers -productVersion")
    ramdisk_major_version=${ramdisk_version%%.*}
    if [ "$ramdisk_major_version" -ge 16 ]; then
        system_partition="/dev/disk1s1"
    else
        system_partition="/dev/disk0s1s1"
    fi
    if ! ramdisk_ssh "test -f /mnt1/System/Library/CoreServices/SystemVersion.plist"; then
        ramdisk_ssh "/sbin/mount_apfs $system_partition /mnt1 || true"
    fi
    if ! ramdisk_ssh "test -f /mnt1/System/Library/CoreServices/SystemVersion.plist"; then
        ramdisk_ssh "/sbin/mount_hfs $system_partition /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    fi
    ramdisk_scp_from /mnt1/System/Library/CoreServices/SystemVersion.plist ./SystemVersion.plist || true
    if [ ! -s ./SystemVersion.plist ]; then
        echo_error "Unable to mount system partition, cannot continue"
        stop_proxy
        exit 1
    fi
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' ./SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_version=$(grep -A1 '<key>ProductVersion</key>' ./SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major_version=$(echo "$device_version" | cut -d. -f1)
    device_minor_version=$(echo "$device_version" | cut -d. -f2)
    device_patch_version=$(echo "$device_version" | cut -d. -f3); device_patch_version=${device_patch_version:-0}
    echo_text "Device Version: $device_version ($device_build_version)"
    rm -f ./SystemVersion.plist
    if [ "$device_major_version" -gt 13 ] || ([ "$device_major_version" -eq 13 ] && [ "$device_minor_version" -ge 3 ]) || ([ "$device_major_version" -eq 12 ] && [ "$device_minor_version" -ge 5 ]) || ([ "$device_major_version" -eq 12 ] && [ "$device_minor_version" -eq 4 ] && [ "$device_patch_version" -ge 5 ]); then
        echo_error "Removing Setup.app is not supported on $device_version (up to 13.2.3 or 12.4.4)"
        stop_proxy
        exit 1
    fi
    echo_text "rm -rf /mnt1/Applications/Setup.app"
    ramdisk_ssh "rm -rf /mnt1/Applications/Setup.app"
    if [ "$device_major_version" -ge 10 ]; then
        echo_text "/usr/sbin/nvram oblit-inprogress=5"
        ramdisk_ssh "/usr/sbin/nvram oblit-inprogress=5"
    fi
    if ([ "$device_major_version" -eq 11 ] && [ "$device_minor_version" -ge 3 ]) || [ "$device_major_version" -gt 11 ]; then
        system_snapshot=$(ramdisk_ssh "/usr/bin/snaputil -l /mnt1")
        if [ "$system_snapshot" != 'orig-fs' ]; then
            echo_text "/usr/bin/snaputil -n $system_snapshot orig-fs /mnt1"
            ramdisk_ssh '/usr/bin/snaputil -n "$(/usr/bin/snaputil -l /mnt1)" orig-fs /mnt1'
        fi
    fi
    stop_proxy
    exit 0
elif [ "$1" = '--disable-thermalmonitord' ]; then
    start_ramdisk_proxy
    if ! ramdisk_ssh "test -e /mnt2/tmp"; then
        ramdisk_ssh "/usr/bin/mount_filesystems || true"
    fi
    if ! ramdisk_ssh "test -f /mnt2/db/com.apple.xpc.launchd/disabled.plist"; then
        ramdisk_ssh "/usr/bin/plutil -create /mnt2/db/com.apple.xpc.launchd/disabled.plist; sleep 1"
    fi
    ramdisk_ssh "/usr/bin/plutil -key com.apple.thermalmonitord -true /mnt2/db/com.apple.xpc.launchd/disabled.plist"
    echo_text "Disabled Thermalmonitord"
    stop_proxy
    exit 0
elif [ "$1" = '--hide-ota-entry' ] || [ "$1" = '--hide-reset-entry' ] || [ "$1" = '--restore-ota-entry' ] || [ "$1" = '--restore-reset-entry' ]; then
    action="$1"
    if [ "$action" = '--hide-ota-entry' ] || [ "$action" = '--restore-ota-entry' ]; then
        plist_name="General.plist"
        target_id="SOFTWARE_UPDATE_LINK"
        backup_subdir="general_plist"
        remove_groups="0"
    else
        plist_name="Reset.plist"
        target_id="fullErase"
        backup_subdir="reset_plist"
        remove_groups="1"
    fi
    start_ramdisk_proxy
    ramdisk_version=$(ramdisk_ssh "sw_vers -productVersion")
    ramdisk_major_version=${ramdisk_version%%.*}
    if [ "$ramdisk_major_version" -ge 16 ]; then
        system_partition="/dev/disk1s1"
    else
        system_partition="/dev/disk0s1s1"
    fi
    if ! ramdisk_ssh "test -f /mnt1/System/Library/CoreServices/SystemVersion.plist"; then
        ramdisk_ssh "/sbin/mount_apfs $system_partition /mnt1 || true"
    fi
    if ! ramdisk_ssh "test -f /mnt1/System/Library/CoreServices/SystemVersion.plist"; then
        ramdisk_ssh "/sbin/mount_hfs $system_partition /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    fi
    ramdisk_scp_from /mnt1/System/Library/CoreServices/SystemVersion.plist ./SystemVersion.plist || true
    if [ ! -s ./SystemVersion.plist ]; then
        echo_error "Unable to mount system partition, cannot continue"
        stop_proxy
        exit 1
    fi
    device_version=$(grep -A1 '<key>ProductVersion</key>' ./SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major_version=$(echo "$device_version" | cut -d. -f1)
    device_minor_version=$(echo "$device_version" | cut -d. -f2)
    rm -f ./SystemVersion.plist
    echo_text "Device Version: $device_version"
    if [ "$device_major_version" -ge 5 ] && [ "$device_major_version" -le 8 ]; then
        plist_dir="/mnt1/Applications/Preferences.app"
    elif [ "$device_major_version" -ge 9 ] && [ "$device_major_version" -le 12 ]; then
        plist_dir="/mnt1/System/Library/PrivateFrameworks/PreferencesUI.framework"
    elif [ "$device_major_version" -ge 13 ] && [ "$device_major_version" -le 14 ]; then
        plist_dir="/mnt1/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework"
    else
        echo_error "Unsupported iOS version: $device_version (supports iOS 5-14)"
        stop_proxy
        exit 1
    fi

    if [ "$action" = '--hide-ota-entry' ] || [ "$action" = '--hide-reset-entry' ]; then
        ramdisk_scp_from "$plist_dir/$plist_name" "./$plist_name" || true
        if [ ! -s "./$plist_name" ]; then
            echo_error "Failed to pull $plist_name"
            stop_proxy
            exit 1
        fi
        cp -p "./$plist_name" "./$plist_name.orig"
        if [ "$OS_NAME" = 'Darwin' ]; then
            /usr/bin/plutil -convert xml1 "./$plist_name" > /dev/null 2>&1 || true
        elif command -v plistutil > /dev/null 2>&1; then
            plistutil -i "./$plist_name" -o "./$plist_name" > /dev/null 2>&1 || true
        else
            echo_error "plistutil not found (install libplist-utils on Linux)"
            rm -f "./$plist_name" "./$plist_name.orig"
            stop_proxy
            exit 1
        fi
        set +e
        awk -v target_id="$target_id" -v remove_groups="$remove_groups" '
        BEGIN { in_items=0; arr_depth=0; in_item=0; dict_depth=0; buf=""; found=0 }
        {
            if (!in_items) {
                print
                if ($0 ~ /^[ \t]*<key>items<\/key>[ \t]*$/) next_is_items = 1
                else if (next_is_items && $0 ~ /^[ \t]*<array>[ \t]*$/) { in_items = 1; arr_depth = 1; next_is_items = 0 }
                else next_is_items = 0
                next
            }
            if (in_item == 0) {
                if ($0 ~ /^[ \t]*<array>[ \t]*$/) { arr_depth++; print; next }
                if ($0 ~ /^[ \t]*<\/array>[ \t]*$/) {
                    arr_depth--
                    print
                    if (arr_depth == 0) in_items = 0
                    next
                }
                if (arr_depth == 1 && $0 ~ /^[ \t]*<dict>[ \t]*$/) {
                    in_item = 1; dict_depth = 1; buf = $0 "\n"
                    next
                }
                print
                next
            }
            buf = buf $0 "\n"
            if ($0 ~ /<dict>/) dict_depth++
            if ($0 ~ /<\/dict>/) dict_depth--
            if (dict_depth == 0) {
                if (buf ~ ("<key>id</key>[ \t\n]*<string>" target_id "</string>") || (remove_groups == "1" && buf ~ /<key>cell<\/key>[ \t\n]*<string>PSGroupCell<\/string>/)) {
                    found = 1
                } else {
                    printf "%s", buf
                }
                in_item = 0; buf = ""
            }
        }
        END { if (found == 0) exit 2 }
        ' "./$plist_name" > "./$plist_name.new"
        awk_rc=$?
        set -e
        if [ "$awk_rc" -eq 0 ] && [ -s "./$plist_name.new" ]; then
            mkdir -p "userdata/$backup_subdir/$device_version"
            [ -f "userdata/$backup_subdir/$device_version/$plist_name.bak" ] || cp -p "./$plist_name.orig" "userdata/$backup_subdir/$device_version/$plist_name.bak"
            ramdisk_ssh "test -f $plist_dir/$plist_name.bak || cp -p $plist_dir/$plist_name $plist_dir/$plist_name.bak"
            mv -f "./$plist_name.new" "./$plist_name"
            if [ "$OS_NAME" = 'Darwin' ]; then
                /usr/bin/plutil -convert binary1 "./$plist_name" && /usr/bin/plutil -lint "./$plist_name"
            fi
            ramdisk_scp_to "./$plist_name" "$plist_dir/$plist_name"
            ramdisk_ssh "chmod 644 $plist_dir/$plist_name && /usr/sbin/chown root:wheel $plist_dir/$plist_name"
            echo_text "Backed up to $plist_dir/$plist_name.bak and userdata/$backup_subdir/$device_version/$plist_name.bak"
            echo_text "Removed $target_id from $plist_dir/$plist_name"
            if ([ "$device_major_version" -eq 11 ] && [ "$device_minor_version" -ge 3 ]) || [ "$device_major_version" -gt 11 ]; then
                system_snapshot=$(ramdisk_ssh "/usr/bin/snaputil -l /mnt1")
                if [ "$system_snapshot" != 'orig-fs' ]; then
                    echo_text "/usr/bin/snaputil -n $system_snapshot orig-fs /mnt1"
                    ramdisk_ssh '/usr/bin/snaputil -n "$(/usr/bin/snaputil -l /mnt1)" orig-fs /mnt1'
                fi
            fi
        else
            echo_warn "$target_id not found in $plist_dir/$plist_name"
        fi
        rm -f "./$plist_name" "./$plist_name.orig" "./$plist_name.new"
    else
        if ramdisk_ssh "test -f $plist_dir/$plist_name.bak"; then
            ramdisk_ssh "cp -p $plist_dir/$plist_name.bak $plist_dir/$plist_name && chmod 644 $plist_dir/$plist_name && /usr/sbin/chown root:wheel $plist_dir/$plist_name"
            echo_text "Restored from device backup: $plist_dir/$plist_name.bak"
        elif [ -f "userdata/$backup_subdir/$device_version/$plist_name.bak" ]; then
            ramdisk_scp_to "userdata/$backup_subdir/$device_version/$plist_name.bak" "$plist_dir/$plist_name"
            ramdisk_ssh "chmod 644 $plist_dir/$plist_name && /usr/sbin/chown root:wheel $plist_dir/$plist_name"
            echo_text "Restored from local backup: userdata/$backup_subdir/$device_version/$plist_name.bak"
        else
            echo_error "No backup found ($plist_dir/$plist_name.bak or userdata/$backup_subdir/$device_version/$plist_name.bak)"
            stop_proxy
            exit 1
        fi
        if ([ "$device_major_version" -eq 11 ] && [ "$device_minor_version" -ge 3 ]) || [ "$device_major_version" -gt 11 ]; then
            system_snapshot=$(ramdisk_ssh "/usr/bin/snaputil -l /mnt1")
            if [ "$system_snapshot" != 'orig-fs' ]; then
                echo_text "/usr/bin/snaputil -n $system_snapshot orig-fs /mnt1"
                ramdisk_ssh '/usr/bin/snaputil -n "$(/usr/bin/snaputil -l /mnt1)" orig-fs /mnt1'
            fi
        fi
    fi
    stop_proxy
    exit 0
elif [ "$1" = '--remove-icloud' ]; then
    start_ramdisk_proxy
    if ! ramdisk_ssh "test -e /mnt2/tmp"; then
        ramdisk_ssh "/usr/bin/mount_filesystems || true"
    fi
    echo_text "rm -rf /mnt2/mobile/Library/Accounts"
    ramdisk_ssh "rm -rf /mnt2/mobile/Library/Accounts"
    stop_proxy
    exit 0
elif [ "$1" = '--skip-setup' ]; then
    start_ramdisk_proxy
    if ! ramdisk_ssh "test -e /mnt2/tmp"; then
        ramdisk_ssh "/usr/bin/mount_filesystems || true"
    fi
    ramdisk_scp_to tmp/com.apple.purplebuddy.plist /mnt2/mobile/Library/Preferences/com.apple.purplebuddy.plist
    ramdisk_ssh "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/Preferences/com.apple.purplebuddy.plist"
    ramdisk_ssh "ls -l /mnt2/mobile/Library/Preferences/com.apple.purplebuddy.plist"
    stop_proxy
    exit 0
elif [ "$1" = '--update-time' ]; then
    start_ramdisk_proxy
    ramdisk_ssh "date -s @$(date +%s)"
    echo_text "Device time updated"
    stop_proxy
    exit 0
elif [ "$1" = '--clear-nvram' ]; then
    start_ramdisk_proxy
    echo_text "/usr/sbin/nvram -c"
    ramdisk_ssh "/usr/sbin/nvram -c"
    stop_proxy
    exit 0
fi

if [ "$1" != 'boot' ]; then
    if ! printf '%s' "$1" | grep -Eq '^[0-9]+(\.[0-9]+){1,2}$'; then
        echo_error "Invalid command or iOS version: $1"
        exit 1
    fi
fi

if [ "$OS_NAME" = 'Darwin' ]; then
    if ! ("$BIN_DIR/irecovery" -q 2>/dev/null | grep -q 'MODE: DFU'); then
        echo_text "Waiting for device in DFU mode"
    fi
    while ! ("$BIN_DIR/irecovery" -q 2>/dev/null | grep -q 'MODE: DFU'); do
        sleep 1
    done
else
    if ! (lsusb 2> /dev/null | grep -q ' Apple, Inc. Mobile Device (DFU Mode)'); then
        echo_text "Waiting for device in DFU mode"
    fi
    while ! (lsusb 2> /dev/null | grep -q ' Apple, Inc. Mobile Device (DFU Mode)'); do
        sleep 1
    done
fi

query_irecovery_info
echo_text "CPID: ${check}   MODEL: ${replace}   PRODUCT: ${deviceid}   ECID: ${ecid}"

if [ "$1" = 'boot' ]; then
    if [ ! -e sshramdisk/iBSS.img4 ] || [ ! -e sshramdisk/iBEC.img4 ] || [ ! -e sshramdisk/kernelcache.img4 ] || [ ! -e sshramdisk/devicetree.img4 ] || [ ! -e sshramdisk/ramdisk.img4 ] || [ ! -e sshramdisk/version.txt ]; then
        echo_error "Please create an SSH ramdisk first!"
        exit 1
    fi
    if [ ! -e "sshramdisk/${replace}" ]; then
        echo_error "Ramdisk model does not match device model, please re-create ramdisk!"
        exit 1
    fi
    rd_ver_txt="$(tr -d '\r\n' < sshramdisk/version.txt)"
    major="$(printf '%s' "$rd_ver_txt" | awk -F. '{print $1}')"
    minor="$(printf '%s' "$rd_ver_txt" | awk -F. '{print $2}')"
    major=${major:-0}
    minor=${minor:-0}
    if ! is_uint "$major" || ! is_uint "$minor"; then
        echo_error "Invalid sshramdisk/version.txt: $rd_ver_txt"
        exit 1
    fi
    if [ "$major" -ge 16 ] && [ ! -e sshramdisk/sep-firmware.img4 ]; then
        echo_error "Missing sshramdisk/sep-firmware.img4, please re-create ramdisk!"
        exit 1
    fi
    if [ "$major" -ge 12 ] && [ ! -e sshramdisk/trustcache.img4 ]; then
        echo_error "Missing sshramdisk/trustcache.img4, please re-create ramdisk!"
        exit 1
    fi
    echo_text "Ramdisk Version: ${rd_ver_txt}"

    if [ "$check" = '0x8960' ] && [ "$OS_NAME" = 'Linux' ]; then
        device_pwnd="$("$BIN_DIR/irecovery" -q 2>/dev/null | grep "PWND" | cut -c 7- || true)"
        if [ -z "$device_pwnd" ]; then
            echo_warn "Linux and A7 device detected, please use ipwnder_lite to enter pwnDFU mode first, you may continue booting, but pwnDFU process will likely fail"; pause
            echo_text "gaster pwn"
            "$BIN_DIR/gaster" pwn
        else
            echo_text "Pwned: ${device_pwnd}"
        fi
    else
        echo_text "gaster pwn"
        "$BIN_DIR/gaster" pwn
    fi
    echo_text "gaster reset"
    "$BIN_DIR/gaster" reset
    echo_text "irecovery -f iBSS.img4"
    "$BIN_DIR/irecovery" -f sshramdisk/iBSS.img4
    sleep 5
    echo_text "irecovery -f iBEC.img4"
    "$BIN_DIR/irecovery" -f sshramdisk/iBEC.img4
    if [ "$check" = '0x8010' ] || [ "$check" = '0x8015' ] || [ "$check" = '0x8011' ] || [ "$check" = '0x8012' ]; then
        echo_text "irecovery -c go"
        "$BIN_DIR/irecovery" -c go
    fi
    sleep 5
    if ! ("$BIN_DIR/irecovery" -q 2>/dev/null | grep -q 'MODE: Recovery'); then
        echo_warn "Unable to find device in recovery mode, unplug and replug device now"
    fi
    while ! ("$BIN_DIR/irecovery" -q 2>/dev/null | grep -q 'MODE: Recovery'); do
        sleep 1
    done
    if [ -s sshramdisk/logo.img4 ]; then
        echo_text "irecovery -f logo.img4"
        "$BIN_DIR/irecovery" -f sshramdisk/logo.img4
        echo_text "irecovery -c 'setpicture 0x1'"
        "$BIN_DIR/irecovery" -c "setpicture 0x1"
    fi
    echo_text "irecovery -f ramdisk.img4"
    "$BIN_DIR/irecovery" -f sshramdisk/ramdisk.img4
    echo_text "irecovery -c ramdisk"
    "$BIN_DIR/irecovery" -c ramdisk
    if [ "$major" -ge 16 ]; then
        echo_text "irecovery -f sep-firmware.img4"
        "$BIN_DIR/irecovery" -f sshramdisk/sep-firmware.img4
        echo_text "irecovery -c rsepfirmware"
        "$BIN_DIR/irecovery" -c rsepfirmware
    fi
    echo_text "irecovery -f devicetree.img4"
    "$BIN_DIR/irecovery" -f sshramdisk/devicetree.img4
    echo_text "irecovery -c devicetree"
    "$BIN_DIR/irecovery" -c devicetree
    if [ "$major" -ge 12 ]; then
        echo_text "irecovery -f trustcache.img4"
        "$BIN_DIR/irecovery" -f sshramdisk/trustcache.img4
        echo_text "irecovery -c firmware"
        "$BIN_DIR/irecovery" -c firmware
    fi
    echo_text "irecovery -f kernelcache.img4"
    "$BIN_DIR/irecovery" -f sshramdisk/kernelcache.img4
    echo_text "irecovery -c bootx"
    "$BIN_DIR/irecovery" -c bootx

    echo_text "Device should now show text on screen, run ./sshrd.sh ssh to SSH into device"
    exit 0
fi

if [ ! -f "other/shsh/${check}.shsh" ]; then
    echo_error "Unsupported device CPID: ${check}"
    exit 1
fi

use_premade_164=0
if ([ "$deviceid" = 'iPad7,11' ] || [ "$deviceid" = 'iPad7,12' ]) && [ "$major" -ge 18 ]; then
    echo_warn "Unable to patch 18.x iBSS and iBEC with current iBoot64Patcher, will create 17.0 ramdisk"; pause
    version="17.0"
    major=17
    minor=0
    patch=0
elif ([ "$deviceid" = 'iPad6,3' ] || [ "$deviceid" = 'iPad6,4' ] || [ "$deviceid" = 'iPad6,7' ] || [ "$deviceid" = 'iPad6,8' ] || [ "$deviceid" = 'iPad6,11' ] || [ "$deviceid" = 'iPad6,12' ]) && [ "$major" -eq 16 ]; then
    echo_warn "Unable to patch A9(X) 16.x iBSS and iBEC with current iBoot64Patcher, will create 16.4 ramdisk with pre-made iBSS.img4 and iBEC.img4"; pause
    version="16.4"
    major=16
    minor=4
    patch=0
    use_premade_164=1
fi

ipsw_json="$(curl -fsSL --connect-timeout 15 --max-time 30 "https://api.ipsw.me/v4/device/${deviceid}?type=ipsw" || true)"
if [ -z "$ipsw_json" ]; then
    echo_error "Failed to query ipsw.me API for $deviceid (check network connection)"
    exit 1
fi

ipswurl="$(printf '%s' "$ipsw_json" | "$BIN_DIR/jq" -r --arg v "$version" '[.firmwares[] | select(.version==$v) | .url][0] // empty' 2>/dev/null || true)"
if [ -z "$ipswurl" ] || [ "$ipswurl" = "null" ]; then
    echo_error "Unable to find IPSW for $deviceid iOS $version"
    exit 1
fi

if [ "$check" = '0x8960' ] && [ "$OS_NAME" = 'Linux' ]; then
    if [ -z "$("$BIN_DIR/irecovery" -q 2>/dev/null | grep "PWND" | cut -c 7- || true)" ]; then
        echo_warn "Linux and A7 device detected, please use ipwnder_lite to enter pwnDFU mode first, otherwise boot process will likely fail"; pause
    fi
else
    "$BIN_DIR/gaster" pwn
fi

detach_ramdisk_mounts
rm -rf sshramdisk work 12rd
mkdir work sshramdisk
"$BIN_DIR/img4tool" -e -s "other/shsh/${check}.shsh" -m work/IM4M
"$BIN_DIR/img4" -i other/bootlogo.im4p -o sshramdisk/logo.img4 -M work/IM4M -A -T rlgo
printf '%s\n' "$version" > sshramdisk/version.txt
touch "sshramdisk/${replace}"

cd work
"../$BIN_DIR/pzb" -g BuildManifest.plist "$ipswurl"

ibss_path="$(extract_manifest_path BuildManifest.plist "$replace" 'iBSS[.]')"
ibec_path="$(extract_manifest_path BuildManifest.plist "$replace" 'iBEC[.]')"
dtree_path="$(extract_manifest_path BuildManifest.plist "$replace" 'DeviceTree[.]')"
kc_path="$(extract_manifest_path BuildManifest.plist "$replace" 'kernelcache\.release')"
rdsk_path="$(extract_ramdisk_path BuildManifest.plist || true)"
sep_path=""
if [ "$major" -ge 16 ]; then
    sep_path="$(extract_manifest_path BuildManifest.plist "$replace" 'sep-firmware[.]')"
fi

if [ -z "$ibss_path" ] || [ -z "$ibec_path" ] || [ -z "$dtree_path" ] || [ -z "$kc_path" ] || [ -z "$rdsk_path" ]; then
    cd ..
    echo_error "Failed to extract firmware component paths from BuildManifest.plist for ${replace}"
    exit 1
fi
if [ "$major" -ge 16 ] && [ -z "$sep_path" ]; then
    cd ..
    echo_error "Failed to extract sep-firmware path from BuildManifest.plist for ${replace}"
    exit 1
fi

if [ "$use_premade_164" -eq 0 ]; then
    "../$BIN_DIR/pzb" -g "$ibss_path" "$ipswurl"
    "../$BIN_DIR/pzb" -g "$ibec_path" "$ipswurl"
fi
"../$BIN_DIR/pzb" -g "$dtree_path" "$ipswurl"

if [ "$major" -ge 16 ]; then
    "../$BIN_DIR/pzb" -g "$sep_path" "$ipswurl"
fi

if [ "$major" -ge 12 ]; then
    "../$BIN_DIR/pzb" -g "Firmware/${rdsk_path}.trustcache" "$ipswurl"
fi

"../$BIN_DIR/pzb" -g "$kc_path" "$ipswurl"
"../$BIN_DIR/pzb" -g "$rdsk_path" "$ipswurl"
cd ..

ibss_file="work/$(basename "$ibss_path")"
ibec_file="work/$(basename "$ibec_path")"
dtree_file="work/$(basename "$dtree_path")"
kc_file="work/$(basename "$kc_path")"
rdsk_file="work/$(basename "$rdsk_path")"
sep_file=""
if [ -n "$sep_path" ]; then
    sep_file="work/$(basename "$sep_path")"
fi
trustcache_file="work/$(basename "$rdsk_path").trustcache"

devicetree_ivkey="$(sed -n "s/^${replace}_${version}_DeviceTree=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
ibec_ivkey="$(sed -n "s/^${replace}_${version}_iBEC=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
ibss_ivkey="$(sed -n "s/^${replace}_${version}_iBSS=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
kernelcache_ivkey="$(sed -n "s/^${replace}_${version}_Kernelcache=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
restoreramdisk_ivkey="$(sed -n "s/^${replace}_${version}_RestoreRamdisk=\"\([^\"]*\)\"$/\1/p" other/ivkey)"

if [ "$use_premade_164" -eq 1 ]; then
    if [ ! -f "other/16.4/${replace}_16.4_iBSS.img4" ] || [ ! -f "other/16.4/${replace}_16.4_iBEC.img4" ]; then
        echo_error "Missing pre-made 16.4 iBSS/iBEC for ${replace}"
        exit 1
    fi
    cp -v "other/16.4/${replace}_16.4_iBSS.img4" sshramdisk/iBSS.img4
    cp -v "other/16.4/${replace}_16.4_iBEC.img4" sshramdisk/iBEC.img4
else
    if [ "$check" = '0x8960' ] && [ -n "$ibss_ivkey" ] && [ -n "$ibec_ivkey" ]; then
        "$BIN_DIR/img4" -i "$ibss_file" -o work/iBSS.dec -k "$ibss_ivkey"
        "$BIN_DIR/img4" -i "$ibec_file" -o work/iBEC.dec -k "$ibec_ivkey"
    else
        "$BIN_DIR/gaster" decrypt "$ibss_file" work/iBSS.dec
        "$BIN_DIR/gaster" decrypt "$ibec_file" work/iBEC.dec
    fi

    boot_args="rd=md0 debug=0x2014e -v wdt=-1"
    if [ "$check" = '0x8960' ] || [ "$check" = '0x7000' ] || [ "$check" = '0x7001' ]; then
        boot_args="${boot_args} nand-enable-reformat=1 -restore"
    fi

    if ([ "$major" -eq 10 ] && [ "$minor" -lt 3 ]) || [ "$major" -lt 10 ] || ([ "$major" -le 12 ] && ([ "$deviceid" = 'iPad6,3' ] || [ "$deviceid" = 'iPad6,4' ] || [ "$deviceid" = 'iPad6,7' ] || [ "$deviceid" = 'iPad6,8' ] || [ "$deviceid" = 'iPad6,11' ] || [ "$deviceid" = 'iPad6,12' ])); then
        if [ "$major" -lt 10 ]; then
            boot_args="${boot_args} amfi=0xff cs_enforcement_disable=1"
        fi
        "$BIN_DIR/kairos" work/iBSS.dec work/iBSS.patched
        "$BIN_DIR/img4" -i work/iBSS.patched -o sshramdisk/iBSS.img4 -M work/IM4M -A -T ibss
        "$BIN_DIR/kairos" work/iBEC.dec work/iBEC.patched -b "$boot_args" -n
        "$BIN_DIR/img4" -i work/iBEC.patched -o sshramdisk/iBEC.img4 -M work/IM4M -A -T ibec
    else
        "$BIN_DIR/iBoot64Patcher" work/iBSS.dec work/iBSS.patched
        "$BIN_DIR/img4" -i work/iBSS.patched -o sshramdisk/iBSS.img4 -M work/IM4M -A -T ibss
        "$BIN_DIR/iBoot64Patcher" work/iBEC.dec work/iBEC.patched -b "$boot_args" -n
        "$BIN_DIR/img4" -i work/iBEC.patched -o sshramdisk/iBEC.img4 -M work/IM4M -A -T ibec
    fi
fi

if [ "$major" -lt 10 ]; then
    if [ "$check" != '0x8960' ] || [ -z "$kernelcache_ivkey" ]; then
        kernelcache_ivkey="$(decrypt_kbag_ivkey "$kc_file")"
    fi
    "$BIN_DIR/img4" -i "$kc_file" -o work/kernelcache.im4p -k "$kernelcache_ivkey" -D
    "$BIN_DIR/img4" -i work/kernelcache.im4p -o sshramdisk/kernelcache.img4 -M work/IM4M -T rkrn
else
    "$BIN_DIR/img4" -i "$kc_file" -o work/kcache.raw
    "$BIN_DIR/KPlooshFinder" work/kcache.raw work/kcache.patched
    "$BIN_DIR/kerneldiff" work/kcache.raw work/kcache.patched work/kc.bpatch
    if [ "$OS_NAME" = 'Linux' ]; then
        "$BIN_DIR/img4" -i "$kc_file" -o sshramdisk/kernelcache.img4 -M work/IM4M -T rkrn -P work/kc.bpatch -J
    else
        "$BIN_DIR/img4" -i "$kc_file" -o sshramdisk/kernelcache.img4 -M work/IM4M -T rkrn -P work/kc.bpatch
    fi
fi

if [ "$major" -eq 10 ] && [ "$minor" -lt 3 ]; then
    "$BIN_DIR/img4" -i "$dtree_file" -o sshramdisk/devicetree.img4 -M work/IM4M -T rdtr
elif [ "$major" -lt 10 ]; then
    if [ "$check" != '0x8960' ] || [ -z "$devicetree_ivkey" ]; then
        devicetree_ivkey="$(decrypt_kbag_ivkey "$dtree_file")"
    fi
    "$BIN_DIR/img4" -i "$dtree_file" -o work/dtree.raw -k "$devicetree_ivkey"
    "$BIN_DIR/img4" -i work/dtree.raw -o sshramdisk/devicetree.img4 -A -M work/IM4M -T rdtr
else
    "$BIN_DIR/img4" -i "$dtree_file" -o sshramdisk/devicetree.img4 -M work/IM4M -T rdtr
fi

if [ "$major" -ge 16 ]; then
    "$BIN_DIR/img4" -i "$sep_file" -o sshramdisk/sep-firmware.img4 -M work/IM4M -T rsep
fi

if [ "$major" -ge 12 ]; then
    "$BIN_DIR/img4" -i "$trustcache_file" -o sshramdisk/trustcache.img4 -M work/IM4M -T rtsc
fi

if [ "$major" -lt 10 ]; then
    if [ "$check" != '0x8960' ] || [ -z "$restoreramdisk_ivkey" ]; then
        restoreramdisk_ivkey="$(decrypt_kbag_ivkey "$rdsk_file")"
    fi
    "$BIN_DIR/img4" -i "$rdsk_file" -o work/ramdisk.dmg -k "$restoreramdisk_ivkey"
else
    "$BIN_DIR/img4" -i "$rdsk_file" -o work/ramdisk.dmg
fi

if [ "$OS_NAME" = 'Darwin' ]; then
    if ([ "$major" -eq 16 ] && [ "$minor" -ge 1 ]) || [ "$major" -gt 16 ]; then
        :
    elif ([ "$major" -eq 11 ] && [ "$minor" -lt 3 ]) || [ "$major" -eq 10 ] || [ "$major" -eq 9 ]; then
        hdiutil resize -size 110MB work/ramdisk.dmg
    elif [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
        hdiutil resize -size 50MB work/ramdisk.dmg
    else
        hdiutil resize -size 210MB work/ramdisk.dmg
    fi
    detach_ramdisk_mounts
    hdiutil attach -mountpoint /tmp/SSHRD work/ramdisk.dmg -owners off

    if ([ "$major" -eq 16 ] && [ "$minor" -ge 1 ]) || [ "$major" -gt 16 ]; then
        hdiutil create -size 210m -imagekey diskimage-class=CRawDiskImage -format UDZO -fs HFS+ -layout NONE -srcfolder /tmp/SSHRD -copyuid root work/ramdisk1.dmg
        hdiutil detach -force /tmp/SSHRD
        hdiutil attach -mountpoint /tmp/SSHRD work/ramdisk1.dmg -owners off
    fi

    if [ "$replace" = 'j42dap' ]; then
        "$BIN_DIR/gtar" -x --no-overwrite-dir -f sshtars/atvssh.tar.gz -C /tmp/SSHRD/
    elif [ "$check" = '0x8012' ]; then
        "$BIN_DIR/gtar" -x --no-overwrite-dir -f sshtars/t2ssh.tar.gz -C /tmp/SSHRD/
        echo_warn "T2 MIGHT HANG AND DO NOTHING WHEN BOOTING THE RAMDISK!"
    else
        if [ "$major" -lt 12 ]; then
            ipswurl12="$(printf '%s' "$ipsw_json" | "$BIN_DIR/jq" -r '[.firmwares[] | select(.version=="12.0") | .url][0] // [.firmwares[] | select(.version | startswith("12.")) | .url][0] // empty' 2>/dev/null || true)"
            if [ -z "$ipswurl12" ] || [ "$ipswurl12" = "null" ]; then
                echo_error "Unable to find iOS 12 IPSW for $deviceid"
                exit 1
            fi
            mkdir 12rd
            cd 12rd
            "../$BIN_DIR/pzb" -g BuildManifest.plist "$ipswurl12"
            rd12_path="$(extract_ramdisk_path BuildManifest.plist || true)"
            if [ -z "$rd12_path" ]; then
                cd ..
                echo_error "Failed to extract iOS 12 RestoreRamDisk path from BuildManifest.plist"
                exit 1
            fi
            "../$BIN_DIR/pzb" -g "$rd12_path" "$ipswurl12"
            "../$BIN_DIR/img4" -i "$(basename "$rd12_path")" -o ramdisk.dmg
            hdiutil attach -mountpoint /tmp/12rd ramdisk.dmg -owners off
            cp /tmp/12rd/usr/lib/libiconv.2.dylib /tmp/12rd/usr/lib/libcharset.1.dylib /tmp/SSHRD/usr/lib/
            hdiutil detach -force /tmp/12rd
            cd ..
            rm -rf 12rd
        fi
        if [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
            "$BIN_DIR/gtar" -x --no-overwrite-dir -f sshtars/iram.tar.gz -C /tmp/SSHRD/
            touch sshramdisk/device_port_44
        else
            "$BIN_DIR/gtar" -x --no-overwrite-dir -f sshtars/ssh.tar.gz -C /tmp/SSHRD/
        fi
        tar -xvf other/sbplist.tar -C /tmp/SSHRD/
    fi
    hdiutil detach -force /tmp/SSHRD
    if ([ "$major" -eq 16 ] && [ "$minor" -ge 1 ]) || [ "$major" -gt 16 ]; then
        hdiutil resize -sectors min work/ramdisk1.dmg
    else
        hdiutil resize -sectors min work/ramdisk.dmg
    fi
else
    if ([ "$major" -eq 16 ] && [ "$minor" -ge 1 ]) || [ "$major" -gt 16 ]; then
        echo_error "Creating 16.1+ ramdisk is only supported on macOS, this is due to ramdisks switching to APFS over HFS+, and another dmg library has to be used"
        exit 1
    elif ([ "$major" -eq 11 ] && [ "$minor" -lt 3 ]) || [ "$major" -eq 10 ] || [ "$major" -eq 9 ]; then
        "$BIN_DIR/hfsplus" work/ramdisk.dmg grow 110000000
    elif [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
        "$BIN_DIR/hfsplus" work/ramdisk.dmg grow 50000000
    else
        "$BIN_DIR/hfsplus" work/ramdisk.dmg grow 210000000
    fi

    if [ "$replace" = 'j42dap' ]; then
        "$BIN_DIR/hfsplus" work/ramdisk.dmg untar sshtars/atvssh.tar
    elif [ "$check" = '0x8012' ]; then
        "$BIN_DIR/hfsplus" work/ramdisk.dmg untar sshtars/t2ssh.tar
        echo_warn "T2 MIGHT HANG AND DO NOTHING WHEN BOOTING THE RAMDISK!"
    else
        if [ "$major" -lt 12 ]; then
            ipswurl12="$(printf '%s' "$ipsw_json" | "$BIN_DIR/jq" -r '[.firmwares[] | select(.version=="12.0") | .url][0] // [.firmwares[] | select(.version | startswith("12.")) | .url][0] // empty' 2>/dev/null || true)"
            if [ -z "$ipswurl12" ] || [ "$ipswurl12" = "null" ]; then
                echo_error "Unable to find iOS 12 IPSW for $deviceid"
                exit 1
            fi
            mkdir 12rd
            cd 12rd
            "../$BIN_DIR/pzb" -g BuildManifest.plist "$ipswurl12"
            rd12_path="$(extract_ramdisk_path BuildManifest.plist || true)"
            if [ -z "$rd12_path" ]; then
                cd ..
                echo_error "Failed to extract iOS 12 RestoreRamDisk path from BuildManifest.plist"
                exit 1
            fi
            "../$BIN_DIR/pzb" -g "$rd12_path" "$ipswurl12"
            "../$BIN_DIR/img4" -i "$(basename "$rd12_path")" -o ramdisk.dmg
            "../$BIN_DIR/hfsplus" ramdisk.dmg extract usr/lib/libcharset.1.dylib libcharset.1.dylib
            "../$BIN_DIR/hfsplus" ramdisk.dmg extract usr/lib/libiconv.2.dylib libiconv.2.dylib
            "../$BIN_DIR/hfsplus" ../work/ramdisk.dmg add libiconv.2.dylib usr/lib/libiconv.2.dylib
            "../$BIN_DIR/hfsplus" ../work/ramdisk.dmg add libcharset.1.dylib usr/lib/libcharset.1.dylib
            cd ..
            rm -rf 12rd
        fi
        if [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
            "$BIN_DIR/hfsplus" work/ramdisk.dmg untar sshtars/iram.tar
            touch sshramdisk/device_port_44
        else
            "$BIN_DIR/hfsplus" work/ramdisk.dmg untar sshtars/ssh.tar
        fi
        "$BIN_DIR/hfsplus" work/ramdisk.dmg untar other/sbplist.tar
    fi
fi

if [ "$OS_NAME" = 'Darwin' ] && (([ "$major" -eq 16 ] && [ "$minor" -ge 1 ]) || [ "$major" -gt 16 ]); then
    "$BIN_DIR/img4" -i work/ramdisk1.dmg -o sshramdisk/ramdisk.img4 -M work/IM4M -A -T rdsk
else
    "$BIN_DIR/img4" -i work/ramdisk.dmg -o sshramdisk/ramdisk.img4 -M work/IM4M -A -T rdsk
fi
rm -rf work 12rd
echo_text "Finished! Please use ./sshrd.sh boot to boot your device"
exit 0
