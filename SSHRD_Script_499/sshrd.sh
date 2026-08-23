#!/usr/bin/env sh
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
    echo "${color_B}${1}${color_N}"
}

echo_text() {
    echo "${color_G}${1}${color_N}"
}

echo_warn() {
    echo "${color_Y}${1}${color_N}"
}

echo_error() {
    echo "${color_R}${1}${color_N}"
}

ERR_HANDLER () {
    [ $? -eq 0 ] && exit
    echo_error "[ERROR] An error occurred"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
}

trap ERR_HANDLER EXIT

if [ -z "$1" ]; then
    echo_text "[*] Basic usage:"
    echo_code "    ./sshrd.sh <ramdisk version>"
    echo_code "    ./sshrd.sh boot"
    echo_code "    ./sshrd.sh ssh"
    echo_text "[*] See README.md for more information"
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
    echo_text "[*] Removed temporary files"
    exit
elif [ "$1" = 'dump-blobs' ]; then
    mkdir -p userdata/shsh2
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    version=$("$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -o StrictHostKeyChecking=no -p2222 root@127.0.0.1 "sw_vers -productVersion")
    version=${version%%.*}
    if [ "$version" -ge 16 ]; then
        device=rdisk2
        echo_text "[*] If your device is on 16.0+, it is recommended to use Legacy iOS Kit to dump fully useful blobs, go here for more details: https://github.com/LukeZGD/Legacy-iOS-Kit/wiki/Saving-onboard-SHSH-blobs-of-current-iOS-version"; sleep 3
    else
        device=rdisk1
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -o StrictHostKeyChecking=no -p2222 root@127.0.0.1 "cat /dev/$device" | dd of=dump.raw bs=256 count=$((0x4000))
    "$(uname)"/"$(uname -m)"/img4tool --convert -s userdata/shsh2/"$(date '+%Y-%m-%d_%H-%M-%S')".shsh2 dump.raw
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    rm -f dump.raw
    echo_text "[*] Onboard blobs dumped as userdata/shsh2/"$(date '+%Y-%m-%d_%H-%M-%S')".shsh2"
    exit
elif [ "$1" = 'reboot' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -o StrictHostKeyChecking=no -p2222 root@127.0.0.1 "/sbin/reboot"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    echo_text "[*] Device should now reboot"
    exit
elif [ "$1" = 'ssh' ]; then
    echo_text "[*] For accessing device with FileZilla, note the following:"
    echo_code "    Host: sftp://127.0.0.1   User: root   Password: alpine   Port: 2222"
    echo_text "[*] Mount filesystems (make sure ramdisk version is correct):"
    echo_code "10.3 and above: /usr/bin/mount_filesystems"
    echo_code "10.0-10.2.1: mount_hfs /dev/disk0s1s1 /mnt1 && /usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 && mount_hfs /dev/disk0s1s2 /mnt2"
    echo_code "7.0-9.3.5: mount_hfs /dev/disk0s1s1 /mnt1 && mount_hfs /dev/disk0s1s2 /mnt2"
    echo_text "[*] Rename system snapshot (when first time modifying /mnt1 on 11.3+):"
    echo_code '    /usr/bin/snaputil -n "$(/usr/bin/snaputil -l /mnt1)" orig-fs /mnt1'
    echo_text "[*] Erase device without updating (9.0+):"
    echo_code "    /usr/sbin/nvram oblit-inprogress=5"
    echo_text "[*] Reboot:"
    echo_code "    /sbin/reboot"
    echo_text "[*] Remove Setup.app (up to 13.2.3 or 12.4.4; on 10.0+ the device must be erased afterwards, on 11.3+ also rename system snapshot):"
    echo_code "    rm -rf /mnt1/Applications/Setup.app"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    if [ -e sshramdisk/device_port_44 ]; then
        echo_text "[*] If stuck here, unplug and replug device, run ./sshrd.sh ssh again"
        "$(uname)"/"$(uname -m)"/iproxy 2222 44 > /dev/null 2>&1 &
    else
        "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p 'alpine' ssh -o StrictHostKeyChecking=no -p2222 root@127.0.0.1 || true
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--backup-activation' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    mkdir -p userdata/activation_records/$serial_number
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/mount_filesystems || true"
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no "root@127.0.0.1:/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" userdata/activation_records/$serial_number > /dev/null 2>&1 || true    # Generally activation_record.plist, sometimes pod_record.plist
    else
        echo_error "[ERROR] activation_record.plist does not exist on device"
    fi
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist userdata/activation_records/$serial_number || true
    else
        echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
    fi
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv userdata/activation_records/$serial_number || true
        if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_error "[ERROR] IC-Info.sisv is currently undownloadable, delete /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv, reboot to lock screen, this will generate a downloadable IC-Info.sisv, boot SSH ramdisk and try again"
        else
            :
        fi
    else
        echo_error "[ERROR] IC-Info.sisv does not exist on device"
    fi
    if [ -s userdata/activation_records/$serial_number/*_record.plist ] && [ -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ] && [ -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
        echo_text "[*] Activation files saved to userdata/activation_records/$serial_number"
    else
        echo_error "[ERROR] Failed to save one or more activation files, if caused by undownloadable IC-Info.sisv, follow the instruction above, otherwise make sure device is activated properly"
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
        echo_text "[*] Possible Phone Number(s): "+$phone_number" "$network_phone_number" "$sim_phone_number" "$cdma_network_phone_number""
    fi
    
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--restore-activation' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -e userdata/activation_records/$serial_number ]; then
        echo_error "[ERROR] Activation files not found"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/mount_filesystems || true"
    if [ ! -s userdata/activation_records/$serial_number/*_record.plist ]; then
        echo_error "[ERROR] activation_record.plist not found"
    else
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/*_record.plist root@127.0.0.1:/mnt2/tmp
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cd /mnt2/containers/Data/System/*/Library/internal; mkdir -p ../activation_records"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/*_record.plist /mnt2/containers/Data/System/*/Library/activation_records"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 666 /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:nobody /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
    fi
    if [ ! -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ]; then
        echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist not found"
    else
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist root@127.0.0.1:/mnt2/tmp
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
    fi
    if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
        echo_error "[ERROR] IC-Info.sisv not found"
    else
        "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/IC-Info.sisv root@127.0.0.1:/mnt2/tmp
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    fi
    if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
        echo_text "[*] Activation files restored to device"
    else
        echo_error "[ERROR] Failed to restore one or more activation files, please check userdata/activation_records/$serial_number folder and these paths on device:"
        echo_code "    /mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist (or pod_record.plist)"
        echo_code "    /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        echo_code "    /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
    fi
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--backup-activation-hfs' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    if [ ! -s SystemVersion.plist ]; then
        echo_error "[ERROR] Failed to mount filesystems as HFS+, probably iOS 10.3+, run ./sshrd.sh --backup-activation"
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
    if [ "$device_major" -eq 8 ] && [ "$device_minor" -lt 3 ] || [ "$device_major" -eq 7 ]; then
        echo_warn "[WARNING] On 64-bit iOS 7.0-8.2, activation_record.plist cannot be restored through SSH ramdisk, which will cause bootloop. This means only com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv will be restored, and the device will not be able to activate properly. If this is not what you expected, press Ctrl+C to cancel now"
        countdown=9
        i=$countdown
        while [ $i -ge 0 ]
        do
            echo -n "$i "; sleep 1; i=$((i-1))
        done
    fi
    if [ "$device_major" -eq 10 ] && [ "$device_minor" -lt 3 ]; then
        mkdir -p userdata/activation_records/$serial_number
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 || true"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no "root@127.0.0.1:/mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" userdata/activation_records/$serial_number > /dev/null 2>&1 || true
        else
            echo_error "[ERROR] activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist userdata/activation_records/$serial_number || true
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv userdata/activation_records/$serial_number || true
            if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
                echo_error "[ERROR] IC-Info.sisv is currently undownloadable, delete /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv, reboot to lock screen, this will generate a downloadable IC-Info.sisv, boot SSH ramdisk and try again"
            else
                :
            fi
        else
            echo_error "[ERROR] IC-Info.sisv does not exist on device"
        fi
        if [ -s userdata/activation_records/$serial_number/*_record.plist ] && [ -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ] && [ -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_text "[*] Activation files saved to userdata/activation_records/$serial_number"
        else
            echo_error "[ERROR] Failed to save one or more activation files, if caused by undownloadable IC-Info.sisv, follow the instruction above, otherwise make sure device is activated properly"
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
            echo_text "[*] Possible Phone Number(s): "+$phone_number" "$network_phone_number" "$sim_phone_number" "$cdma_network_phone_number""
        fi
        
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -eq 3 ]; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] IC-Info.sisv does not exist on device"
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "[*] Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        else
            echo_error "[ERROR] Failed to move one or more activation files, make sure device is activated properly"
        fi
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    elif [ "$device_major" -eq 9 ] && [ "$device_minor" -lt 3 ] || [ "$device_major" -eq 8 ]; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/mad/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/mad/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] IC-Info.sisv does not exist on device"
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "[*] Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        else
            echo_error "[ERROR] Failed to move one or more activation files, make sure device is activated properly"
        fi
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    elif [ "$device_major" -eq 7 ]; then
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/root/Library/Lockdown/activation_records/*_record.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/root/Library/Lockdown/activation_records/*_record.plist /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] activation_record.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist does not exist on device"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -v /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv /mnt2/mobile/Media || true"
        else
            echo_error "[ERROR] IC-Info.sisv does not exist on device"
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 777 /mnt2/mobile/Media/*_record.plist /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/mobile/Media/IC-Info.sisv || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            echo_text "[*] Activation files moved to /private/var/mobile/Media on device, and can be accessed at normal mode using iDescriptor"
        else
            echo_error "[ERROR] Failed to move one or more activation files, make sure device is activated properly"
        fi
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
elif [ "$1" = '--restore-activation-hfs' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s1 /mnt1 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no root@127.0.0.1:/mnt1/System/Library/CoreServices/SystemVersion.plist . || true
    if [ ! -s SystemVersion.plist ]; then
        echo_error "[ERROR] Failed to mount filesystems as HFS+, probably iOS 10.3+, run ./sshrd.sh --restore-activation"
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
    if [ "$device_major" -eq 10 ] && [ "$device_minor" -lt 3 ]; then    # On 10.0-10.2.1, /mnt2 can be properly mounted, no need to import activation files to Media folder
        if [ ! -e userdata/activation_records/$serial_number ]; then
            echo_error "[ERROR] Activation files not found"
            killall iproxy > /dev/null 2>&1 | true
            if [ "$(uname)" = 'Linux' ]; then
                sudo killall usbmuxd > /dev/null 2>&1 | true
            fi
            exit
        fi
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/libexec/seputil --load /mnt1/usr/standalone/firmware/sep-firmware.img4 || true"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/plutil -key CacheExtra -key a6vjPkzcRjrsXmniFsm0dg -true /mnt2/mobile/Library/Caches/com.apple.MobileGestalt.plist"    # Automatically hacktivate due to 10.0-10.1.1 not recognizing activation_record.plist
        if [ ! -s userdata/activation_records/$serial_number/*_record.plist ]; then
            echo_error "[ERROR] activation_record.plist not found"
        else
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/*_record.plist root@127.0.0.1:/mnt2/tmp
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cd /mnt2/containers/Data/System/*/Library/internal; mkdir -p ../activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/*_record.plist /mnt2/containers/Data/System/*/Library/activation_records"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 666 /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:nobody /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist"
        fi
        if [ ! -s userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist ]; then
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist not found"
        else
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/com.apple.commcenter.device_specific_nobackup.plist root@127.0.0.1:/mnt2/tmp
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        fi
        if [ ! -s userdata/activation_records/$serial_number/IC-Info.sisv ]; then
            echo_error "[ERROR] IC-Info.sisv not found"
        else
            "$(uname)"/"$(uname -m)"/sshpass -p alpine scp -p -P2222 -o StrictHostKeyChecking=no userdata/activation_records/$serial_number/IC-Info.sisv root@127.0.0.1:/mnt2/tmp
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/tmp/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "[*] Activation files restored to device"
        else
            echo_error "[ERROR] Failed to restore one or more activation files, please check userdata/activation_records/$serial_number folder and these paths on device:"
            echo_code "    /mnt2/containers/Data/System/*/Library/activation_records/activation_record.plist (or pod_record.plist)"
            echo_code "    /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            echo_code "    /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        fi
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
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
            echo_error "[ERROR] activation_record.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "[ERROR] IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/containers/Data/System/*/Library/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "[*] Activation files restored to device"
        else
            echo_error "[ERROR] Failed to restore one or more activation files, please import activation_record.plist, com.apple.commcenter.device_specific_nobackup.plist, IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        echo_warn "[WARNING] On 9.3.x activation_record.plist won't be recognized, to hacktivate device, add key a6vjPkzcRjrsXmniFsm0dg in CacheExtra item in com.apple.MobileGestalt.plist, you may use xplist to do this"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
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
            echo_error "[ERROR] activation_record.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "[ERROR] IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/mad/activation_records/*_record.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "[*] Activation files restored to device"
        else
            echo_error "[ERROR] Failed to restore one or more activation files, please import activation_record.plist, com.apple.commcenter.device_specific_nobackup.plist, IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    elif [ "$device_major" -eq 8 ] && [ "$device_minor" -lt 3 ] || [ "$device_major" -eq 7 ]; then
        echo_warn "[WARNING] Restoring activation_record.plist through SSH ramdisk is not supported on 64-bit iOS 7.0-8.2, which will cause bootloop, and DO NOT do this manually! Only com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv will be restored"; sleep 5
        "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/mount_hfs /dev/disk0s1s2 /mnt2 2>&1 | grep -v 'Could not create property for re-key environment check' || true"
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/com.apple.commcenter.device_specific_nobackup.plist /mnt2/wireless/Library/Preferences"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 600 /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown _wireless:_wireless /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist"
        else
            echo_error "[ERROR] com.apple.commcenter.device_specific_nobackup.plist is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Media/IC-Info.sisv"; then
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mkdir -p /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Media/IC-Info.sisv /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "chmod 664 /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
            "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/chown mobile:mobile /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"
        else
            echo_error "[ERROR] IC-Info.sisv is not found in /mnt2/mobile/Media"
        fi
        if "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/wireless/Library/Preferences/com.apple.commcenter.device_specific_nobackup.plist" && "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "test -f /mnt2/mobile/Library/FairPlay/iTunes_Control/iTunes/IC-Info.sisv"; then
            echo_text "[*] com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv restored to device"
        else
            echo_error "[ERROR] Failed to restore one or more activation files, please import com.apple.commcenter.device_specific_nobackup.plist and IC-Info.sisv to /private/var/mobile/Media at normal mode"
        fi
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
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
elif [ "$1" = 'hacktivate8' ]; then
    echo_error "[ERROR] hacktivate8 has been removed"
    exit 1

    # Jailbreak-free pseudo-activation (iOS 8.0 ~ 10.3.4)
    # How: drop downloads.28.sqlitedb into AFC Downloads/ -> itunesstored sandbox escape ->
    #      the system writes the MobileGestalt cache (with a6vjPkzcRjrsXmniFsm0dg=true) -> ShouldHactivate
    # Prereq: device unactivated, booted normally (at the activation screen), USB connected, same Wi-Fi as host

    H8_HTTP_PID=""
    H8_HTTP_KIND=""
    H8_TOKEN=""
    H8_TMP_DIR=""
    H8_CLEANED=0

    h8_cleanup() {
        [ "$H8_CLEANED" = "1" ] && return
        H8_CLEANED=1
        if [ -n "$H8_HTTP_PID" ]; then
            if [ "$H8_HTTP_KIND" = "nc" ] && command -v pkill > /dev/null 2>&1; then
                pkill -TERM -P "$H8_HTTP_PID" > /dev/null 2>&1 || true
            fi
            kill "$H8_HTTP_PID" > /dev/null 2>&1
            wait "$H8_HTTP_PID" > /dev/null 2>&1 || true
        fi
        if [ -n "$H8_TMP_DIR" ] && [ -d "$H8_TMP_DIR" ]; then
            cp "$H8_TMP_DIR/http.log" /tmp/h8_http_last.log > /dev/null 2>&1 || true
            rm -rf "$H8_TMP_DIR"
        fi
    }
    trap 'h8_cleanup' 0
    trap 'exit 130' HUP INT TERM

    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi

    # Prefer bundled tools (Darwin/<arch>), fall back to system PATH
    h8_find_tool() {
        if [ -x "Darwin/$(uname -m)/$1" ]; then
            echo "Darwin/$(uname -m)/$1"
            return
        fi
        command -v "$1" 2>/dev/null || true
    }

    IDEVIDEOINFO=$(h8_find_tool ideviceinfo)
    AFCCLIENT=$(h8_find_tool afcclient)
    IDEVICEDIAG=$(h8_find_tool idevicediagnostics)
    SQLITE3=$(command -v sqlite3 || echo /usr/bin/sqlite3)
    H8_PYTHON=$(command -v python3 || true)

    # afcclient uses getopt_long which permutes arguments on macOS, breaking
    # subcommand flags like put -f / rm -rf. POSIXLY_CORRECT disables that.
    h8_afc() {
        POSIXLY_CORRECT=1 "$AFCCLIENT" "$@"
    }

    h8_plist_value() {
        h8_plist_path=$1
        h8_key_path=$2
        if [ -n "$H8_PYTHON" ]; then
            "$H8_PYTHON" - "$h8_plist_path" "$h8_key_path" <<'PY'
import plistlib
import sys

with open(sys.argv[1], "rb") as stream:
    value = plistlib.load(stream)
for component in sys.argv[2].split("."):
    value = value[component]
if isinstance(value, bool):
    print("true" if value else "false")
else:
    print(value)
PY
            return
        fi
        if command -v plutil > /dev/null 2>&1; then
            plutil -extract "$h8_key_path" raw -o - "$h8_plist_path" 2>/dev/null
            return
        fi
        return 1
    }

    for h8_tool in "$IDEVIDEOINFO" "$AFCCLIENT" "$IDEVICEDIAG" "$SQLITE3"; do
        if [ -z "$h8_tool" ] || [ ! -x "$h8_tool" ]; then
            echo_error "[ERROR] Missing required tool: $h8_tool"
            echo_error "[ERROR] Make sure the bundled tools under Darwin/$(uname -m) are complete, or install libimobiledevice and sqlite3"
            exit
        fi
    done

    if [ ! -f hacktiv8/payload.sql ] || [ ! -d hacktiv8/plists ]; then
        echo_error "[ERROR] Missing hacktiv8 payload assets (hacktiv8/payload.sql + hacktiv8/plists)"
        exit
    fi

    echo_text "[*] hacktivate8: Jailbreak-free pseudo-activation (iOS 8.0 ~ 10.3.4)"
    echo_warn "[*] Make sure the device is unactivated at the activation screen, connected via USB, and on the same Wi-Fi as this computer"

    echo_text "[*] Reading device info..."
    H8_DEV_INFO=$($IDEVIDEOINFO -s 2>/dev/null | tr -d '\r')
    if [ -z "$H8_DEV_INFO" ]; then
        echo_error "[ERROR] Failed to read device info. Make sure the device is connected and in normal mode (not recovery/DFU)"
        exit
    fi

    h8_info() {
        echo "$H8_DEV_INFO" | awk -F': ' -v k="$1" '$1==k {gsub(/^ +| +$/, "", $2); print $2; exit}'
    }

    H8_PRODUCT_TYPE=$(h8_info ProductType)
    H8_PRODUCT_VERSION=$(h8_info ProductVersion)
    H8_BUILD_VERSION=$(h8_info BuildVersion)
    H8_UDID=$(h8_info UniqueDeviceID)
    H8_ACT_STATE=$(h8_info ActivationState)
    if [ -z "$H8_ACT_STATE" ]; then
        H8_ACT_STATE=$($IDEVIDEOINFO 2>/dev/null | awk -F': ' '$1=="ActivationState" {gsub(/^ +| +$/, "", $2); print $2; exit}')
    fi

    if [ -z "$H8_PRODUCT_TYPE" ] || [ -z "$H8_PRODUCT_VERSION" ] || [ -z "$H8_BUILD_VERSION" ]; then
        echo_error "[ERROR] Incomplete device info (model/version/build). Please retry"
        exit
    fi
    echo_text "[*] Model: $H8_PRODUCT_TYPE | Version: $H8_PRODUCT_VERSION | Build: $H8_BUILD_VERSION"
    [ -n "$H8_UDID" ] && echo_text "[*] Device identifier read successfully"

    if [ "$H8_ACT_STATE" = 'Activated' ]; then
        echo_warn "[*] Device is already activated, no need for hacktivate8"
        exit
    fi

    # Version gate: iOS 8.0 ~ 10.3.4. Validate before starting any server.
    H8_MAJOR=$(echo "$H8_PRODUCT_VERSION" | cut -d. -f1)
    H8_MINOR=$(echo "$H8_PRODUCT_VERSION" | cut -d. -f2)
    H8_PATCH=$(echo "$H8_PRODUCT_VERSION" | cut -d. -f3)
    [ -z "$H8_MINOR" ] && H8_MINOR=0
    [ -z "$H8_PATCH" ] && H8_PATCH=0
    case "$H8_MAJOR:$H8_MINOR:$H8_PATCH" in
        :*|*::*|*:)
            echo_error "[ERROR] Invalid iOS version returned by the device: $H8_PRODUCT_VERSION"
            exit
            ;;
        *[!0-9:]*|'')
            echo_error "[ERROR] Invalid iOS version returned by the device: $H8_PRODUCT_VERSION"
            exit
            ;;
    esac
    H8_VER_OK=1
    [ "$H8_MAJOR" -lt 8 ] && H8_VER_OK=0
    [ "$H8_MAJOR" -gt 10 ] && H8_VER_OK=0
    { [ "$H8_MAJOR" -eq 10 ] && [ "$H8_MINOR" -gt 3 ]; } && H8_VER_OK=0
    { [ "$H8_MAJOR" -eq 10 ] && [ "$H8_MINOR" -eq 3 ] && [ "$H8_PATCH" -gt 4 ]; } && H8_VER_OK=0
    if [ "$H8_VER_OK" = 0 ]; then
        echo_error "[ERROR] hacktivate8 only supports iOS 8.0 ~ 10.3.4, current: $H8_PRODUCT_VERSION"
        exit
    fi

    H8_PLIST_FILE="hacktiv8/plists/$H8_PRODUCT_TYPE/$H8_BUILD_VERSION/patched.plist"
    if [ ! -f "$H8_PLIST_FILE" ]; then
        echo_error "[ERROR] No patched.plist for this model/build: $H8_PRODUCT_TYPE / $H8_BUILD_VERSION"
        echo_error "[ERROR] Check the supported list under hacktiv8/plists/"
        exit
    fi

    echo_text "[*] Validating patched.plist metadata..."
    H8_PLIST_PRODUCT=$(h8_plist_value "$H8_PLIST_FILE" 'CacheExtra.h9jDsbgj7xIVeIQ8S3/X3Q' 2>/dev/null || true)
    H8_PLIST_BUILD=$(h8_plist_value "$H8_PLIST_FILE" 'CacheExtra.mZfUC7qo4pURNhyMHZ62RQ' 2>/dev/null || true)
    H8_PLIST_CACHE_VERSION=$(h8_plist_value "$H8_PLIST_FILE" 'CacheVersion' 2>/dev/null || true)
    H8_PLIST_ACTIVATION=$(h8_plist_value "$H8_PLIST_FILE" 'CacheExtra.a6vjPkzcRjrsXmniFsm0dg' 2>/dev/null || true)
    if [ "$H8_PLIST_PRODUCT" != "$H8_PRODUCT_TYPE" ] || \
       [ "$H8_PLIST_BUILD" != "$H8_BUILD_VERSION" ] || \
       [ "$H8_PLIST_CACHE_VERSION" != "$H8_BUILD_VERSION" ] || \
       [ "$H8_PLIST_ACTIVATION" != "true" ]; then
        echo_error "[ERROR] Refusing unsafe or mismatched patched.plist"
        echo_error "[ERROR] Expected model/build: $H8_PRODUCT_TYPE / $H8_BUILD_VERSION"
        echo_error "[ERROR] Plist model/build/cache/key: ${H8_PLIST_PRODUCT:-missing} / ${H8_PLIST_BUILD:-missing} / ${H8_PLIST_CACHE_VERSION:-missing} / ${H8_PLIST_ACTIVATION:-missing}"
        exit
    fi
    echo_text "[*] patched.plist metadata verified"

    if [ "$H8_MAJOR" -eq 10 ] && [ "$H8_MINOR" -ge 3 ]; then
        H8_TARGET_PATH="/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist"
    else
        H8_TARGET_PATH="/private/var/mobile/Library/Caches/com.apple.MobileGestalt.plist"
    fi

    H8_LAN_IP=""
    if [ "$(uname)" = 'Darwin' ]; then
        H8_LAN_IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || true)
    else
        H8_LAN_IP=$(hostname -I 2>/dev/null | awk '{print $1}' || true)
    fi
    if [ -z "$H8_LAN_IP" ]; then
        echo_error "[ERROR] Could not get the local LAN IP. Make sure this computer is connected to Wi-Fi"
        exit
    fi

    H8_PORT=8321
    if command -v lsof > /dev/null 2>&1; then
        while lsof -i :$H8_PORT > /dev/null 2>&1; do
            H8_PORT=$((H8_PORT + 1))
        done
    fi

    H8_TMP_DIR=$(mktemp -d /tmp/hacktivate8.XXXXXX) || {
        echo_error "[ERROR] Failed to create a private temporary directory"
        exit
    }
    mkdir -p "$H8_TMP_DIR/serve"
    if command -v uuidgen > /dev/null 2>&1; then
        H8_TOKEN=$(uuidgen | tr -d '-' | tr '[:upper:]' '[:lower:]')
    else
        H8_TOKEN=$(printf '%s:%s:%s' "$$" "$(date +%s)" "$H8_BUILD_VERSION" | cksum | awk '{print $1}')
    fi
    H8_SERVED_FILE="$H8_TMP_DIR/serve/$H8_TOKEN.plist"
    if ! cp "$H8_PLIST_FILE" "$H8_SERVED_FILE"; then
        echo_error "[ERROR] Failed to prepare the local plist"
        exit
    fi

    if [ -n "$H8_PYTHON" ]; then
        "$H8_PYTHON" -m http.server "$H8_PORT" --bind "$H8_LAN_IP" --directory "$H8_TMP_DIR/serve" > "$H8_TMP_DIR/http.log" 2>&1 &
        H8_HTTP_PID=$!
        H8_HTTP_KIND="python"
    elif command -v nc > /dev/null 2>&1; then
        # The nc fallback exposes only this device's selected plist.
        if [ "$(uname)" = 'Darwin' ]; then
            H8_PLIST_SIZE=$(stat -f%z "$H8_SERVED_FILE")
        else
            H8_PLIST_SIZE=$(stat -c%s "$H8_SERVED_FILE")
        fi
        (
            set +e
            while true; do
                {
                    printf 'HTTP/1.1 200 OK\r\nContent-Type: application/xml\r\nContent-Length: %s\r\nConnection: close\r\n\r\n' "$H8_PLIST_SIZE"
                    cat "$H8_SERVED_FILE"
                } | nc -l "$H8_PORT" > /dev/null 2>&1
            done
        ) &
        H8_HTTP_PID=$!
        H8_HTTP_KIND="nc"
    else
        echo_error "[ERROR] python3 or nc is required to start the local HTTP server"
        exit
    fi
    sleep 1
    if ! kill -0 "$H8_HTTP_PID" > /dev/null 2>&1; then
        echo_error "[ERROR] Failed to start the local HTTP server. Check $H8_TMP_DIR/http.log"
        exit
    fi

    H8_BACKEND_URL="http://$H8_LAN_IP:$H8_PORT/$H8_TOKEN.plist"
    echo_text "[*] Local payload URL: $H8_BACKEND_URL (must be reachable from the device)"

    echo_text "[*] Building local payload (downloads.28.sqlitedb)..."
    sed -e "s|BACKEND_URL|$H8_BACKEND_URL|g" -e "s|TARGET_PATH|$H8_TARGET_PATH|g" hacktiv8/payload.sql > "$H8_TMP_DIR/payload.sql"
    if ! "$SQLITE3" "$H8_TMP_DIR/downloads.28.sqlitedb" < "$H8_TMP_DIR/payload.sql" || [ ! -s "$H8_TMP_DIR/downloads.28.sqlitedb" ]; then
        echo_error "[ERROR] Failed to build the payload DB"
        exit
    fi
    echo_text "[*] Payload DB built successfully"
    echo_text "[*] Target write path: $H8_TARGET_PATH"

    read -p "$(echo_text "Is the device ready and on the same Wi-Fi? (y/n): ")" h8_confirm
    if [ "$h8_confirm" != "y" ] && [ "$h8_confirm" != "Y" ]; then
        echo_text "[*] Cancelled"
        exit
    fi

    echo_text "[*] Replacing only Downloads/downloads.28.sqlitedb..."
    h8_afc rm -f "Downloads/downloads.28.sqlitedb" > /dev/null 2>&1 || true
    sleep 1

    echo_text "[*] Pushing payload to the device Downloads/downloads.28.sqlitedb..."
    if ! h8_afc put -f "$H8_TMP_DIR/downloads.28.sqlitedb" "Downloads/downloads.28.sqlitedb"; then
        echo_error "[ERROR] Failed to push the payload. Make sure the device is unactivated and unlocked"
        exit
    fi
    H8_PUSHED=$(h8_afc ls Downloads 2>/dev/null | grep -c 'downloads\.28\.sqlitedb' || true)
    if [ "$H8_PUSHED" -lt 1 ]; then
        echo_error "[ERROR] Payload not found on the device after push. Check the USB connection and try again"
        exit
    fi
    echo_text "[*] Payload verified on device."
    H8_LOCAL_CKSUM=$(cksum "$H8_TMP_DIR/downloads.28.sqlitedb" | awk '{print $1}')

    echo_text "[*] Restarting the device..."
    $IDEVICEDIAG restart > /dev/null 2>&1 || true

    echo_text "[*] Waiting for the device to reconnect..."
    H8_WAITED=0
    until $IDEVIDEOINFO -s > /dev/null 2>&1; do
        sleep 2
        H8_WAITED=$((H8_WAITED + 2))
        if [ $H8_WAITED -ge 180 ]; then
            echo_error "[ERROR] The device did not reconnect in time. Check the device state"
            exit
        fi
    done
    echo_text "[*] Device reconnected. Waiting for the system to process the payload..."
    H8_WIFI=$($IDEVICEDIAG diagnostics WiFi 2>/dev/null || true)
    echo_text "[*] Device Wi-Fi: $(echo "$H8_WIFI" | grep -Eo '"WIFI_IP[^,]*|"SSID[^,]*|IPv4[^,]*|SSID[^,]*' | head -4)"

    H8_DONE=0
    for h8_attempt in 1 2 3 4 5 6; do
        # wait until the device is reachable again before checking
        H8_WAITED2=0
        until $IDEVIDEOINFO -s > /dev/null 2>&1; do
            sleep 5
            H8_WAITED2=$((H8_WAITED2 + 5))
            if [ $H8_WAITED2 -ge 45 ]; then
                echo_warn "[*] Device unavailable (attempt $h8_attempt/6, waited ${H8_WAITED2}s)..."
                break
            fi
        done
        if ! $IDEVIDEOINFO -s > /dev/null 2>&1; then
            continue
        fi
        sleep 10
        H8_RESULT=$($IDEVICEDIAG mobilegestalt ShouldHactivate 2>/dev/null || true)
        echo_text "[*] Checking ShouldHactivate (attempt $h8_attempt/6): $(echo "$H8_RESULT" | head -c 120)"
        if echo "$H8_RESULT" | grep -qE '<key>ShouldHactivate</key><true/>|ShouldHactivate: true'; then
            H8_DONE=1
            break
        fi
    done

    if [ "$H8_DONE" = "1" ]; then
        echo_text "[*] ShouldHactivate is enabled. Removing the injected download queue..."
        h8_afc rm -f "Downloads/downloads.28.sqlitedb" > /dev/null 2>&1 || true
        echo_text "[*] Restarting the device to apply..."
        $IDEVICEDIAG restart > /dev/null 2>&1 || true

        H8_FINAL_WAIT=0
        until $IDEVIDEOINFO -s > /dev/null 2>&1; do
            sleep 3
            H8_FINAL_WAIT=$((H8_FINAL_WAIT + 3))
            [ "$H8_FINAL_WAIT" -ge 120 ] && break
        done
        if $IDEVIDEOINFO -s > /dev/null 2>&1; then
            H8_FINAL_INFO=$($IDEVIDEOINFO -s 2>/dev/null | tr -d '\r')
            H8_FINAL_ACT=$(echo "$H8_FINAL_INFO" | awk -F': ' '$1=="ActivationState" {gsub(/^ +| +$/, "", $2); print $2; exit}')
            H8_FINAL_RESULT=$($IDEVICEDIAG mobilegestalt ShouldHactivate 2>/dev/null || true)
            if [ "$H8_FINAL_ACT" = "Activated" ]; then
                echo_text "[*] hacktivate8 done! ActivationState is Activated"
            elif echo "$H8_FINAL_RESULT" | grep -qE '<key>ShouldHactivate</key><true/>|ShouldHactivate: true'; then
                echo_text "[*] hacktivate8 payload applied and persisted after restart"
                echo_warn "[*] ActivationState is ${H8_FINAL_ACT:-unknown}; this is pseudo-activation, not an Apple activation record"
            else
                echo_warn "[*] The payload was applied, but the final state could not be confirmed after restart"
            fi
        else
            echo_warn "[*] Restart command sent, but the device did not reconnect within 120 seconds"
        fi
        echo_warn "[*] If the activation screen remains, connect to Wi-Fi and wait a moment"
    else
        echo_error "[ERROR] Activation failed. Please check:"
        echo_error "  - Device and computer are on the same Wi-Fi and can reach each other"
        echo_error "  - The firewall allows the local HTTP server ($H8_BACKEND_URL)"
        echo_error "  - Device iOS version is within 8.0 ~ 10.3.4"
        echo_error "  - You can rerun ./sshrd.sh hacktivate8 later to retry"
        if [ -s "$H8_TMP_DIR/http.log" ]; then
            H8_HITS=$(grep -F -c "GET /$H8_TOKEN.plist" "$H8_TMP_DIR/http.log" || true)
            if [ "$H8_HITS" -gt 0 ]; then
                echo_warn "[*] The device DID fetch from your HTTP server ($H8_HITS time(s)) - network is fine, retry after a longer wait or check the system processing"
            else
                echo_warn "[*] The device NEVER fetched from your HTTP server - check Wi-Fi on the device and macOS firewall for python3"
            fi
        elif [ "$H8_HTTP_KIND" = "nc" ]; then
            echo_warn "[*] The nc fallback does not provide a request log; verify Wi-Fi and firewall connectivity"
        else
            echo_warn "[*] No HTTP log captured - check Wi-Fi on the device and macOS firewall for python3"
        fi
        h8_afc get Downloads/downloads.28.sqlitedb "$H8_TMP_DIR/device-downloads.28.sqlitedb" > /dev/null 2>&1 || true
        if [ -s "$H8_TMP_DIR/device-downloads.28.sqlitedb" ]; then
            H8_DEV_CKSUM=$(cksum "$H8_TMP_DIR/device-downloads.28.sqlitedb" | awk '{print $1}')
            if [ "$H8_DEV_CKSUM" = "$H8_LOCAL_CKSUM" ]; then
                echo_warn "[*] Device DB is UNCHANGED after reboot - the system never processed the payload (mechanism not triggered)"
            else
                echo_warn "[*] Device DB was MODIFIED - the system DID process it, so the device likely could not reach your HTTP server (check Wi-Fi/subnet)"
            fi
        else
            echo_warn "[*] Could not read back the device DB"
        fi
        h8_afc rm -f "Downloads/downloads.28.sqlitedb" > /dev/null 2>&1 || true
        exit 1
    fi
    exit
elif [ "$1" = '--dump-nand' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    mkdir -p userdata/disk
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ -s userdata/disk/disk0_$serial_number.gz ]; then
        echo_error "[ERROR] File exists, please rename or remove userdata/disk/disk0_$serial_number.gz first"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    echo_text "[*] Dumping /dev/disk0, this will take a long time"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "dd if=/dev/disk0 bs=64k | gzip -1 -" | dd of=userdata/disk/disk0_$serial_number.gz bs=64k
    echo_text "[*] /dev/disk0 dumped as userdata/disk/disk0_$serial_number.gz"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--restore-nand' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -s userdata/disk/disk0_$serial_number.gz ]; then
        echo_error "[ERROR] userdata/disk/disk0_$serial_number.gz not found"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    echo_text "[*] Restoring /dev/disk0, this will take a long time"
    dd if=userdata/disk/disk0_$serial_number.gz bs=64k | "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "gzip -d | dd of=/dev/disk0 bs=64k"
    echo_text "[*] userdata/disk/disk0_$serial_number.gz restored to device"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--dump-disk0s1s1' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    mkdir -p userdata/disk
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ -s userdata/disk/disk0s1s1_$serial_number.gz ]; then
        echo_error "[ERROR] File exists, please rename or remove userdata/disk/disk0s1s1_$serial_number.gz first"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    echo_text "[*] Dumping /dev/disk0s1s1, this will take several minutes"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt1 > /dev/null 2>&1 || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "dd if=/dev/disk0s1s1 bs=64k | gzip -1 -" | dd of=userdata/disk/disk0s1s1_$serial_number.gz bs=64k
    echo_text "[*] /dev/disk0s1s1 dumped as userdata/disk/disk0s1s1_$serial_number.gz"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--restore-disk0s1s1' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -s userdata/disk/disk0s1s1_$serial_number.gz ]; then
        echo_error "[ERROR] userdata/disk/disk0s1s1_$serial_number.gz not found"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    echo_text "[*] Restoring /dev/disk0s1s1, this will take several minutes"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt1 > /dev/null 2>&1 || true"
    dd if=userdata/disk/disk0s1s1_$serial_number.gz bs=64k | "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "gzip -d | dd of=/dev/disk0s1s1 bs=64k"
    echo_text "[*] userdata/disk/disk0s1s1_$serial_number.gz restored to device"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--dump-disk0s1s2' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    mkdir -p userdata/disk
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ -s userdata/disk/disk0s1s2_$serial_number.gz ]; then
        echo_error "[ERROR] File exists, please rename or remove userdata/disk/disk0s1s2_$serial_number.gz first"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    echo_text "[*] Dumping /dev/disk0s1s2, this will take a long time"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt2 > /dev/null 2>&1 || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "dd if=/dev/disk0s1s2 bs=64k | gzip -1 -" | dd of=userdata/disk/disk0s1s2_$serial_number.gz bs=64k
    echo_text "[*] /dev/disk0s1s2 dumped as userdata/disk/disk0s1s2_$serial_number.gz"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--restore-disk0s1s2' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    serial_number=$("$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/ioreg -l | grep IOPlatformSerialNumber | sed 's/.*IOPlatformSerialNumber\" = \"\(.*\)\"/\1/' | cut -d '\"' -f4")
    if [ ! -s userdata/disk/disk0s1s2_$serial_number.gz ]; then
        echo_error "[ERROR] userdata/disk/disk0s1s2_$serial_number.gz not found"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    echo_text "[*] Restoring /dev/disk0s1s2, this will take a long time"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/sbin/umount /mnt2 > /dev/null 2>&1 || true"
    dd if=userdata/disk/disk0s1s2_$serial_number.gz bs=64k | "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "gzip -d | dd of=/dev/disk0s1s2 bs=64k"
    echo_text "[*] userdata/disk/disk0s1s2_$serial_number.gz restored to device"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--brute-force' ]; then
    echo_warn "[WARNING] Only compatible with iOS 7-8"; sleep 3
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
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
    echo_text "[*] Device Version: "$device_version" ("$device_build_version")"
    rm -f SystemVersion.plist
    if [ "$device_major" -eq 7 ] || [ "$device_major" -eq 8 ]; then
        :
    else
        echo_error "[ERROR] Incompatible version, unlimited passcode attempts is not supported"
        killall iproxy > /dev/null 2>&1 | true
        if [ "$(uname)" = 'Linux' ]; then
            sudo killall usbmuxd > /dev/null 2>&1 | true
        fi
        exit
    fi
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "cp -vf /com.apple.springboard.plist /mnt1"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "mv -vf /mnt2/mobile/Library/Preferences/com.apple.springboard.plist /mnt2/mobile/Library/Preferences/com.apple.springboard.plist.bak"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "ln -vs /com.apple.springboard.plist /mnt2/mobile/Library/Preferences/com.apple.springboard.plist"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "rm -rf /mnt2/mobile/Library/SpringBoard/LockoutStateJournal.plist"
    echo_text "[*] Now the device should get unlimited passcode attempts"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--install-trollstore' ]; then
    echo_warn "[WARNING] Only compatible with iOS 14.0-16.6.1, 16.7 RC, 17.0"; sleep 3
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/mount_filesystems || true"
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/bin/trollstoreinstaller Tips"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$1" = '--exit-recovery' ]; then
    check=$("$(uname)"/"$(uname -m)"/irecovery -q | grep CPID | sed 's/CPID: //')
    replace=$("$(uname)"/"$(uname -m)"/irecovery -q | grep MODEL | sed 's/MODEL: //')
    deviceid=$("$(uname)"/"$(uname -m)"/irecovery -q | grep PRODUCT | sed 's/PRODUCT: //')
    device_serial=$("$(uname)"/"$(uname -m)"/irecovery -q | grep SRNM | sed 's/SRNM: //')
    echo_text "[*] CPID: "$check"    MODEL: "$replace"    PRODUCT: "$deviceid"    SN: "$device_serial""
    "$(uname)"/"$(uname -m)"/irecovery -n
    exit
elif [ "$1" = 'reset' ]; then
    if [ "$(uname)" = 'Linux' ]; then
        sudo systemctl stop usbmuxd > /dev/null 2>&1 | true
        sudo killall usbmuxd > /dev/null 2>&1 | true
        sleep .1
        sudo usbmuxd -pf > /dev/null 2>&1 &
        sleep .1
    fi
    "$(uname)"/"$(uname -m)"/iproxy 2222 22 > /dev/null 2>&1 &
    "$(uname)"/"$(uname -m)"/sshpass -p alpine ssh root@127.0.0.1 -p2222 -o StrictHostKeyChecking=no "/usr/sbin/nvram oblit-inprogress=5"
    echo_text "[*] Device should show a progress bar and erase all data after rebooting"
    echo_text "[*] If running this command by mistake, SSH into device, run /usr/sbin/nvram -c"
    killall iproxy > /dev/null 2>&1 | true
    if [ "$(uname)" = 'Linux' ]; then
        sudo killall usbmuxd > /dev/null 2>&1 | true
    fi
    exit
elif [ "$(uname)" = 'Darwin' ]; then
    if ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: DFU' > /dev/null 2>&1); then
        echo_text "[*] Waiting for device in DFU mode"
    fi
    
    while ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: DFU' > /dev/null 2>&1); do
        sleep 1
    done
else
    if ! (lsusb 2> /dev/null | grep ' Apple, Inc. Mobile Device (DFU Mode)' >> /dev/null); then
        echo_text "[*] Waiting for device in DFU mode"
    fi
    
    while ! (lsusb 2> /dev/null | grep ' Apple, Inc. Mobile Device (DFU Mode)' >> /dev/null); do
        sleep 1
    done
fi

check=$("$(uname)"/"$(uname -m)"/irecovery -q | grep CPID | sed 's/CPID: //')
replace=$("$(uname)"/"$(uname -m)"/irecovery -q | grep MODEL | sed 's/MODEL: //')
deviceid=$("$(uname)"/"$(uname -m)"/irecovery -q | grep PRODUCT | sed 's/PRODUCT: //')
echo_text "[*] CPID: "$check"    MODEL: "$replace"    PRODUCT: "$deviceid""

ipswurl=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'$1'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)

if [ "$1" = 'boot' ]; then
    if [ ! -e sshramdisk/iBSS.img4 ] || [ ! -e sshramdisk/iBEC.img4 ] || [ ! -e sshramdisk/kernelcache.img4 ] || [ ! -e sshramdisk/devicetree.img4 ] || [ ! -e sshramdisk/ramdisk.img4 ] || [ ! -e sshramdisk/version.txt ]; then
        echo_error "[ERROR] Please create an SSH ramdisk first!"
        exit
    fi
    if [ ! -e sshramdisk/"$replace" ]; then
        echo_error "[ERROR] Ramdisk model does not match device model, please re-create ramdisk!"
        exit
    fi
    major=$(cat sshramdisk/version.txt | awk -F. '{print $1}')
    minor=$(cat sshramdisk/version.txt | awk -F. '{print $2}')
    major=${major:-0}
    minor=${minor:-0}
    echo_text "[*] Ramdisk Version: "$(cat sshramdisk/version.txt)""
    
    # iOS 15 ramdisk crashes when running `/usr/sbin/ioreg -l | grep IOPlatformSerialNumber` for unknown reason, which is used to get SN on ramdisk mode
    if [ "$major" -eq 15 ]; then
        echo_warn "[WARNING] iOS 15 ramdisk detected, if it crashes at saving/restoring activation files, use 14.6 ramdisk instead"; sleep 5
    fi
    
    if [ "$check" = '0x8960' ] && [ "$(uname)" = 'Linux' ]; then
        device_pwnd="$("$(uname)"/"$(uname -m)"/irecovery -q | grep "PWND" | cut -c 7-)"
        if [ -z "$device_pwnd" ]; then
            echo_error "[ERROR] Please use ipwnder_lite to enter pwnDFU mode first!"
            exit
        else
            echo_text "[*] Pwned: "$device_pwnd""
        fi
    else
        echo_text "[*] gaster pwn"
        "$(uname)"/"$(uname -m)"/gaster pwn
    fi
    echo_text "[*] gaster reset"
    "$(uname)"/"$(uname -m)"/gaster reset
    echo_text "[*] irecovery -f iBSS.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/iBSS.img4
    sleep 5
    echo_text "[*] irecovery -f iBEC.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/iBEC.img4
    if [ "$check" = '0x8010' ] || [ "$check" = '0x8015' ] || [ "$check" = '0x8011' ] || [ "$check" = '0x8012' ]; then
        echo_text "[*] irecovery -c go"
        "$(uname)"/"$(uname -m)"/irecovery -c go
    fi
    sleep 5
    if ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: Recovery' > /dev/null 2>&1); then
        echo_error "[ERROR] Unable to find device in recovery mode, unplug and replug device now"
    fi
    while ! ("$(uname)"/"$(uname -m)"/irecovery -q | grep 'MODE: Recovery' > /dev/null 2>&1); do
        sleep 1
    done
    echo_text "[*] irecovery -f logo.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/logo.img4
    echo_text "[*] irecovery -c 'setpicture 0x1'"
    "$(uname)"/"$(uname -m)"/irecovery -c "setpicture 0x1"
    echo_text "[*] irecovery -f ramdisk.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/ramdisk.img4
    echo_text "[*] irecovery -c ramdisk"
    "$(uname)"/"$(uname -m)"/irecovery -c ramdisk
    if [ "$major" -ge 16 ]; then
        echo_text "[*] irecovery -f sep-firmware.img4"
        "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/sep-firmware.img4
        echo_text "[*] irecovery -c rsepfirmware"
        "$(uname)"/"$(uname -m)"/irecovery -c rsepfirmware
    fi
    echo_text "[*] irecovery -f devicetree.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/devicetree.img4
    echo_text "[*] irecovery -c devicetree"
    "$(uname)"/"$(uname -m)"/irecovery -c devicetree
    if [ "$major" -ge 12 ]; then
        echo_text "[*] irecovery -f trustcache.img4"
        "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/trustcache.img4
        echo_text "[*] irecovery -c firmware"
        "$(uname)"/"$(uname -m)"/irecovery -c firmware
    fi
    echo_text "[*] irecovery -f kernelcache.img4"
    "$(uname)"/"$(uname -m)"/irecovery -f sshramdisk/kernelcache.img4
    echo_text "[*] irecovery -c bootx"
    "$(uname)"/"$(uname -m)"/irecovery -c bootx

    echo_text "[*] Device should now show text on screen, run ./sshrd.sh ssh to SSH into device"
    exit
fi

if [ "$check" = '0x8960' ] && [ "$(uname)" = 'Linux' ]; then
    echo_warn "[WARNING] Linux and A7 device detected, the device must be placed into pwnDFU using ipwnder_lite, otherwise the boot process will fail"; sleep 5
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

if [ "$major" -ge 18 ]; then    # iBSS and iBEC have been unencrypted since iOS 18
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBSS.dec
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBEC.dec
elif [ "$check" = '0x8960' ]; then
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
        echo_warn "[WARNING] T2 MIGHT HANG AND DO NOTHING WHEN BOOTING THE RAMDISK!"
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
        echo_error "[ERROR] Creating 16.1+ ramdisk is only supported on macOS, this is due to ramdisks switching to APFS over HFS+, and another dmg library has to be used"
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
        echo_warn "[WARNING] T2 MIGHT HANG AND DO NOTHING WHEN BOOTING THE RAMDISK!"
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
echo_text "[*] Finished! Please use ./sshrd.sh boot to boot your device"
