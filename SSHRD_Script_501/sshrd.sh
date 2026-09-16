#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

version="$1"

major=$(echo "$version" | cut -d. -f1)
minor=$(echo "$version" | cut -d. -f2)
patch=$(echo "$version" | cut -d. -f3)

color_R=$(tput setaf 9)
color_G=$(tput setaf 10)
color_B=$(tput setaf 12)
color_Y=$(tput setaf 208)
color_N=$(tput sgr0)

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
    echo "${color_R}[ERROR] ${1}${color_N}"
}

pause() {
    echo_input "Press Enter/Return to continue (or press Ctrl+C to cancel)"
    read
}

ERR_HANDLER () {
    [ $? -eq 0 ] && exit
    echo_error "An error occurred"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
}

trap ERR_HANDLER EXIT

if [ -z "$1" ] || [ -n "$2" ]; then
    echo_text "Basic usage:"
    echo_code "./sshrd.sh <ramdisk version>"
    echo_code "./sshrd.sh boot"
    echo_code "./sshrd.sh ssh"
    echo_text "See README.md for more information"
    exit
fi

if [ ! -e sshtars/ssh.tar ] && [ "$(uname)" = 'Linux' ]; then
    gzip -d -k sshtars/ssh.tar.gz
    gzip -d -k sshtars/t2ssh.tar.gz
    gzip -d -k sshtars/atvssh.tar.gz
    gzip -d -k sshtars/iram.tar.gz
fi

if [ "$(uname)" = 'Darwin' ]; then
    /usr/bin/xattr -cr "$(uname)"
fi

chmod -R 777 "$(uname)" userdata > /dev/null 2>&1 || true

