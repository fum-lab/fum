#!/bin/bash
# Явный запуск на рабочем столе. Окна пользователя не закрываем.
set -euo pipefail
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
        timeout 20 open -W "$app"
        prefix="wish Приложения/FUMA/macOS/script/окно-linux.tcl $kernel "
        found=()
        while read -r pid; do
            args=$(ps -ww -p "$pid" -o args=) || continue
            if [[ $args == "$prefix"*/"$key".????????/сеанс.cpio.gz ]]; then found+=("$pid"); fi
        done < <(pgrep -u "$(id -u)" -f '^wish Приложения/FUMA/macOS/script/окно-linux[.]tcl ' || true)
        [[ ${#found[@]} == 1 ]] || { echo "Не найден единственный сеанс $app" >&2; exit 1; }
        front=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.frontmostApplication.processIdentifier')
        [[ $front == "${found[0]}" ]] || { echo "Нет фокуса $app" >&2; exit 1; }
        if ((pass==1)); then initial[i]=$front; fi
        [[ ${initial[i]} == "$front" ]] || { echo "Сменился процесс $app" >&2; exit 1; }
        echo "$pass $(basename "$app") $front"
    done
done
[[ ${initial[0]} != "${initial[1]}" ]]
echo "PASS фокус и повторная активация окон Apple VM"
