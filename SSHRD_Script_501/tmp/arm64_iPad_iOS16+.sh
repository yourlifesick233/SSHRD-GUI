cd "$(dirname "$0")"/..
rm -rf sshramdisk
read -p "$(echo 'CPID (e.g.0x8001): ')" check
read -p "$(echo 'model (e.g.j127ap): ')" replace
read -p "$(echo 'product (e.g.iPad6,3): ')" deviceid
read -p "$(echo 'ramdisk version: ')" ramdisk_version
ipswurl=$(curl -sL "https://api.ipsw.me/v4/device/$deviceid?type=ipsw" | "$(uname)"/"$(uname -m)"/jq '.firmwares | .[] | select(.version=="'$ramdisk_version'")' | "$(uname)"/"$(uname -m)"/jq -s '.[0] | .url' --raw-output)
mkdir -p work sshramdisk
"$(uname)"/"$(uname -m)"/img4tool -e -s other/shsh/"${check}".shsh -m work/IM4M
echo "$ramdisk_version" > sshramdisk/version.txt
touch sshramdisk/"$replace"
cd work
../"$(uname)"/"$(uname -m)"/pzb -g BuildManifest.plist "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/sep-firmware[.]/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
if [ "$(uname)" = 'Darwin' ]; then
    ../"$(uname)"/"$(uname -m)"/pzb -g Firmware/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)".trustcache "$ipswurl"
else
    ../"$(uname)"/"$(uname -m)"/pzb -g Firmware/"$(../"$(uname)"/"$(uname -m)"/PlistBuddy BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')".trustcache "$ipswurl"
fi
../"$(uname)"/"$(uname -m)"/pzb -g "$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" "$ipswurl"
if [ "$(uname)" = 'Darwin' ]; then
    ../"$(uname)"/"$(uname -m)"/pzb -g "$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" "$ipswurl"
fi
cd ..

if [ "$(echo "$ramdisk_version" | cut -d. -f1)" -ge 18 ]; then
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBSS.dec
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBEC.dec
else
    read -p "$(echo 'iBSS ivkey: ')" ibss_ivkey
    read -p "$(echo 'iBEC ivkey: ')" ibec_ivkey
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBSS[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBSS.dec -k "$ibss_ivkey"
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/iBEC[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]dfu[/]//')" -o work/iBEC.dec -k "$ibec_ivkey"
fi
"$(uname)"/"$(uname -m)"/iBoot64Patcher work/iBSS.dec work/iBSS.patched
"$(uname)"/"$(uname -m)"/img4 -i work/iBSS.patched -o sshramdisk/iBSS.img4 -M work/IM4M -A -T ibss
"$(uname)"/"$(uname -m)"/iBoot64Patcher work/iBEC.dec work/iBEC.patched -b "rd=md0 debug=0x2014e -v wdt=-1" -n
"$(uname)"/"$(uname -m)"/img4 -i work/iBEC.patched -o sshramdisk/iBEC.img4 -M work/IM4M -A -T ibec

"$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" -o work/kcache.raw
"$(uname)"/"$(uname -m)"/KPlooshFinder work/kcache.raw work/kcache.patched
"$(uname)"/"$(uname -m)"/kerneldiff work/kcache.raw work/kcache.patched work/kc.bpatch
"$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/kernelcache.release/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1)" -o sshramdisk/kernelcache.img4 -M work/IM4M -T rkrn -P work/kc.bpatch `if [ "$(uname)" = 'Linux' ]; then echo "-J"; fi`

"$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/DeviceTree[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]//')" -o sshramdisk/devicetree.img4 -M work/IM4M -T rdtr

"$(uname)"/"$(uname -m)"/img4 -i work/"$(awk "/""${replace}""/{x=1}x&&/sep-firmware[.]/{print;exit}" work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | sed 's/Firmware[/]all_flash[/]//')" -o sshramdisk/sep-firmware.img4 -M work/IM4M -T rsep

if [ "$(uname)" = 'Darwin' ]; then
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)".trustcache -o sshramdisk/trustcache.img4 -M work/IM4M -T rtsc
else
    "$(uname)"/"$(uname -m)"/img4 -i work/"$("$(uname)"/"$(uname -m)"/PlistBuddy work/BuildManifest.plist -c "Print BuildIdentities:0:Manifest:RestoreRamDisk:Info:Path" | sed 's/"//g')".trustcache -o sshramdisk/trustcache.img4 -M work/IM4M -T rtsc
fi

if [ "$(uname)" = 'Darwin' ]; then
    "$(uname)"/"$(uname -m)"/img4 -i work/"$(/usr/bin/plutil -extract "BuildIdentities".0."Manifest"."RestoreRamDisk"."Info"."Path" xml1 -o - work/BuildManifest.plist | grep '<string>' |cut -d\> -f2 |cut -d\< -f1 | head -1)" -o work/ramdisk.dmg
    hdiutil attach -mountpoint /tmp/SSHRD work/ramdisk.dmg -owners off
    hdiutil create -size 210m -imagekey diskimage-class=CRawDiskImage -format UDZO -fs HFS+ -layout NONE -srcfolder /tmp/SSHRD -copyuid root work/ramdisk1.dmg
    hdiutil detach -force /tmp/SSHRD
    hdiutil attach -mountpoint /tmp/SSHRD work/ramdisk1.dmg -owners off
    "$(uname)"/"$(uname -m)"/gtar -x --no-overwrite-dir -f sshtars/ssh.tar.gz -C /tmp/SSHRD/
    hdiutil detach -force /tmp/SSHRD
    hdiutil resize -sectors min work/ramdisk1.dmg
    "$(uname)"/"$(uname -m)"/img4 -i work/ramdisk1.dmg -o ~/Desktop/ramdisk.img4 -M work/IM4M -A -T rdsk
fi
rm -rf work