if [ "$1" = 'clean' ]; then
    rm -rf sshramdisk work 12rd sshtars/*.tar .DS_Store */.DS_Store */*/.DS_Store
    echo_text "Removed temporary files"
    exit
elif [ "$1" = 'dump-blobs' ]; then
    mkdir -p userdata/shsh2
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    version=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "sw_vers -productVersion")
    version=${version%%.*}
    if [ "$version" -ge 16 ]; then
        device=rdisk2
        echo_text "If your device is on 16.0+, it is recommended to use Legacy iOS Kit to dump fully useful blobs, go here for more details: https://github.com/LukeZGD/Legacy-iOS-Kit/wiki/Saving-onboard-SHSH-blobs-of-current-iOS-version"; pause
    else
        device=rdisk1
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cat /dev/$device" | dd of=dump.raw bs=256 count=$((0x4000))
    "$(uname)"/"$(uname -m)"/img4tool --convert -s userdata/shsh2/"$(date '+%Y-%m-%d_%H-%M-%S')".shsh2 dump.raw
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    rm -f dump.raw
    echo_text "Onboard blobs dumped as userdata/shsh2/"$(date '+%Y-%m-%d_%H-%M-%S')".shsh2"
    exit
elif [ "$1" = 'reboot' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/reboot"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    echo_text "Device should now reboot"
    exit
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
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    if [ -e sshramdisk/device_port_44 ]; then
        echo_text "If stuck here, unplug and replug device, run ./sshrd.sh ssh again"
        "$(uname)"/"$(uname -m)"/iproxy 2222 44 > /dev/null 2>&1 &
    else
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no || true
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--backup-activation-openssh' ] || [ "$1" = '--restore-activation-openssh' ]; then
    action="$1"
    echo_text "Using OpenSSH on the normally booted device"
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi

    killall iproxy > /dev/null 2>&1 || true
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 -s 127.0.0.1 > /dev/null 2>&1 &
    iproxy_pid=$!
    sleep 2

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

    SSHPASS_BIN="$(uname)/$(uname -m)/sshpass"
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss"
    ssh_device() {
        "$SSHPASS_BIN" -p "$SSH_PASS" ssh -p 2222 $SSH_OPTS root@127.0.0.1 "$@"
    }
    scp_from_device() {
        "$SSHPASS_BIN" -p "$SSH_PASS" scp -p -P 2222 $SSH_OPTS "root@127.0.0.1:$1" "$2"
    }
    scp_to_device() {
        "$SSHPASS_BIN" -p "$SSH_PASS" scp -p -P 2222 $SSH_OPTS "$1" "root@127.0.0.1:$2"
    }
    stop_openssh_proxy() {
        kill "$iproxy_pid" > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
    }

    # Resolve the device UDID before probing OpenSSH; it is required to enter recovery mode.
    IDEVICEINFO_BIN=""
    if command -v ideviceinfo > /dev/null 2>&1; then
        IDEVICEINFO_BIN="$(command -v ideviceinfo)"
    elif [ -x "$(uname)/$(uname -m)/ideviceinfo" ]; then
        IDEVICEINFO_BIN="$(uname)/$(uname -m)/ideviceinfo"
    fi
    device_udid=""
    if [ -n "$IDEVICEINFO_BIN" ]; then
        device_udid=$("$IDEVICEINFO_BIN" -s -k UniqueDeviceID 2>/dev/null | tr -d '\r\n')
        [ -n "$device_udid" ] || device_udid=$("$IDEVICEINFO_BIN" -k UniqueDeviceID 2>/dev/null | tr -d '\r\n')
    fi
    ENTER_RECOVERY_BIN=""
    if command -v ideviceenterrecovery > /dev/null 2>&1; then
        ENTER_RECOVERY_BIN="$(command -v ideviceenterrecovery)"
    elif [ -x "$(uname)/$(uname -m)/ideviceenterrecovery" ]; then
        ENTER_RECOVERY_BIN="$(uname)/$(uname -m)/ideviceenterrecovery"
    fi
    recovery_serial=""
    version_plist="/tmp/sshrd-openssh-SystemVersion.plist"
    rm -f "$version_plist"
    if ! ssh_device "test -f /System/Library/CoreServices/SystemVersion.plist" || \
       ! scp_from_device "/System/Library/CoreServices/SystemVersion.plist" "$version_plist" > /dev/null 2>&1; then
        # A missing SystemVersion.plist means OpenSSH is not usable (or the device is
        # locked/not in normal mode). Enter recovery temporarily to obtain SRNM.
        if [ "$action" != '--backup-activation-openssh' ] || [ -z "$device_udid" ] || [ -z "$ENTER_RECOVERY_BIN" ]; then
            echo_error "[ERROR] Failed to read SystemVersion.plist through OpenSSH"
            stop_openssh_proxy
            exit 1
        fi
        echo_warn "[SERIAL_RECOVERY] SystemVersion.plist could not be read; entering recovery mode to obtain the serial number"
        stop_openssh_proxy
        "$ENTER_RECOVERY_BIN" "$device_udid"
        recovery_tool="$(uname)/$(uname -m)/irecovery"
        recovery_ready=0
        for _ in $(seq 1 60); do
            recovery_query=$("$recovery_tool" -q 2>/dev/null || true)
            if printf '%s\n' "$recovery_query" | grep -qiE 'MODE: Recovery|MODE: recovery'; then
                recovery_serial=$(printf '%s\n' "$recovery_query" | awk -F': *' '/^(SRNM|SERIAL|SERIALNUMBER):/{print $2; exit}' | tr -d '\r[:space:]')
                recovery_ready=1
                break
            fi
            sleep 1
        done
        if [ "$recovery_ready" -ne 1 ] || [ -z "$recovery_serial" ]; then
            echo_error "[ERROR] Failed to enter recovery mode or read the device serial number"
            exit 1
        fi
        echo_text "Serial number obtained in recovery mode: $recovery_serial"
        "$recovery_tool" -n > /dev/null 2>&1 || true
        read -p "$(echo_text "Is the device back at the lock screen/home screen after exiting recovery? (yes/YES): ")" boot_confirm
        if [ "$boot_confirm" != "yes" ] && [ "$boot_confirm" != "YES" ]; then
            echo_error "[ERROR] Device was not confirmed as booted normally"
            exit 1
        fi
        killall iproxy > /dev/null 2>&1 || true
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 -s 127.0.0.1 > /dev/null 2>&1 &
        iproxy_pid=$!
        sleep 3
        if ! ssh_device "test -f /System/Library/CoreServices/SystemVersion.plist" || \
           ! scp_from_device "/System/Library/CoreServices/SystemVersion.plist" "$version_plist" > /dev/null 2>&1; then
            echo_error "[ERROR] OpenSSH is still unavailable after returning to normal mode"
            stop_openssh_proxy
            exit 1
        fi
    fi

    device_version=$(grep -A1 '<key>ProductVersion</key>' "$version_plist" | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/' | head -1)
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' "$version_plist" | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/' | head -1)
    rm -f "$version_plist"
    if [ -z "$device_version" ]; then
        echo_error "[ERROR] ProductVersion is missing from SystemVersion.plist"
        stop_openssh_proxy
        exit 1
    fi

    device_major=$(echo "$device_version" | cut -d. -f1)
    device_minor=$(echo "$device_version" | cut -d. -f2)
    device_minor=${device_minor:-0}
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
            if [ "$device_major" -gt 9 ] 2>/dev/null; then
                activation_dir="$(ssh_device 'for directory in /private/var/containers/Data/System/*/Library; do [ -d "$directory/activation_records" ] && echo "$directory/activation_records" && exit; done; for directory in /private/var/containers/Data/System/*/Library; do [ -d "$directory/internal" ] && echo "$directory/activation_records" && exit; done' | tr -d '\r' | head -1)"
                activation_owner="mobile:nobody"
            else
                echo_error "[ERROR] Unsupported iOS version: $device_version"
                stop_openssh_proxy
                exit 1
            fi
            ;;
    esac
    if [ -z "$activation_dir" ]; then
        echo_error "[ERROR] Failed to resolve the activation_records directory for iOS $device_version"
        stop_openssh_proxy
        exit 1
    fi

    commcenter_path="/private/var/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
    ic_info_path="/private/var/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    IDEVICEINFO_BIN=""
    if command -v ideviceinfo > /dev/null 2>&1; then
        IDEVICEINFO_BIN="$(command -v ideviceinfo)"
    elif [ -x "$(uname)/$(uname -m)/ideviceinfo" ]; then
        IDEVICEINFO_BIN="$(uname)/$(uname -m)/ideviceinfo"
    fi
    serial_number=""
    device_model=""
    device_model_name=""
    if [ -n "$IDEVICEINFO_BIN" ]; then
        serial_number=$("$IDEVICEINFO_BIN" -k SerialNumber 2>/dev/null | tr -d '\r\n')
        if [ -z "$serial_number" ]; then
            serial_number=$("$IDEVICEINFO_BIN" -s -k SerialNumber 2>/dev/null | tr -d '\r\n')
        fi
        device_udid=$("$IDEVICEINFO_BIN" -s -k UniqueDeviceID 2>/dev/null | tr -d '\r\n')
        if [ -z "$device_udid" ]; then
            device_udid=$("$IDEVICEINFO_BIN" -k UniqueDeviceID 2>/dev/null | tr -d '\r\n')
        fi
        device_model=$("$IDEVICEINFO_BIN" -s -k ProductType 2>/dev/null | tr -d '\r\n')
        [ -n "$device_model" ] || device_model=$("$IDEVICEINFO_BIN" -k ProductType 2>/dev/null | tr -d '\r\n')
        device_model_name=$("$IDEVICEINFO_BIN" -s -k ProductTypeName 2>/dev/null | tr -d '\r\n')
        [ -n "$device_model_name" ] || device_model_name=$("$IDEVICEINFO_BIN" -s -k DeviceName 2>/dev/null | tr -d '\r\n')
    fi
    if [ -z "$serial_number" ] && [ -n "$recovery_serial" ]; then
        serial_number="$recovery_serial"
    fi
    if [ -z "$serial_number" ]; then
        echo_error "[ERROR] SerialNumber is unavailable; recovery-mode serial retrieval did not complete"
        stop_openssh_proxy
        exit 1
    fi
    device_identifier="$serial_number"
    if [ -z "$device_identifier" ]; then
        echo_error "[ERROR] Failed to determine a backup folder name"
        stop_openssh_proxy
        exit 1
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

        activation_path=$(ssh_device "for file in $activation_dir/*_record.plist; do [ -f \"\$file\" ] && echo \"\$file\" && break; done" | tr -d '\r' | head -1)
        if [ -z "$activation_path" ] || ! scp_from_device "$activation_path" "$backup_dir/" > /dev/null 2>&1; then
            echo_error "[ERROR] activation_record.plist does not exist at $activation_dir"
            stop_openssh_proxy
            exit 1
        fi
        if ! scp_from_device "$commcenter_path" "$backup_dir/" > /dev/null 2>&1; then
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
            stop_openssh_proxy
            exit 1
        fi
        if ! scp_from_device "$ic_info_path" "$backup_dir/" > /dev/null 2>&1; then
            echo_error "[ERROR] IC-Info.sisv does not exist on device"
            stop_openssh_proxy
            exit 1
        fi
        if [ ! -s "$backup_dir"/*_record.plist ] || \
           [ ! -s "$backup_dir/com.apple.commcenter.device_specific_nobackup.plist" ] || \
           [ ! -s "$backup_dir/IC-Info.sisv" ]; then
            echo_error "[ERROR] Failed to save one or more activation files"
            stop_openssh_proxy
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
            stop_openssh_proxy
            exit 1
        fi

        ssh_device "mkdir -p '$activation_dir' /private/var/wireless/Library/Preferences /private/var/mobile/Library/FairPlay/iTunes_Control/iTunes"
        scp_to_device "$activation_file" "/tmp/$(basename "$activation_file")"
        scp_to_device "$backup_dir/com.apple.commcenter.device_specific_nobackup.plist" "/tmp/com.apple.commcenter.device_specific_nobackup.plist"
        scp_to_device "$backup_dir/IC-Info.sisv" "/tmp/IC-Info.sisv"
        ssh_device "mv -f /tmp/*_record.plist '$activation_dir'/ && chmod 666 '$activation_dir'/*_record.plist && chown $activation_owner '$activation_dir'/*_record.plist || true"
        ssh_device "mv -f /tmp/com.apple.commcenter.device_specific_nobackup.plist '$commcenter_path' && chmod 600 '$commcenter_path' && chown _wireless:_wireless '$commcenter_path' || true"
        ssh_device "mv -f /tmp/IC-Info.sisv '$ic_info_path' && chmod 664 '$ic_info_path' && chown mobile:mobile '$ic_info_path' || true"
        if ! ssh_device "test -s '$activation_dir'/*_record.plist -a -s '$commcenter_path' -a -s '$ic_info_path'"; then
            echo_error "[ERROR] Failed to restore one or more activation files"
            stop_openssh_proxy
            exit 1
        fi
        echo_text "Activation files restored to the iOS $device_version paths through OpenSSH"
    fi

    stop_openssh_proxy
    exit 0
elif [ "$1" = '--backup-activation' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    if ! "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -e /mnt2/tmp"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/mount_filesystems || true"
    fi
    ramdisk_version=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/sw_vers -productVersion")
    ramdisk_major=${ramdisk_version%%.*}
    if [ "$ramdisk_major" -ge 15 ]; then
        serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/mnt1/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    else
        serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    fi
    if [ -s userdata/activation_records/$serial_number/*_record.plist ] || [ -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ] || [ -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
        echo_warn "Activation files exist, proceeding will overwrite previous files"; pause
    fi
    mkdir -p userdata/activation_records/$serial_number
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no "root@127.0.0.1:/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" userdata/activation_records/$serial_number > /dev/null 2>&1 || true    # Generally activation_record.plist, sometimes pod_record.plist
    else
        echo_error "activation_record.plist does not exist on device"
    fi
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist userdata/activation_records/$serial_number || true
    else
        echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
    fi
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv userdata/activation_records/$serial_number || true
        if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_error "IC-Info.sisv is currently undownloadable, delete /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv, reboot to lock screen, this will generate a downloadable IC-Info.sisv, boot SSH ramdisk and try again"
        else
            :
        fi
    else
        echo_error "IC-Info.sisv does not exist on device"
    fi
    if [ -s userdata/activation_records/$serial_number/*_record.plist ] && [ -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ] && [ -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
        echo_text "Activation files saved to userdata/activation_records/$serial_number"
    else
        echo_error "Failed to save one or more activation files, if caused by undownloadable IC-Info.sisv, follow the instruction above, otherwise make sure device is activated properly"
    fi
    
    # Obtain previous phone number from com.apple.commcenter.plist, requires plistutil installed on Linux
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/wireless/Library/Preferences/com.apple.commcenter.plist . > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Darwin' ]; then
        /usr/bin/plutil -convert xml1 com.apple.commcenter.plist > /dev/null 2>&1 || true
    else
        plistutil -i com.apple.commcenter.plist -o com.apple.commcenter.plist > /dev/null 2>&1 || true
    fi
    cdma_network_phone_number=$(grep -A1 '<key>CDMANetworkPhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    network_phone_number=$(grep -A1 '<key>NetworkPhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    phone_number=$(grep -A1 '<key>PhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    sim_phone_number=$(grep -A1 '<key>SIMPhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    rm -f com.apple.commcenter.plist
    if [ -n "$cdma_network_phone_number" ] || [ -n "$network_phone_number" ] || [ -n "$phone_number" ] || [ -n "$sim_phone_number" ]; then
        echo_text "Possible Phone Number(s): "+$phone_number" "$network_phone_number" "$sim_phone_number" "$cdma_network_phone_number""
    fi
    
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--restore-activation' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    if ! "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -e /mnt2/tmp"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/mount_filesystems || true"
    fi
    ramdisk_version=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/sw_vers -productVersion")
    ramdisk_major=${ramdisk_version%%.*}
    if [ "$ramdisk_major" -ge 15 ]; then
        serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/mnt1/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    else
        serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    fi
    if [ ! -e userdata/activation_records/$serial_number ]; then
        echo_error "Activation files not found"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    if [ ! -s userdata/activation_records/$serial_number/*_record.plist ]; then
        echo_error "activation_record.plist not found"
    else
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/*_record.plist root@127.0.0.1:/mnt2/tmp
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cd /mnt2/containers/Data/System/*/Library/internal; mkdir -p ../activation_records"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/*_record.plist /mnt2/containers/Data/System/*/Library/activation_records"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 666 /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:nobody /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
    fi
    if [ ! -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ]; then
        echo_error "com.apple.commcenter.device_specific_nobackup.plist not found"
    else
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist root@127.0.0.1:/mnt2/tmp
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
    fi
    if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
        echo_error "IC-Info.sisv not found"
    else
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/IC-Info.sisv root@127.0.0.1:/mnt2/tmp
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/tmp/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Media/Downloads; mv -vf /mnt2/mobile/Media/Downloads/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"    # For iOS 18.0+
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    fi
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
        echo_text "Activation files restored to device"
    else
        echo_error "Failed to restore one or more activation files, please check userdata/activation_records/$serial_number folder and these paths on device:"
        echo_code "/mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist (or pod_record.plist)"
        echo_code "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        echo_code "/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    fi
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--backup-activation-hfs' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    if [ ! -s SystemVersion.plist ]; then
        echo_error "Failed to mount filesystems as HFS+, probably iOS 10.3+, run ./sshrd.sh --backup-activation"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_version=$(grep -A1 '<key>ProductVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major=$(echo "$device_version" | cut -d. -f1)
    device_minor=$(echo "$device_version" | cut -d. -f2)
    echo_text "Device Version: "$device_version" ("$device_build_version")"
    rm -f SystemVersion.plist
    if [ "$device_major" -eq 8 ] && [ "$device_minor" -lt 3 ] || [ "$device_major" -eq 7 ]; then
        echo_warn "On 64-bit iOS 7.0-8.2, activation_record.plist cannot be restored through SSH ramdisk, which will cause bootloop. This means only com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv will be restored, and the device will not be able to activate properly. Do not proceed if this is not what you expected"
        pause
    fi
    if [ "$device_major" -eq 10 ] && [ "$device_minor" -lt 3 ]; then
        if [ -s userdata/activation_records/$serial_number/*_record.plist ] || [ -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ] || [ -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_warn "Activation files exist, proceeding will overwrite previous files"; pause
        fi
        mkdir -p userdata/activation_records/$serial_number
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 || true"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no "root@127.0.0.1:/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" userdata/activation_records/$serial_number > /dev/null 2>&1 || true
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist userdata/activation_records/$serial_number || true
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv userdata/activation_records/$serial_number || true
            if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
                echo_error "IC-Info.sisv is currently undownloadable, delete /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv, reboot to lock screen, this will generate a downloadable IC-Info.sisv, boot SSH ramdisk and try again"
            else
                :
            fi
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        if [ -s userdata/activation_records/$serial_number/*_record.plist ] && [ -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ] && [ -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_text "Activation files saved to userdata/activation_records/$serial_number"
        else
            echo_error "Failed to save one or more activation files, if caused by undownloadable IC-Info.sisv, follow the instruction above, otherwise make sure device is activated properly"
        fi
        
        # Obtain previous phone number from com.apple.commcenter.plist, requires plistutil installed on Linux
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/wireless/Library/Preferences/com.apple.commcenter.plist . > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Darwin' ]; then
            /usr/bin/plutil -convert xml1 com.apple.commcenter.plist > /dev/null 2>&1 || true
        else
            plistutil -i com.apple.commcenter.plist -o com.apple.commcenter.plist > /dev/null 2>&1 || true
        fi
        cdma_network_phone_number=$(grep -A1 '<key>CDMANetworkPhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
        network_phone_number=$(grep -A1 '<key>NetworkPhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
        phone_number=$(grep -A1 '<key>PhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
        sim_phone_number=$(grep -A1 '<key>SIMPhoneNumber</key>' com.apple.commcenter.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
        rm -f com.apple.commcenter.plist
        if [ -n "$cdma_network_phone_number" ] || [ -n "$network_phone_number" ] || [ -n "$phone_number" ] || [ -n "$sim_phone_number" ]; then
            echo_text "Possible Phone Number(s): "+$phone_number" "$network_phone_number" "$sim_phone_number" "$cdma_network_phone_number""
        fi
        
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -eq 3 ]; then
        echo_warn "On 9.3.x activation_record.plist won't be recognized, you will need to hacktivate the device later, do not proceed if this is not what you expected"; pause
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        else
            echo_error "Failed to move one or more activation files, make sure device is activated properly"
        fi
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -lt 3 ] || [ "$device_major" -eq 8 ]; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/mad/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/mad/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        else
            echo_error "Failed to move one or more activation files, make sure device is activated properly"
        fi
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    elif [ "$device_major" -eq 7 ]; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/root/Library/Lockdown/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/root/Library/Lockdown/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "IC-Info.sisv does not exist on device"
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        else
            echo_error "Failed to move one or more activation files, make sure device is activated properly"
        fi
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
elif [ "$1" = '--restore-activation-hfs' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    if [ ! -s SystemVersion.plist ]; then
        echo_error "Failed to mount filesystems as HFS+, probably iOS 10.3+, run ./sshrd.sh --restore-activation"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_version=$(grep -A1 '<key>ProductVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major=$(echo "$device_version" | cut -d. -f1)
    device_minor=$(echo "$device_version" | cut -d. -f2)
    echo_text "Device Version: "$device_version" ("$device_build_version")"
    rm -f SystemVersion.plist
    if [ "$device_major" -eq 10 ] && [ "$device_minor" -lt 3 ]; then    # On 10.0-10.2.1, /mnt2 can be properly mounted, no need to import activation files to Media folder
        if [ ! -e userdata/activation_records/$serial_number ]; then
            echo_error "Activation files not found"
            killall iproxy > /dev/null 2>&1 || true
            if [ "$(uname)" = 'Linux' ]; then
                sudo killall usbmuxd > /dev/null 2>&1 || true
            fi
            exit
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 || true"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/plutil -key CacheExtra -key a6vjPkzcRjrsXmniFsm0dg -true /mnt2/mobile/Library/Caches/com.apple.MobileGestalt.plist"    # Automatically hacktivate due to 10.0-10.1.1 not recognizing activation_record.plist
        if [ ! -s userdata/activation_records/$serial_number/*_record.plist ]; then
            echo_error "activation_record.plist not found"
        else
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/*_record.plist root@127.0.0.1:/mnt2/tmp
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cd /mnt2/containers/Data/System/*/Library/internal; mkdir -p ../activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/*_record.plist /mnt2/containers/Data/System/*/Library/activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 666 /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:nobody /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
        fi
        if [ ! -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ]; then
            echo_error "com.apple.commcenter.device_specific_nobackup.plist not found"
        else
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist root@127.0.0.1:/mnt2/tmp
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        fi
        if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_error "IC-Info.sisv not found"
        else
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/IC-Info.sisv root@127.0.0.1:/mnt2/tmp
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "Activation files restored to device"
        else
            echo_error "Failed to restore one or more activation files, please check userdata/activation_records/$serial_number folder and these paths on device:"
            echo_code "/mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist (or pod_record.plist)"
            echo_code "/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            echo_code "/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
# On 9.3.x activation_record.plist won't be recognized, to hacktivate device, add key a6vjPkzcRjrsXmniFsm0dg in CacheExtra item in com.apple.MobileGestalt.plist
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -eq 3 ]; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cd /mnt2/containers/Data/System/*/Library/internal; mkdir -p ../activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/*_record.plist /mnt2/containers/Data/System/*/Library/activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 666 /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:nobody /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
        else
            echo_error "activation_record.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "Activation files restored to device"
        else
            echo_error "Failed to restore one or more activation files, please import activation_record.plist, com.apple.commcenter.device_specific_nobackup.plist, IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        echo_warn "On 9.3.x activation_record.plist won't be recognized, to hacktivate device, add key a6vjPkzcRjrsXmniFsm0dg in CacheExtra item in com.apple.MobileGestalt.plist, you may use xplist to do this. Move the file to /mnt2/mobile/Media instead of directly downloading it"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    elif ([ "$device_major" -eq 8 ] && [ "$device_minor" -ge 3 ]) || ([ "$device_major" -eq 9 ] && [ "$device_minor" -lt 3 ]); then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/mad/activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Library/mad/activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 666 /mnt2/mobile/Library/mad/activation_records/*_record.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:nobody /mnt2/mobile/Library/mad/activation_records/*_record.plist"
        else
            echo_error "activation_record.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/mad/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "Activation files restored to device"
        else
            echo_error "Failed to restore one or more activation files, please import activation_record.plist, com.apple.commcenter.device_specific_nobackup.plist, IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    elif [ "$device_major" -eq 8 ] && [ "$device_minor" -lt 3 ] || [ "$device_major" -eq 7 ]; then
        echo_warn "Restoring activation_record.plist through SSH ramdisk is not supported on 64-bit iOS 7.0-8.2, which will cause bootloop, and DO NOT do this manually! Only com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv will be restored"; pause
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv restored to device"
        else
            echo_error "Failed to restore one or more activation files, please import com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
elif [ "$1" = '--dump-factorydata' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    sleep 2
    
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    
    echo_text "[*] Mounting /dev/disk0s1s5 to /mnt5"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_apfs /dev/disk0s1s5 /mnt5" 2>&1 | true
    
    if ! "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -d /mnt5/FactoryData/System/Library/Caches/com.apple.factorydata"; then
        echo_error "[ERROR] FactoryData path not found on device"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    
    mkdir -p userdata/factorydata_backup/$serial_number
    echo_text "[*] Downloading FactoryData folder to userdata/factorydata_backup/$serial_number/"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -r -P2222 -o StrictHostKeyChecking=no "root@127.0.0.1:/mnt5/FactoryData/System/Library/Caches/com.apple.factorydata" "userdata/factorydata_backup/$serial_number/"
    
    echo_text "[*] FactoryData saved to userdata/factorydata_backup/$serial_number/com.apple.factorydata"
    
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--restore-factorydata-hfs' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    
    SCRIPT_DIR="$PWD"
    
    killall iproxy > /dev/null 2>&1 | true
    
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss"
    
    if [ -e sshramdisk/device_port_44 ]; then
        "$(uname)"/"$(uname -m)"/iproxy 2222 44 > /dev/null 2>&1 &
    else
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    fi
    sleep 3
    
    # Test connection
    if ! "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1 "echo test" 2>/dev/null | grep -q "test"; then
        echo_error "[ERROR] Cannot connect to device. Make sure:"
        echo_error "  1. Device is in SSH Ramdisk mode"
        echo_error "  2. Run ./sshrd.sh boot first"
        echo_error "  3. If still issues, unplug and replug device"
        killall iproxy > /dev/null 2>&1 | true
        exit
    fi
    
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1 "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1 "/sbin/umount /mnt1 2>/dev/null || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1 "/sbin/mount_hfs /dev/disk0s1s1 /mnt1" 2>&1 | grep -v "Could not create property" | grep -v "Resource busy"
    
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -P 2222 $SSH_OPTS root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    if [ ! -s SystemVersion.plist ]; then
        echo_error "[ERROR] Failed to mount filesystems as HFS+, probably iOS 10.3+"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_version=$(grep -A1 '<key>ProductVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major=$(echo "$device_version" | cut -d. -f1)
    device_minor=$(echo "$device_version" | cut -d. -f2)
    echo_text "[*] Device Version: "$device_version" ("$device_build_version")"
    rm -f SystemVersion.plist
    
    FACTORYDATA_BACKUP="userdata/factorydata_backup/$serial_number"
    if [ ! -d "$FACTORYDATA_BACKUP/com.apple.factorydata" ]; then
        FACTORYDATA_BACKUP="factorydata_backup/$serial_number"
    fi
    if [ ! -d "$FACTORYDATA_BACKUP/com.apple.factorydata" ]; then
        echo_error "[ERROR] Backup not found in userdata/factorydata_backup/$serial_number/com.apple.factorydata"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    
    if [ "$device_major" -eq 9 ]; then
        echo_text "[*] Creating archive (excluding FSCl, hop0, NvMR*)"
        cd "$FACTORYDATA_BACKUP"
        tar czf /tmp/factorydata_restore.tar.gz \
            --exclude='FSCl-*' \
            --exclude='hop0-*' \
            --exclude='NvMR-*' \
            com.apple.factorydata 2>/dev/null
        
        echo_text "[*] Transferring to device"
        "$SCRIPT_DIR/$(uname)"/"$(uname -m)"/sshpass -p alpine scp -P 2222 $SSH_OPTS \
            /tmp/factorydata_restore.tar.gz \
            root@127.0.0.1:/mnt1/ 2>/dev/null
        
        echo_text "[*] Extracting to /mnt1/System/Library/Caches/com.apple.factorydata"
        "$SCRIPT_DIR/$(uname)"/"$(uname -m)"/sshpass -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1 \
            "mkdir -p /mnt1/System/Library/Caches/com.apple.factorydata && \
             cd /mnt1/System/Library/Caches/com.apple.factorydata && \
             tar xzf /mnt1/factorydata_restore.tar.gz --strip-components=1 2>/dev/null && \
             rm /mnt1/factorydata_restore.tar.gz && \
             chmod 755 ." 2>/dev/null
        
        rm -f /tmp/factorydata_restore.tar.gz
        cd "$SCRIPT_DIR"
        
        echo_text "[*] FactoryData restored (FSCl/hop0/NvMR preserved)"
        
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    else
        echo_error "[ERROR] --restore-factorydata-hfs only supports iOS 9.x"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
elif [ "$1" = '--jailbreak-kok3shi9' ]; then
    echo_text "[*] Starting kok3shi9 jailbreak for iOS 9.2-9.3.4..."
    
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    sleep 2
    
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1 "/sbin/mount_hfs /dev/disk0s1s1 /mnt1" 2>&1 | grep -v "Could not create property"
    
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' scp -p -P2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    if [ ! -s SystemVersion.plist ]; then
        echo_error "[ERROR] Failed to mount filesystems or read SystemVersion.plist"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_version=$(grep -A1 '<key>ProductVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major=$(echo "$device_version" | cut -d. -f1)
    device_minor=$(echo "$device_version" | cut -d. -f2)
    device_patch=$(echo "$device_version" | cut -d. -f3)
    echo_text "[*] Device Version: "$device_version" ("$device_build_version")"
    rm -f SystemVersion.plist
    
    if [ "$device_major" -ne 9 ] || [ "$device_minor" -lt 2 ] || [ "$device_minor" -gt 3 ] || ([ "$device_minor" -eq 3 ] && [ "$device_patch" -gt 4 ]); then
        echo_error "[ERROR] kok3shi9 jailbreak only supports iOS 9.2, 9.2.1, 9.3, 9.3.1, 9.3.2, 9.3.3, 9.3.4"
        echo_text "[*] Your device is on iOS $device_version"
        read -p "$(echo_text "Press Enter to return...")"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    
    echo_warn "[WARNING] This will install kok3shi9 jailbreak on iOS $device_version"
    read -p "$(echo_text "Continue? (y/n): ")" confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        echo_text "[*] Cancelled"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    
    echo_text "[*] Uploading jailbreak files..."
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' scp -P 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null kok3shi9-jailbreak/freeze.tar.gz root@127.0.0.1:/mnt1/
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' scp -P 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null kok3shi9-jailbreak/kok3shi9.tar root@127.0.0.1:/mnt1/
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' scp -P 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null kok3shi9-jailbreak/launchctl.tar root@127.0.0.1:/mnt1/
    
    echo_text "[*] Extracting jailbreak files..."
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1 "cd /mnt1 && tar -xzvf freeze.tar.gz -C /mnt1"
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1 "cd /mnt1 && tar -xvf kok3shi9.tar -C /mnt1"
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1 "cd /mnt1 && tar -xvf launchctl.tar -C /mnt1"
    
    echo_text "[*] Jailbreak files installed successfully!"
    echo
    read -p "$(echo_text "Reboot device now? (y/n): ")" reboot_confirm
    if [ "$reboot_confirm" != "y" ] && [ "$reboot_confirm" != "Y" ]; then
        echo_text "[*] Skipping reboot. Jailbreak files are installed but not activated."
        echo_text "[*] To complete the jailbreak later, reboot device and run this option again"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    
    echo_text "[*] Sending reboot command..."
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@127.0.0.1 "/sbin/reboot" > /dev/null 2>&1 &
    sleep 2
    echo_text "[*] Reboot command sent, device should restart soon"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    
    echo
    echo_warn "[*] Please wait for the device to reboot completely"
    echo_warn "[*] Make sure the device is at the lock screen or home screen"
    echo
    read -p "$(echo_text "Is the device back at the lock screen/home screen after reboot? (yes/YES): ")" boot_confirm
    if [ "$boot_confirm" != "yes" ] && [ "$boot_confirm" != "YES" ]; then
        echo_text "[*] Please reboot the device manually and run this jailbreak again"
        exit
    fi
    
    echo_text "[*] Connecting to device via USB SSH to complete jailbreak..."
    
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    
    killall iproxy > /dev/null 2>&1 | true
    
    if [ -e sshramdisk/device_port_44 ]; then
        "$(uname)"/"$(uname -m)"/iproxy 2222 44 > /dev/null 2>&1 &
    else
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    fi
    sleep 3
    
    echo_text "[*] Running final jailbreak commands..."
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss root@127.0.0.1 "tar -xvzf /freeze.tar.gz -C / && rm -f /freeze.tar.gz /kok3shi9.tar /launchctl.tar"
    
    echo_text "[*] Jailbreak completed! Cydia should now appear on your device"
    
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
elif [ "$1" = 'openssh' ]; then
    echo_text "[*] Starting USB SSH connection..."
    echo_text "[*] Make sure your device is jailbroken and has OpenSSH installed"
    echo
    
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    
    killall iproxy > /dev/null 2>&1 | true
    
    if [ -e sshramdisk/device_port_44 ]; then
        "$(uname)"/"$(uname -m)"/iproxy 2222 44 -s 127.0.0.1 > /dev/null 2>&1 &
    else
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 -s 127.0.0.1 > /dev/null 2>&1 &
    fi
    sleep 2

    # Same as Legacy-iOS-Kit: use the mobile user on iOS 15+, root otherwise
    SSH_USER="root"
    IDEVICEINFO_BIN=""
    if command -v ideviceinfo > /dev/null 2>&1; then
        IDEVICEINFO_BIN="$(command -v ideviceinfo)"
    elif [ -x "./Darwin/$(uname -m)/ideviceinfo" ]; then
        IDEVICEINFO_BIN="./Darwin/$(uname -m)/ideviceinfo"
    fi
    if [ -n "$IDEVICEINFO_BIN" ]; then
        DEVICE_VERS="$($IDEVICEINFO_BIN -s -k ProductVersion 2>/dev/null | tr -d '[:space:]')"
        DEVICE_MAJOR="$(echo "$DEVICE_VERS" | cut -d. -f1)"
        if [ -n "$DEVICE_MAJOR" ] && [ "$DEVICE_MAJOR" -ge 15 ] 2>/dev/null; then
            SSH_USER="mobile"
            echo_text "[*] iOS 15+ device, connecting with the mobile user"
        fi
    fi
    
    echo_text "[*] SSH connection ready!"
    echo_text "[*] Host: 127.0.0.1, Port: 2222, User: $SSH_USER"
    echo_text "[*] Default password is alpine"
    echo
    read -p "$(echo_text "Use default password 'alpine'? (y/n): ")" use_default
    if [ "$use_default" = "y" ] || [ "$use_default" = "Y" ] || [ -z "$use_default" ]; then
        SSH_PASS="alpine"
        echo_text "[*] Using default password: alpine"
    else
        read -s -p "$(echo_text "Enter SSH password: ")" SSH_PASS
        echo
        if [ -z "$SSH_PASS" ]; then
            SSH_PASS="alpine"
            echo_text "[*] No password entered, using the default password: alpine"
        fi
    fi

    # Same as Legacy-iOS-Kit: use ssh_config to support ssh-rsa keys on older devices
    cat > ssh_config <<'EOF'
Host *
    AddKeysToAgent yes
    IdentitiesOnly yes
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    HostKeyAlgorithms +ssh-rsa
EOF
    if [ "$(ssh -V 2>&1 | grep -c 'SSH_8.8')" = "1" ] || [ "$(ssh -V 2>&1 | grep -c 'SSH_8.9')" = "1" ] || [ "$(ssh -V 2>&1 | grep -c 'SSH_9.')" = "1" ] || [ "$(ssh -V 2>&1 | grep -c 'SSH_1')" = "1" ]; then
        echo "    PubkeyAcceptedAlgorithms +ssh-rsa" >> ssh_config
    fi
    
    echo
    "$(uname)"/"$(uname -m)"/sshpass -p "$SSH_PASS" ssh -F ./ssh_config -p 2222 "$SSH_USER"@127.0.0.1
    
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = 'hacktivate' ]; then
    echo_text "[*] Starting hacktivation for iOS 9.3.x..."
    echo_text "[*] Make sure your device is jailbroken and has OpenSSH installed"
    echo
    
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    
    killall iproxy > /dev/null 2>&1 | true
    
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss"
    
    if [ -e sshramdisk/device_port_44 ]; then
        "$(uname)"/"$(uname -m)"/iproxy 2222 44 > /dev/null 2>&1 &
    else
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    fi
    sleep 2
    
    read -p "$(echo_text "Use default password 'alpine'? (y/n): ")" use_default
    if [ "$use_default" = "y" ] || [ "$use_default" = "Y" ]; then
        SSH_PASS="alpine"
        echo_text "[*] Using default password: alpine"
    else
        read -s -p "$(echo_text "Enter SSH password: ")" SSH_PASS
        echo
    fi
    
    SSH_CMD="$(uname)/"$(uname -m)"/sshpass -p \"$SSH_PASS\" ssh -p 2222 $SSH_OPTS root@127.0.0.1"
    SCP_CMD="$(uname)/"$(uname -m)"/sshpass -p \"$SSH_PASS\" scp -P 2222 $SSH_OPTS"
    
    echo_text "[*] Reading com.apple.MobileGestalt.plist..."
    eval $SSH_CMD "cat /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist" > /tmp/MobileGestalt.plist 2>/dev/null
    
    if [ ! -s /tmp/MobileGestalt.plist ]; then
        echo_error "[ERROR] Failed to read com.apple.MobileGestalt.plist"
        killall iproxy > /dev/null 2>&1 | true
        exit
    fi
    
    echo_text "[*] Backing up original plist..."
    eval $SSH_CMD "cp /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist.bak"
    
    echo_text "[*] Adding hacktivation key to plist..."
    
    python3 << 'EOF'
import plistlib
import sys

plist_path = "/tmp/MobileGestalt.plist"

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

    if [ $? -ne 0 ]; then
        echo_error "[ERROR] Failed to modify plist"
        killall iproxy > /dev/null 2>&1 | true
        exit
    fi
    
    echo_text "[*] Uploading modified plist to device..."
    "$(uname)"/"$(uname -m)"/sshpass -p "$SSH_PASS" scp -P 2222 $SSH_OPTS /tmp/MobileGestalt.plist root@127.0.0.1:/private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist
    
    if [ $? -ne 0 ]; then
        echo_error "[ERROR] Failed to upload plist"
        killall iproxy > /dev/null 2>&1 | true
        exit
    fi
    
    echo_text "[*] Setting permissions..."
    eval $SSH_CMD "chown mobile:mobile /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"
    eval $SSH_CMD "chmod 644 /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"
    
    echo_text "[*] Verifying key was added..."
    eval $SSH_CMD "grep -a 'a6vjPkzcRjrsXmniFsm0dg' /private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"
    
    echo_text "[*] Hacktivation completed!"
    echo_warn "[*] Reboot the device for changes to take effect"
    
    read -p "$(echo_text "Reboot device now? (y/n): ")" reboot_confirm
    if [ "$reboot_confirm" = "y" ] || [ "$reboot_confirm" = "Y" ]; then
        echo_text "[*] Rebooting device..."
        eval $SSH_CMD "/sbin/reboot" > /dev/null 2>&1 &
        sleep 2
        echo_text "[*] Reboot command sent"
    else
        echo_text "[*] Please reboot manually later"
    fi
    
    rm -f /tmp/MobileGestalt.plist
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit

elif [ "$1" = '--inject-openssh' ]; then
    echo_text "[*] Preparing OpenSSH injection..."
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    killall iproxy > /dev/null 2>&1 || true
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    iproxy_pid=$!
    sleep 2
    SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o HostKeyAlgorithms=+ssh-rsa,ssh-dss -o PubkeyAcceptedKeyTypes=+ssh-rsa,ssh-dss"
    SSH="$(uname)/$(uname -m)/sshpass -p alpine ssh -p 2222 $SSH_OPTS root@127.0.0.1"
    SCP="$(uname)/$(uname -m)/sshpass -p alpine scp -P 2222 $SSH_OPTS"
    echo_text "[*] Mounting /dev/disk0s1s1 at /mnt1..."
    $SSH "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property' || true"
    if ! $SSH "test -e /mnt1/.cydia_no_stash"; then
        echo_error "[ERROR] /mnt1/.cydia_no_stash not found. Please jailbreak the device first."
        kill "$iproxy_pid" > /dev/null 2>&1 || true
        exit 1
    fi
    if [ ! -f "openssh.tar" ]; then
        echo_error "[ERROR] openssh.tar is missing from the SSHRD_Script_501 directory."
        kill "$iproxy_pid" > /dev/null 2>&1 || true
        exit 1
    fi
    echo_text "[*] Uploading OpenSSH package..."
    $SCP openssh.tar root@127.0.0.1:/mnt1/openssh.tar
    $SSH "tar -xvf /mnt1/openssh.tar -C /mnt1 && rm -f /mnt1/openssh.tar"
    echo_text "[*] OpenSSH injection completed."
    kill "$iproxy_pid" > /dev/null 2>&1 || true
    exit
elif [ "$1" = '--dump-nand' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    mkdir -p userdata/disk
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ -s userdata/disk/disk0_$serial_number.gz ]; then
        echo_error "File exists, please rename or remove userdata/disk/disk0_$serial_number.gz first"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    echo_text "Dumping /dev/disk0, this will take a long time"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "dd if=/dev/disk0 bs=64k | gzip -1 -" | dd of=userdata/disk/disk0_$serial_number.gz bs=64k
    echo_text "/dev/disk0 dumped as userdata/disk/disk0_$serial_number.gz"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--restore-nand' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -s userdata/disk/disk0_$serial_number.gz ]; then
        echo_error "userdata/disk/disk0_$serial_number.gz not found"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    echo_text "Restoring /dev/disk0, this will take a long time"
    dd if=userdata/disk/disk0_$serial_number.gz bs=64k | "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "gzip -d | dd of=/dev/disk0 bs=64k"
    echo_text "userdata/disk/disk0_$serial_number.gz restored to device"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--dump-disk0s1s1' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    mkdir -p userdata/disk
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ -s userdata/disk/disk0s1s1_$serial_number.gz ]; then
        echo_error "File exists, please rename or remove userdata/disk/disk0s1s1_$serial_number.gz first"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    echo_text "Dumping /dev/disk0s1s1, this will take several minutes"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt1 > /dev/null 2>&1 || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "dd if=/dev/disk0s1s1 bs=64k | gzip -1 -" | dd of=userdata/disk/disk0s1s1_$serial_number.gz bs=64k
    echo_text "/dev/disk0s1s1 dumped as userdata/disk/disk0s1s1_$serial_number.gz"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--restore-disk0s1s1' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -s userdata/disk/disk0s1s1_$serial_number.gz ]; then
        echo_error "userdata/disk/disk0s1s1_$serial_number.gz not found"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    echo_text "Restoring /dev/disk0s1s1, this will take several minutes"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt1 > /dev/null 2>&1 || true"
    dd if=userdata/disk/disk0s1s1_$serial_number.gz bs=64k | "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "gzip -d | dd of=/dev/disk0s1s1 bs=64k"
    echo_text "userdata/disk/disk0s1s1_$serial_number.gz restored to device"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--dump-disk0s1s2' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    mkdir -p userdata/disk
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ -s userdata/disk/disk0s1s2_$serial_number.gz ]; then
        echo_error "File exists, please rename or remove userdata/disk/disk0s1s2_$serial_number.gz first"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    echo_text "Dumping /dev/disk0s1s2, this will take a long time"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt2 > /dev/null 2>&1 || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "dd if=/dev/disk0s1s2 bs=64k | gzip -1 -" | dd of=userdata/disk/disk0s1s2_$serial_number.gz bs=64k
    echo_text "/dev/disk0s1s2 dumped as userdata/disk/disk0s1s2_$serial_number.gz"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--restore-disk0s1s2' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -s userdata/disk/disk0s1s2_$serial_number.gz ]; then
        echo_error "userdata/disk/disk0s1s2_$serial_number.gz not found"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    echo_text "Restoring /dev/disk0s1s2, this will take a long time"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt2 > /dev/null 2>&1 || true"
    dd if=userdata/disk/disk0s1s2_$serial_number.gz bs=64k | "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "gzip -d | dd of=/dev/disk0s1s2 bs=64k"
    echo_text "userdata/disk/disk0s1s2_$serial_number.gz restored to device"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--brute-force' ]; then
    echo_warn "Only compatible with iOS 7-8"; pause
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    device_build_version=$(grep -A1 '<key>ProductBuildVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_version=$(grep -A1 '<key>ProductVersion</key>' SystemVersion.plist | grep '<string>' | sed -E 's/.*<string>([^<]+)<\/string>.*/\1/')
    device_major=$(echo "$device_version" | cut -d. -f1)
    echo_text "Device Version: "$device_version" ("$device_build_version")"
    rm -f SystemVersion.plist
    if [ "$device_major" -eq 7 ] || [ "$device_major" -eq 8 ]; then
        :
    else
        echo_error "Incompatible version, unlimited passcode attempts is not supported"
        killall iproxy > /dev/null 2>&1 || true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 || true
        fi
        exit
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cp -vf /com.apple.springboard.plist /mnt1"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Library/Preferences/com.apple.springboard.plist /mnt2/mobile/Library/Preferences/com.apple.springboard.plist.bak"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "ln -vs /com.apple.springboard.plist /mnt2/mobile/Library/Preferences/com.apple.springboard.plist"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "rm -rf /mnt2/mobile/Library/SpringBoard/LockoutStateJournal.plist"
    echo_text "Now the device should get unlimited passcode attempts"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--install-trollstore' ]; then
    echo_warn "Only compatible with iOS 14.0-16.6.1, 16.7 (20H18), 17.0"; pause
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    if ! "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -e /mnt2/tmp"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/mount_filesystems || true"
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/trollstoreinstaller Tips"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$1" = '--exit-recovery' ]; then
    check=$("$(uname)"/"$(uname -m)"/irecovery -q | grep CPID | sed 's/CPID: //')
    replace=$("$(uname)"/"$(uname -m)"/irecovery -q | grep MODEL | sed 's/MODEL: //')
    deviceid=$("$(uname)"/"$(uname -m)"/irecovery -q | grep PRODUCT | sed 's/PRODUCT: //')
    ecid=$(printf "%d" "$("$(uname)"/"$(uname -m)"/irecovery -q | grep ECID | sed 's/ECID: //')")
    echo_text "CPID: "$check"   MODEL: "$replace"   PRODUCT: "$deviceid"   ECID: "$ecid""
    "$(uname)"/"$(uname -m)"/irecovery -n
    exit
elif [ "$1" = 'reset' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 || true
        sudo killall usbmuxd > /dev/null 2>&1 || true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/nvram oblit-inprogress=5"
    echo_text "Device should show a progress bar and erase all data after rebooting"
    echo_text "If running this command by mistake, SSH into device, run /usr/sbin/nvram -c"
    killall iproxy > /dev/null 2>&1 || true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 || true
    fi
    exit
elif [ "$(uname)" = 'Darwin' ]; then
    if ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: DFU' > /dev/null 2>&1); then
        echo_text "Waiting for device in DFU mode"
    fi
    
    while ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: DFU' > /dev/null 2>&1); do
        sleep 1
    done
else
    if ! (lsusb 2> /dev/null | grep ' Apple, Inc. Mobile Device (DFU Mode)' >> /dev/null); then
        echo_text "Waiting for device in DFU mode"
    fi
    
    while ! (lsusb 2> /dev/null | grep ' Apple, Inc. Mobile Device (DFU Mode)' >> /dev/null); do
        sleep 1
    done
fi

check=$("$(uname)"/"$(uname -m)"/irecovery -q | grep CPID | sed 's/CPID: //')
replace=$("$(uname)"/"$(uname -m)"/irecovery -q | grep MODEL | sed 's/MODEL: //')
deviceid=$("$(uname)"/"$(uname -m)"/irecovery -q | grep PRODUCT | sed 's/PRODUCT: //')
ecid=$(printf "%d" "$("$(uname)"/"$(uname -m)"/irecovery -q | grep ECID | sed 's/ECID: //')")
echo_text "CPID: "$check"   MODEL: "$replace"   PRODUCT: "$deviceid"   ECID: "$ecid""

if [ "$1" = 'boot' ]; then
    if [ ! -e sshramdisk/iBSS.img4 ] || [ ! -e sshramdisk/iBEC.img4 ] || [ ! -e sshramdisk/kernelcache.img4 ] || [ ! -e sshramdisk/devicetree.img4 ] || [ ! -e sshramdisk/ramdisk.img4 ] || [ ! -e sshramdisk/version.txt ]; then
        echo_error "Please create an SSH ramdisk first!"
        exit
    fi
    if [ ! -e sshramdisk/"$replace" ]; then
        echo_error "Ramdisk model does not match device model, please re-create ramdisk!"
        exit
    fi
    major=$(cat sshramdisk/version.txt | awk -F. '{print $1}')
    minor=$(cat sshramdisk/version.txt | awk -F. '{print $2}')
    major=${major:-0}
    minor=${minor:-0}
    echo_text "Ramdisk Version: "$(cat sshramdisk/version.txt)""
    
    if [ "$check" = '0x8960' ] && [ "$(uname)" = 'Linux' ]; then
        device_pwnd="$("$(uname)"/"$(uname -m)"/irecovery -q | grep "PWND" | cut -c 7-)"
        if [ -z "$device_pwnd" ]; then
            echo_warn "Linux and A7 device detected, please use ipwnder_lite to enter pwnDFU mode first, you may continue booting, but pwnDFU process will likely fail"; pause
            echo_text "gaster pwn"
            "$(uname)"/"$(uname -m)"/gaster pwn
        else
            echo_text "Pwned: "$device_pwnd""
        fi
    else
        echo_text "gaster pwn"
        "$(uname)"/"$(uname -m)"/gaster pwn
    fi
    echo_text "gaster reset"
    "$(uname)"/"$(uname -m)"/gaster reset
    echo_text "irecovery -f iBSS.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/iBSS.img4
    sleep 5
    echo_text "irecovery -f iBEC.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/iBEC.img4
    if [ "$check" = '0x8010' ] || [ "$check" = '0x8015' ] || [ "$check" = '0x8011' ] || [ "$check" = '0x8012' ]; then
        echo_text "irecovery -c go"
        "$(uname)"/"$(uname -m)"/irecovery -c go
    fi
    sleep 5
    if ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: Recovery' > /dev/null 2>&1); then
        echo_error "Unable to find device in recovery mode, unplug and replug device now"
    fi
    while ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: Recovery' > /dev/null 2>&1); do
        sleep 1
    done
    if [ -s sshramdisk/logo.img4 ]; then
        echo_text "irecovery -f logo.img4"
        "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/logo.img4
        echo_text "irecovery -c 'setpicture 0x1'"
        "$(uname)"/"$(uname -m)"/irecovery -c "setpicture 0x1"
    fi
    echo_text "irecovery -f ramdisk.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/ramdisk.img4
    echo_text "irecovery -c ramdisk"
    "$(uname)"/"$(uname -m)"/irecovery -c ramdisk
    if [ "$major" -ge 16 ]; then
        echo_text "irecovery -f sep-firmware.img4"
        "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/sep-firmware.img4
        echo_text "irecovery -c rsepfirmware"
        "$(uname)"/"$(uname -m)"/irecovery -c rsepfirmware
    fi
    echo_text "irecovery -f devicetree.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/devicetree.img4
    echo_text "irecovery -c devicetree"
    "$(uname)"/"$(uname -m)"/irecovery -c devicetree
    if [ "$major" -ge 12 ]; then
        echo_text "irecovery -f trustcache.img4"
        "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/trustcache.img4
        echo_text "irecovery -c firmware"
        "$(uname)"/"$(uname -m)"/irecovery -c firmware
    fi
    echo_text "irecovery -f kernelcache.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/kernelcache.img4
    echo_text "irecovery -c bootx"
    "$(uname)"/"$(uname -m)"/irecovery -c bootx

    echo_text "Device should now show text on screen, run ./sshrd.sh ssh to SSH into device"
    exit
fi

if ([ "$deviceid" = 'iPad7,11' ] || [ "$deviceid" = 'iPad7,12' ]) && [ "$major" -ge 18 ]; then
    echo_warn "Unable to patch 18.x iBSS and iBEC with current iBoot64Patcher, will create 17.0 ramdisk"; pause
    ipswurl=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'17.0'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)
elif ([ "$deviceid" = 'iPad6,3' ] || [ "$deviceid" = 'iPad6,4' ] || [ "$deviceid" = 'iPad6,7' ] || [ "$deviceid" = 'iPad6,8' ] || [ "$deviceid" = 'iPad6,11' ] || [ "$deviceid" = 'iPad6,12' ]) && [ "$major" -eq 16 ]; then
    echo_warn "Unable to patch A9(X) 16.x iBSS and iBEC with current iBoot64Patcher, will create 16.4 ramdisk with pre-made iBSS.img4 and iBEC.img4"; pause
    ipswurl=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'16.4'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)
