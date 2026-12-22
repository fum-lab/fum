#!/bin/bash
# Явный запуск на рабочем столе. Окна пользователя не закрываем.
set -euo pipefail
case "$#:${1:-}" in
    0:) dock=0 ;;
    1:--dock) dock=1 ;;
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
cmp "$builds/macOS/комплект.sha256" "$builds/Linux/комплект.sha256"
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
source Симуляторы/ARM64/выпуск-linux.sh
for pass in 1 2; do
    for i in 0 1 2; do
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
            if [[ $args == "$prefix"*/"$key".????????/сеанс.cpio.gz ]]; then break; fi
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
        echo "$pass $(basename "$app") $front"
    done
done
[[ ${initial[0]} != "${initial[1]}" ]]
echo "PASS фокус и повторная активация окон Apple VM"
