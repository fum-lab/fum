#!/bin/bash
# Явный запуск на рабочем столе. Окна пользователя не закрываем.
set -euo pipefail
case "$#:${1:-}" in
    0:) dock=0 ;;
    1:--dock) dock=1 ;;
    1:--macos-dock) dock=1 ;;
    1:--mobile-dock) dock=1 ;;
    *) exit 64 ;;
esac
activate() {
    if ((!dock)); then timeout 20 open -W "$1"; return; fi
    timeout 20 osascript -l JavaScript -e '
    ObjC.import("ApplicationServices"); ObjC.import("AppKit");
    function attr(el,key) {
        const r=Ref();
        if ($.AXUIElementCopyAttributeValue(el,$(key),r)!==0) return null;
        return ObjC.castRefToObject(r[0]);
    }
    function run(args) {
        if (!$.AXIsProcessTrusted()) throw Error("Нет доступа к Dock");
        const proc=$.NSRunningApplication.runningApplicationsWithBundleIdentifier("com.apple.dock").firstObject;
        const root=$.AXUIElementCreateApplication(proc.processIdentifier);
        const items=attr(attr(root,"AXChildren").firstObject,"AXChildren");
        const matches=[];
        for (let i=0;i<items.count;i++) {
            const el=items.objectAtIndex(i), url=attr(el,"AXURL");
            if (url && ObjC.unwrap(url.path)===args[0]) matches.push(el);
        }
        if (matches.length!==1) throw Error("Нет единственного значка Dock "+args[0]);
        if ($.AXUIElementPerformAction(matches[0],$("AXPress"))!==0) throw Error("Ошибка нажатия Dock");
    }' "$1"
}
cd "$(dirname "$0")/.."
dir=${FUMA_LAUNCHERS_DIR:-"$HOME/Applications/FUMA/Launchers"}
builds="$HOME/Library/Application Support/FUMA/Builds"
launcher=macOS/script/запустить-linux.sh
apps=("$dir/AppleVM/FUMA.macOS.app" "$dir/AppleVM/FUMA.macOS.test.app" "$dir/FUMA.Linux.app")
if [[ ${1:-} == --mobile-dock ]]; then
    apps=("$dir/FUMA.iOS.test.app" "$dir/FUMA.iOS.app" "$dir/FUMA.Android.app")
    source мобильный-пакет.sh.inc
    ios=$(mobile_build iOS)
    android=$(mobile_build Android)
    cmp "$ios/комплект.sha256" "$android/комплект.sha256"
    id=$(xcrun simctl list devices booted -j | jq -er '
        [.devices[] | .[] | select(.name=="FUMA iOS") | .udid] | select(length==1) | .[0]')
    source Android/Листы/эмулятор.sh.inc
    check_avd
    emulator=$(emulator_pid)
    [[ $emulator =~ ^[0-9]+$ ]]
    ready_avd
else
    if [[ ${1:-} == --macos-dock ]]; then
        apps=("${apps[@]:0:2}")
    else
        cmp "$builds/macOS/комплект.sha256" "$builds/Linux/комплект.sha256"
    fi
fi
for app in "${apps[@]}"; do
    codesign --verify --deep --strict "$app"
    if [[ $app == */AppleVM/* ]]; then
        cmp "$builds/macOS/FUMOS.Image" "$app/Contents/Resources/FUMOS.Image"
    fi
done
osascript -l JavaScript -e 'ObjC.import("AppKit");function run(paths) {
    const prefs=$.NSUserDefaults.alloc.initWithSuiteName("com.apple.dock");
    const tiles=ObjC.deepUnwrap(prefs.arrayForKey("persistent-apps"));
    for (const path of paths) {
        const url=ObjC.unwrap($.NSURL.fileURLWithPathIsDirectory(path,true).absoluteString);
        const id=ObjC.unwrap($.NSBundle.bundleWithPath(path).bundleIdentifier);
        const hits=tiles.map(t=>t["tile-data"]).filter(d=>d && d["bundle-identifier"]===id);
        if (hits.length!==1 || hits[0]["file-data"]._CFURLString!==url)
            throw Error("Неоднозначный или устаревший ярлык Dock "+path);
    }
}' "${apps[@]}"
export LC_ALL=en_US.UTF-8
mobile_pid() {
    local profile bundle installed line pid
    if [[ $1 == 2 ]]; then
        [[ $(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier') == "$emulator" ]] || return 1
        local package=org.fum.fumos.sheets
        "${adb[@]}" shell dumpsys activity activities | grep -F 'topResumedActivity=' |
            grep -F "$package/org.fum.fuma.Sheets " >/dev/null || return 1
        installed=$("${adb[@]}" shell pm path "$package" | tr -d '\r' | sed -n '1s/^package://p') || return 1
        [[ -n $installed && $("${adb[@]}" shell sha256sum "$installed" | cut -d' ' -f1) == "$(shasum -a 256 "$android/FUMA.apk" | cut -d' ' -f1)" ]] || return 1
        "${adb[@]}" shell pidof "$package" | tr -d '\r'
        return
    fi
    [[ $(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier') == com.apple.dt.Devices ]] || return 1
    profile=release
    if [[ $1 == 0 ]]; then profile=test; fi
    bundle=fum.app.sheet.simulator.sheets
    if [[ $profile == test ]]; then bundle=fum.app.sheet.simulator.test.sheets; fi
    [[ $(plutil -extract CFBundleIdentifier raw "$ios/$profile.app/Info.plist") == "$bundle" ]] || return 1
    installed=$(xcrun simctl get_app_container "$id" "$bundle" app) || return 1
    cmp -s "$installed/FUMA" "$ios/$profile.app/FUMA" || return 1
    pid=$(xcrun simctl spawn "$id" launchctl list |
        awk -v key="UIKitApplication:$bundle[" 'index($3,key)==1 {print $1}') || return 1
    [[ $pid =~ ^[0-9]+$ ]] || return 1
    line=$(xcrun simctl spawn "$id" log show --start "$started" --style compact --predicate \
        'process == "SpringBoard" AND eventMessage CONTAINS "Application process state changed for fum.app.sheet.simulator"' 2>/dev/null |
        grep -F "changed for $bundle:" | tail -1) || return 1
    [[ $line == *"pid: $pid; taskState: Running; visibility: Foreground>"* ]] || return 1
    echo "$pid"
}
if [[ ${1:-} == --mobile-dock ]]; then
    for pass in 1 2; do
        for i in 0 1 2; do
            started=$(date '+%Y-%m-%d %H:%M:%S')
            activate "${apps[i]}"
            deadline=$((SECONDS+20))
            until pid=$(mobile_pid "$i") && [[ $pid =~ ^[0-9]+$ ]]; do
                ((SECONDS<deadline)) || { echo "Не подтверждены пакет и фокус ${apps[i]}" >&2; exit 1; }
                sleep 0.3
            done
            echo "$pass $(basename "${apps[i]}") $pid"
            if ((pass==1)); then initial[i]=$pid; fi
            [[ ${initial[i]} == "$pid" ]] || { echo "Сменился процесс ${apps[i]}" >&2; exit 1; }
        done
    done
    [[ ${initial[0]} != "${initial[1]}" ]]
    echo "PASS повторная активация iOS и Android"
    exit 0
fi
if [[ ${1:-} != --macos-dock ]]; then source Симуляторы/ARM64/выпуск-linux.sh; fi
for pass in 1 2; do
    for i in "${!apps[@]}"; do
        app=${apps[i]}
        if ((i==2)); then
            kernel="$(cd ../.. && pwd -P)/.fum-sdk/linux-$release-kvm/Image"
            key=$(bash "$launcher" --идентификатор)
        else
            kernel="$app/Contents/Resources/FUMOS.Image"
            key=$(bash "$launcher" --идентификатор --fumos "$kernel")
        fi
        prefix="wish Приложения/FUMA/macOS/script/окно-linux.tcl $kernel "
        activate "$app"
        deadline=$((SECONDS+15))
        while :; do
            front=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier')
            args=$(ps -ww -p "$front" -o args= 2>/dev/null || true)
            if [[ $args == "$prefix"*/"$key".????????/сеанс.cpio.gz ]]; then
                ramdisk=${args#"$prefix"}
                if ((i==2)) || [[ -f ${ramdisk%/*}/ready ]]; then break; fi
            fi
            ((SECONDS<deadline)) || { echo "Нет фокуса $app" >&2; exit 1; }
            sleep 0.1
        done
        found=()
        while read -r pid; do
            args=$(ps -ww -p "$pid" -o args=) || continue
            if [[ $args == "$prefix"*/"$key".????????/сеанс.cpio.gz ]]; then found+=("$pid"); fi
        done < <(pgrep -u "$(id -u)" -f '^wish Приложения/FUMA/macOS/script/окно-linux[.]tcl ' || true)
        [[ ${#found[@]} == 1 ]] || { echo "Не найден единственный сеанс $app" >&2; exit 1; }
        [[ $front == "${found[0]}" ]] || { echo "Нет фокуса $app" >&2; exit 1; }
        if ((pass==1)); then initial[i]=$front; fi
        [[ ${initial[i]} == "$front" ]] || { echo "Сменился процесс $app" >&2; exit 1; }
        detail=
        if ((i<2)); then
            # У окна Tk есть дочерний псевдотерминал script, у него — сама Apple VM.
            guests=()
            while read -r terminal; do
                while read -r vm; do
                    args=$(ps -ww -p "$vm" -o args=) || continue
                    if [[ $args == *" -k $kernel -i $ramdisk -C fumos "* ]]; then guests+=("$vm"); fi
                done < <(pgrep -P "$terminal" -x vfkit || true)
            done < <(pgrep -P "$front" -x script || true)
            [[ ${#guests[@]} == 1 ]] || { echo "Не найден единственный гость FUMOS у $app" >&2; exit 1; }
            if ((pass==1)); then initial_vm[i]=${guests[0]}; fi
            [[ ${initial_vm[i]} == "${guests[0]}" ]] || { echo "Сменился гость FUMOS у $app" >&2; exit 1; }
            detail=" vfkit=${guests[0]}"
        fi
        echo "$pass $(basename "$app") $front$detail"
    done
done
[[ ${initial[0]} != "${initial[1]}" ]]
echo "PASS фокус и повторная активация окон Apple VM"