else
    ipswurl=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'$1'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)
fi

if [ "$check" = '0x8960' ] && [ "$(uname)" = 'Linux' ]; then
    if [ -z "$("$(uname)"/"$(uname -m)"/irecovery -q | grep "PWND" | cut -c 7-)" ]; then
        echo_warn "Linux and A7 device detected, please use ipwnder_lite to enter pwnDFU mode first, otherwise boot process will likely fail"; pause
    else
    :
    fi
else
    "$(uname)"/"$(uname -m)"/gaster pwn
fi
rm -rf sshramdisk work 12rd; mkdir work sshramdisk
"$(uname)"/"$(uname -m)"/img4tool -e -s other/shsh/"${check}".shsh -m work/IM4M
"$(uname)"/"$(uname -m)"/img4 -i other/bootlogo.im4p -o sshramdisk/logo.img4 -M work/IM4M -A -T rlgo
echo $1 > sshramdisk/version.txt
touch sshramdisk/"$replace"
cd work

../"$(uname)"/"$(uname -m)"/pzb -g BuildManifest.plist "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"

if [ "$major" -ge 16 ]; then
    ../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/sep-firmware[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
fi

if [ "$(uname)" = 'Darwin' ]; then
    if [ "$major" -lt 12 ]; then
    :
    else
    ../"$(uname)"/"$(uname -m)"/pzb -g Firmware/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)".trustcache "$ipswurl"
    fi
else
    if [ "$major" -lt 12 ]; then
    :
    else
    ../"$(uname)"/"$(uname -m)"/pzb -g Firmware/"$(../"$(uname)"/"$(uname -m)"/PlistBuddy BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')".trustcache "$ipswurl"
    fi
fi

../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"

if [ "$(uname)" = 'Darwin' ]; then
    ../"$(uname)"/"$(uname -m)"/pzb -g "$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" "$ipswurl"
else
    ../"$(uname)"/"$(uname -m)"/pzb -g "$(../"$(uname)"/"$(uname -m)"/PlistBuddy BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')" "$ipswurl"
fi
cd ..

# Use local ivkey file as a workaround for A7 pwndfu issue on Linux, avoiding `gaster decrypt` command
devicetree_ivkey="$(sed -n "s/^"${replace}"_"${version}"_DeviceTree=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
ibec_ivkey="$(sed -n "s/^"${replace}"_"${version}"_iBEC=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
ibss_ivkey="$(sed -n "s/^"${replace}"_"${version}"_iBSS=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
kernelcache_ivkey="$(sed -n "s/^"${replace}"_"${version}"_Kernelcache=\"\([^\"]*\)\"$/\1/p" other/ivkey)"
restoreramdisk_ivkey="$(sed -n "s/^"${replace}"_"${version}"_RestoreRamdisk=\"\([^\"]*\)\"$/\1/p" other/ivkey)"

if [ "$check" = '0x8960' ]; then
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBSS.dec -k "$ibss_ivkey"
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBEC.dec -k "$ibec_ivkey"
else
    "$(uname)"/"$(uname -m)"/gaster decrypt work/"$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" work/iBSS.dec
    "$(uname)"/"$(uname -m)"/gaster decrypt work/"$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" work/iBEC.dec
fi
if ([ "$major" -eq 10 ] && [ "$minor" -lt 3 ] || [ "$major" -lt 10 ]) || ([ "$major" -le 12 ] && ([ "$deviceid" = 'iPad6,3' ] || [ "$deviceid" = 'iPad6,4' ] || [ "$deviceid" = 'iPad6,7' ] || [ "$deviceid" = 'iPad6,8' ] || [ "$deviceid" = 'iPad6,11' ] || [ "$deviceid" = 'iPad6,12' ])); then
    "$(uname)"/"$(uname -m)"/kairos work/iBSS.dec work/iBSS.patched
    "$(uname)"/"$(uname -m)"/img4 -i work/iBSS.patched -o sshramdisk/iBSS.img4 -M work/IM4M -A -T ibss
    "$(uname)"/"$(uname -m)"/kairos work/iBEC.dec work/iBEC.patched -b "rd=md0 debug=0x2014e -v wdt=-1 `if [ -z "$2" ]; then :; else echo "$2=$3"; fi` `if [ "$check" = '0x8960' ] || [ "$check" = '0x7000' ] || [ "$check" = '0x7001' ]; then echo "nand-enable-reformat=1 -restore"; fi` `if [ "$major" -lt 10 ]; then echo "amfi=0xff cs_enforcement_disable=1"; fi`" -n
    "$(uname)"/"$(uname -m)"/img4 -i work/iBEC.patched -o sshramdisk/iBEC.img4 -M work/IM4M -A -T ibec
elif ([ "$deviceid" = 'iPad6,3' ] || [ "$deviceid" = 'iPad6,4' ] || [ "$deviceid" = 'iPad6,7' ] || [ "$deviceid" = 'iPad6,8' ] || [ "$deviceid" = 'iPad6,11' ] || [ "$deviceid" = 'iPad6,12' ]) && [ "$major" -eq 16 ]; then
    cp -v other/16.4/"$replace"_16.4_iBSS.img4 sshramdisk/iBSS.img4
    cp -v other/16.4/"$replace"_16.4_iBEC.img4 sshramdisk/iBEC.img4
else
    "$(uname)"/"$(uname -m)"/iBoot64Patcher work/iBSS.dec work/iBSS.patched
    "$(uname)"/"$(uname -m)"/img4 -i work/iBSS.patched -o sshramdisk/iBSS.img4 -M work/IM4M -A -T ibss
    "$(uname)"/"$(uname -m)"/iBoot64Patcher work/iBEC.dec work/iBEC.patched -b "rd=md0 debug=0x2014e -v wdt=-1 `if [ -z "$2" ]; then :; else echo "$2=$3"; fi` `if [ "$check" = '0x8960' ] || [ "$check" = '0x7000' ] || [ "$check" = '0x7001' ]; then echo "nand-enable-reformat=1 -restore"; fi`" -n
    "$(uname)"/"$(uname -m)"/img4 -i work/iBEC.patched -o sshramdisk/iBEC.img4 -M work/IM4M -A -T ibec
fi   

if [ "$major" -lt 10 ]; then
    if [ "$check" = '0x8960' ]; then
        :
    else
        kbag=$("$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" -b | head -n 1)
        iv=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ',' -f 1 | cut -d ' ' -f 2)
        key=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ' ' -f 4)
        kernelcache_ivkey="$iv$key"
    fi
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" -o work/kernelcache.im4p -k "$kernelcache_ivkey" -D
    "$(uname)"/"$(uname -m)"/img4 -i work/kernelcache.im4p -o sshramdisk/kernelcache.img4 -M work/IM4M -T rkrn
else
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" -o work/kcache.raw
    "$(uname)"/"$(uname -m)"/KPlooshFinder work/kcache.raw work/kcache.patched
    "$(uname)"/"$(uname -m)"/kerneldiff work/kcache.raw work/kcache.patched work/kc.bpatch
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" -o sshramdisk/kernelcache.img4 -M work/IM4M -T rkrn -P work/kc.bpatch `if [ "$(uname)" = 'Linux' ]; then echo "-J"; fi`
fi 

if [ "$major" -eq 10 ] && [ "$minor" -lt 3 ]; then
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' | cut -d\> -f2 | cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]all_flash[.].*[.]production[/]//')" -o sshramdisk/devicetree.img4 -M work/IM4M -T rdtr
elif [ "$major" -lt 10 ]; then
    if [ "$check" = '0x8960' ]; then
        :
    else
        kbag=$("$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' | cut -d\> -f2 | cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]all_flash[.].*[.]production[/]//')" -b | head -n 1)
        iv=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ',' -f 1 | cut -d ' ' -f 2)
        key=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ' ' -f 4)
        devicetree_ivkey="$iv$key"
    fi
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' | cut -d\> -f2 | cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]all_flash[.].*[.]production[/]//')" -o work/dtree.raw -k "$devicetree_ivkey"
    "$(uname)"/"$(uname -m)"/img4 -i work/dtree.raw -o sshramdisk/devicetree.img4 -A -M work/IM4M -T rdtr
else
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]//')" -o sshramdisk/devicetree.img4 -M work/IM4M -T rdtr
fi   

if [ "$major" -ge 16 ]; then
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/sep-firmware[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]//')" -o sshramdisk/sep-firmware.img4 -M work/IM4M -T rsep
fi

if [ "$(uname)" = 'Darwin' ]; then
    if [ "$major" -ge 12 ]; then
        "$(uname)"/"$(uname -m)"/img4 -i work/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)".trustcache -o sshramdisk/trustcache.img4 -M work/IM4M -T rtsc
    fi
    if [ "$major" -lt 10 ]; then
        if [ "$check" = '0x8960' ]; then
            :
        else
            kbag=$("$(uname)"/"$(uname -m)"/img4 -i work/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" -b | head -n 1)
            iv=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ',' -f 1 | cut -d ' ' -f 2)
            key=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ' ' -f 4)
            restoreramdisk_ivkey="$iv$key"
        fi
        "$(uname)"/"$(uname -m)"/img4 -i work/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" -o work/ramdisk.dmg -k "$restoreramdisk_ivkey"
    else
        "$(uname)"/"$(uname -m)"/img4 -i work/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" -o work/ramdisk.dmg
    fi
else
    if [ "$major" -ge 12 ]; then
        "$(uname)"/"$(uname -m)"/img4 -i work/"$("$(uname)"/"$(uname -m)"/PlistBuddy work/BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')".trustcache -o sshramdisk/trustcache.img4 -M work/IM4M -T rtsc
    fi
    if [ "$major" -lt 10 ]; then
        if [ "$check" = '0x8960' ]; then
            :
        else
            kbag=$("$(uname)"/"$(uname -m)"/img4 -i work/"$("$(uname)"/"$(uname -m)"/PlistBuddy work/BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')" -b | head -n 1)
            iv=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ',' -f 1 | cut -d ' ' -f 2)
            key=$("$(uname)"/"$(uname -m)"/gaster decrypt_kbag "$kbag" | tail -n 1 | cut -d ' ' -f 4)
            restoreramdisk_ivkey="$iv$key"
        fi
        "$(uname)"/"$(uname -m)"/img4 -i work/"$("$(uname)"/"$(uname -m)"/PlistBuddy work/BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')" -o work/ramdisk.dmg -k "$restoreramdisk_ivkey"
    else
        "$(uname)"/"$(uname -m)"/img4 -i work/"$("$(uname)"/"$(uname -m)"/PlistBuddy work/BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')" -o work/ramdisk.dmg
    fi
fi

if [ "$(uname)" = 'Darwin' ]; then
    if [ "$major" -eq 16 ] && [ "$minor" -ge 1 ] || [ "$major" -gt 16 ]; then
    :
    elif [ "$major" -eq 11 ] && [ "$minor" -lt 3 ] || [ "$major" -eq 10 ] || [ "$major" -eq 9 ]; then
        hdiutil resize -size 110MB work/ramdisk.dmg
    elif [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
        hdiutil resize -size 50MB work/ramdisk.dmg
    else
        hdiutil resize -size 210MB work/ramdisk.dmg
    fi
    hdiutil attach -mountpoint /tmp/SSHRD work/ramdisk.dmg -owners off
    
    if [ "$major" -eq 16 ] && [ "$minor" -ge 1 ] || [ "$major" -gt 16 ]; then
        hdiutil create -size 210m -imagekey diskimage-class=CRawDiskImage -format UDZO -fs HFS+ -layout NONE -srcfolder /tmp/SSHRD -copyuid root work/ramdisk1.dmg
        hdiutil detach -force /tmp/SSHRD
        hdiutil attach -mountpoint /tmp/SSHRD work/ramdisk1.dmg -owners off
    else
    :
    fi
    
    if [ "$replace" = 'j42dap' ]; then
        "$(uname)"/"$(uname -m)"/gtar -x --no-overwrite-dir -f sshtars/atvssh.tar.gz -C /tmp/SSHRD/
    elif [ "$check" = '0x8012' ]; then
        "$(uname)"/"$(uname -m)"/gtar -x --no-overwrite-dir -f sshtars/t2ssh.tar.gz -C /tmp/SSHRD/
        echo_warn "T2 MIGHT HANG AND DO NOTHING WHEN BOOTING THE RAMDISK!"
    else
        if [ "$major" -lt 12 ]; then
            mkdir 12rd
            ipswurl12=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'12.0'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)
            cd 12rd
            ../"$(uname)"/"$(uname -m)"/pzb -g BuildManifest.plist "$ipswurl12"
            ../"$(uname)"/"$(uname -m)"/pzb -g "$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" "$ipswurl12"
            ../"$(uname)"/"$(uname -m)"/img4 -i "$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" -o ramdisk.dmg
            hdiutil attach -mountpoint /tmp/12rd ramdisk.dmg -owners off
            cp /tmp/12rd/usr/lib/libiconv.2.dylib /tmp/12rd/usr/lib/libcharset.1.dylib /tmp/SSHRD/usr/lib/
            hdiutil detach -force /tmp/12rd
            cd ..
            rm -rf 12rd
        else
        :
        fi
        if [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
            "$(uname)"/"$(uname -m)"/gtar -x --no-overwrite-dir -f sshtars/iram.tar.gz -C /tmp/SSHRD/
            touch sshramdisk/device_port_44
        else
            "$(uname)"/"$(uname -m)"/gtar -x --no-overwrite-dir -f sshtars/ssh.tar.gz -C /tmp/SSHRD/
        fi
        tar -xvf other/sbplist.tar -C /tmp/SSHRD/
    fi
    hdiutil detach -force /tmp/SSHRD
    if [ "$major" -eq 16 ] && [ "$minor" -ge 1 ] || [ "$major" -gt 16 ]; then
        hdiutil resize -sectors min work/ramdisk1.dmg
    else
        hdiutil resize -sectors min work/ramdisk.dmg
    fi
else
    if [ "$major" -eq 16 ] && [ "$minor" -ge 1 ] || [ "$major" -gt 16 ]; then
        echo_error "Creating 16.1+ ramdisk is only supported on macOS, this is due to ramdisks switching to APFS over HFS+, and another dmg library has to be used"
        exit
    elif [ "$major" -eq 11 ] && [ "$minor" -lt 3 ] || [ "$major" -eq 10 ] || [ "$major" -eq 9 ]; then
        "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg grow 110000000
    elif [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
        "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg grow 50000000
    else
        "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg grow 210000000
    fi

    if [ "$replace" = 'j42dap' ]; then
        "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg untar sshtars/atvssh.tar
    elif [ "$check" = '0x8012' ]; then
        "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg untar sshtars/t2ssh.tar
        echo_warn "T2 MIGHT HANG AND DO NOTHING WHEN BOOTING THE RAMDISK!"
    else
        if [ "$major" -lt 12 ]; then
            mkdir 12rd
            ipswurl12=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'12.0'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)
            cd 12rd
            ../"$(uname)"/"$(uname -m)"/pzb -g BuildManifest.plist "$ipswurl12"
            ../"$(uname)"/"$(uname -m)"/pzb -g "$(../"$(uname)"/"$(uname -m)"/PlistBuddy BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')" "$ipswurl12"
            ../"$(uname)"/"$(uname -m)"/img4 -i "$(../"$(uname)"/"$(uname -m)"/PlistBuddy BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')" -o ramdisk.dmg
            ../"$(uname)"/"$(uname -m)"/hfsplus ramdisk.dmg extract usr/lib/libcharset.1.dylib libcharset.1.dylib
            ../"$(uname)"/"$(uname -m)"/hfsplus ramdisk.dmg extract usr/lib/libiconv.2.dylib libiconv.2.dylib
            ../"$(uname)"/"$(uname -m)"/hfsplus ../work/ramdisk.dmg add libiconv.2.dylib usr/lib/libiconv.2.dylib
            ../"$(uname)"/"$(uname -m)"/hfsplus ../work/ramdisk.dmg add libcharset.1.dylib usr/lib/libcharset.1.dylib
            cd ..
            rm -rf 12rd
        else
        :
        fi
        if [ "$major" -eq 7 ] || [ "$major" -eq 8 ]; then
            "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg untar sshtars/iram.tar
            touch sshramdisk/device_port_44
        else
            "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg untar sshtars/ssh.tar
        fi
        "$(uname)"/"$(uname -m)"/hfsplus work/ramdisk.dmg untar other/sbplist.tar
    fi
fi
if [ "$(uname)" = 'Darwin' ]; then
    if [ "$major" -eq 16 ] && [ "$minor" -ge 1 ] || [ "$major" -gt 16 ]; then
        "$(uname)"/"$(uname -m)"/img4 -i work/ramdisk1.dmg -o sshramdisk/ramdisk.img4 -M work/IM4M -A -T rdsk
    else
        "$(uname)"/"$(uname -m)"/img4 -i work/ramdisk.dmg -o sshramdisk/ramdisk.img4 -M work/IM4M -A -T rdsk
    fi
else
    "$(uname)"/"$(uname -m)"/img4 -i work/ramdisk.dmg -o sshramdisk/ramdisk.img4 -M work/IM4M -A -T rdsk
fi
rm -rf work 12rd
echo_text "Finished! Please use ./sshrd.sh boot to boot your device"
