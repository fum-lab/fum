#!/bin/bash
# Сначала выбранная платформа. Каждый ярлык получает только завершённую сборку.
set -euo pipefail
cd "$(dirname "$0")"
root=$(pwd -P)
source "$root/мобильный-пакет.sh.inc"
sheet_bundle() {
    local suffix=
    if [[ $2 == test ]]; then suffix=.test; fi
    if [[ $1 == visionOS ]]; then suffix+=.vision; fi
    echo "fum.app.sheet.simulator$suffix.sheets"
}
# Проверяем готовый arm64-пакет. Наличие тела функции в нём не означает вызов.
audit_uikit() {
    local binary=$1 profile=$2 methods code selector missing=
    methods=$(xcrun otool -ov "$binary") || return 1
    code=$(xcrun otool -tvV "$binary") || return 1
    for selector in touchesBegan:withEvent: touchesEnded:withEvent: touchesCancelled:withEvent:; do
        grep -Eq "[[:space:]]$selector$" <<< "$methods" || {
            echo "UIKit $profile потерян $selector" >&2
            return 1
        }
    done
    grep -Eq '[[:space:]](bl|b)[[:space:]]+_fum_frame$' <<< "$code" || {
        echo "UIKit $profile нет вызова fum_frame" >&2
        return 1
    }
    for selector in touchesMoved:withEvent: setMultipleTouchEnabled:; do
        if ! grep -Eq "[[:space:]]$selector$" <<< "$methods"; then missing+=" $selector"; fi
    done
    if ! grep -Eq '[[:space:]](bl|b)[[:space:]]+_sheet_contacts$' <<< "$code"; then
        missing+=" вызов sheet_contacts"
    fi
    if [[ -n $missing ]]; then
        echo "UIKit $profile — отсутствуют$missing"
        return 3
    else
        echo "UIKit $profile найдены селекторы и вызов общего ввода. Жест в окне не проверен."
    fi
}
# Повторная проверка выбранных ярлыками пакетов без сборки и запуска.
if [[ ${1:-} == --проверить-ввод-uikit ]]; then
    [[ $# == 1 ]] || exit 64
    status=0
    reference=
    for platform in iOS visionOS; do
        dest=$(mobile_build "$platform") || exit 66
        if [[ -n $reference ]] && ! cmp -s "$reference" "$dest/комплект.sha256"; then
            echo "Разные комплекты FUMOS у iOS и visionOS" >&2
            exit 66
        fi
        reference="$dest/комплект.sha256"
        for profile in release test; do
            app="$dest/$profile.app"
            cmp "$reference" "$app/комплект.sha256" || exit 66
            [[ $(plutil -extract CFBundleIdentifier raw "$app/Info.plist") == "$(sheet_bundle "$platform" "$profile")" ]] || {
                echo "Неверный профиль $platform $profile" >&2
                exit 66
            }
            codesign --verify --strict "$app" || exit 66
            audit_uikit "$app/FUMA" "$platform $profile" || {
                rc=$?
                [[ $rc == 3 ]] || exit "$rc"
                status=3
            }
        done
    done
    exit "$status"
fi
active=${1:-macOS}
platforms=(macOS Linux iOS visionOS Android)
replay=0
case "$active" in
    --только-macOS) platforms=(macOS); active=macOS ;;
    --сверить-macOS) platforms=(macOS); active=macOS; replay=1 ;;
    --сверить-git) active=macOS; replay=1 ;;
esac
case "$active" in macOS|Linux|iOS|visionOS|Android) ;; *) exit 64 ;; esac
[[ $# -le 1 ]] || exit 64
base="$HOME/Library/Application Support/FUMA/Builds"
check_destination() {
    local path="$base/$1"
    if [[ -L $base || ( -e $base && ( ! -d $base || ! -O $base ) ) ]]; then
        echo "Недопустимый каталог сборок $base" >&2
        return 66
    fi
    if [[ -e $path && ! -L $path ]]; then
        echo "На месте ссылки сборки уже есть файл или каталог $path" >&2
        return 66
    fi
}
for name in "${platforms[@]}"; do check_destination "$name" || exit 66; done
if ((${#platforms[@]} > 1)); then bash Проверки/мобильный-запуск.sh; fi
bash Проверки/единая-раскладка.sh
bash Проверки/сеанс-окна.sh
if ((replay)); then
    export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
    repo=$(cd ../.. && pwd -P)
    revision=$(git -C "$repo" rev-parse --verify HEAD)
    echo "Сверка $revision"
    inputs=(fuma/packages Приложения/FUMA/{Симуляторы/ARM64,Операторы,macOS/script,мобильный-пакет.sh.inc})
    if ((${#platforms[@]} > 1)); then
        [[ -s "$HOME/.android/fuma-sheets-debug.p12" ]] || exit 66
        inputs+=(Приложения/FUMA/{Симуляторы/init.S,iOS,Android/Листы})
    fi
    run=$(mktemp -d)
    trap 'find "$run" -depth -delete' EXIT
    mkdir "$run/src"
    git -C "$repo" archive "$revision" -- "${inputs[@]}" |
        tar -x -C "$run/src"
    ln -s "$repo/.fum-sdk" "$run/src/.fum-sdk"
    cd "$run/src/Приложения/FUMA"
    root=$(pwd -P)
    source "$root/мобильный-пакет.sh.inc"
    common=$(cd -P "$base/macOS/../common" && pwd -P)
else
    mkdir -p "$base"
    check_destination "$active" || exit 66
    run=$(mktemp -d "$base/build.XXXXXXXX")
fi
echo "$run"
arm="$root/Симуляторы/ARM64"
lld=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
export FUMA_SHEETS="$run/common"
export FUMA_CANVAS_DIR="${FUMA_CANVAS_DIR:-$HOME/Library/Application Support/FUMA}"
mkdir "$FUMA_SHEETS"
bash "$arm/собрать-листы.sh" "$FUMA_SHEETS"
bash "$arm/проверить-комплект-листов.sh" "$FUMA_SHEETS"
source "$arm/состав-листов.sh.inc"
cp "$FUMA_SHEETS/комплект.sha256" "$run/комплект.sha256"
if ((replay)); then
    cmp "$common/комплект.sha256" "$run/комплект.sha256"
    (cd "$common" && sheet_manifest) | cmp - "$run/комплект.sha256"
fi
build() {
    local platform=$1 dest="$run/$1" sdk profile app
    check_destination "$platform" || return 66
    mkdir "$dest"
    case "$platform" in
        macOS)
            bash "$arm/проверить-кадр-бустрофедона.sh" --apple-vm "$lld"
            FUMA_VZ_OUT="$dest" bash "$arm/проверить-кадр-бустрофедона.sh" --fumos-live "$lld"
            bash macOS/script/проверить-свайп.sh --visible "$dest/FUMOS.Image"
            bash "$arm/проверить-кадр-бустрофедона.sh" --fumos-gpu "$lld"
            if ((!replay)); then
                bash macOS/script/значки-ярлыков.sh --macos "$dest/FUMOS.Image"
            fi
            for app in "${FUMA_LAUNCHERS_DIR:-$HOME/Applications/FUMA/Launchers}"/AppleVM/FUMA.macOS{,.test}.app; do
                codesign --verify --deep --strict "$app"
                cmp "$dest/FUMOS.Image" "$app/Contents/Resources/FUMOS.Image"
            done ;;
        Linux)
            FUMA_LINUX_INITRAMFS="$dest" FUMA_LINUX_FRAMES="$dest" \
                bash "$arm/проверить-кадр-бустрофедона.sh" --linux-process "$lld"
            (cd "$dest" && shasum -a 256 сеанс.cpio.gz > session.sha256) ;;
        iOS|visionOS)
            sdk=iphonesimulator
            if [[ $platform == visionOS ]]; then sdk=xrsimulator; fi
            for profile in release test; do
                app="$dest/$profile.app"
                bash iOS/собрать.sh "$app" "$profile" "$sdk" --проверить-сдвиг
                # Сохраняем старый редактор и его открытые данные в прежнем контейнере.
                local bid
                bid=$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")
                plutil -replace CFBundleIdentifier -string "$bid.sheets" "$app/Info.plist"
                codesign -f -s - "$app"
                codesign --verify --strict "$app"
                audit_uikit "$app/FUMA" "$profile" || {
                    local audit_status=$?
                    [[ $audit_status == 3 ]] || return "$audit_status"
                }
                if [[ $sdk == xrsimulator ]]; then
                    [[ $(plutil -extract UIDeviceFamily json -o - "$app/Info.plist") == '[7]' ]] || return 66
                fi
                cmp "$FUMA_SHEETS/комплект.sha256" "$app/комплект.sha256"
            done ;;
        Android)
            source Android/Листы/эмулятор.sh.inc
            ANDROID_SDK_ROOT="$sdk" bash Android/Листы/собрать.sh "$dest/FUMA.apk"
            unzip -p "$dest/FUMA.apk" 'assets/*.sha256' | cmp - "$FUMA_SHEETS/комплект.sha256"
            if ((!replay)); then
                if [[ -n $avd ]]; then check_avd; fi
                if [[ -n $avd ]] && emulator_pid >/dev/null; then
                    ready_avd
                    verify_swipe "$dest/FUMA.apk" "$root/Android/Листы"
                else
                    echo 'Android Emulator FUMA выключен. Проверка свайпа при запуске ярлыка.'
                fi
            fi ;;
    esac
    check_sheet_sources "$arm" "$FUMA_SHEETS/inputs.sha256"
    check_sheet_images "$arm" "$FUMA_SHEETS/картины.sha256"
    (cd "$FUMA_SHEETS" && sheet_manifest) | cmp - "$run/комплект.sha256"
    cp "$run/комплект.sha256" "$dest/"
    case "$platform" in
        iOS|visionOS|Android) mobile_manifest "$dest" "$platform" > "$dest/запуск.sha256" ;;
    esac
    if ((replay)); then
        local current file
        current=$(cd "$base/$platform" && pwd -P)
        [[ "$current" == "${common%/*}/$platform" ]] || return 66
        cmp "$dest/комплект.sha256" "$current/комплект.sha256"
        case "$platform" in
            macOS)
                cmp "$dest/FUMOS.Image" "$current/FUMOS.Image"
                # Ярлыки читают эти два файла при запуске вне образа гостя.
                for file in macOS/script/{запустить-linux.sh,окно-linux.tcl}; do
                    cmp "$file" "$repo/Приложения/FUMA/$file"
                done ;;
            Linux)
                for file in сеанс.cpio.gz листы.cpio.gz листы.ppm session.sha256; do
                    cmp "$dest/$file" "$current/$file"
                done ;;
            *)
                cmp "$dest/запуск.sha256" "$current/запуск.sha256"
                mobile_manifest "$current" "$platform" | cmp - "$dest/запуск.sha256"
                if [[ $platform != Android ]]; then
                    for profile in release test; do
                        codesign --verify --strict "$current/$profile.app"
                    done
                fi ;;
        esac
        return 0
    fi
    if [[ $platform == iOS || $platform == visionOS ]]; then
        local id runtime=iOS
        if [[ $platform == visionOS ]]; then runtime=xrOS; fi
        id=$(xcrun simctl list devices booted -j | jq -er --arg runtime ".$runtime-" --arg name "FUMA $platform" '
            [.devices|to_entries[]|select(.key|contains($runtime))|.value[]|select(.name==$name)|.udid] |
            if length>1 then error("Несколько " + $name) else .[0] // "" end')
        if [[ -n $id ]]; then
            for profile in test release; do
                bash iOS/обновить-пакет.sh "$id" "$dest/$profile.app" "$(sheet_bundle "$platform" "$profile")"
            done
        else
            echo "FUMA $platform выключен. Установка не проверена."
        fi
    fi
    check_destination "$platform" || return 66
    ln -s "$dest" "$run/link-$platform"
    mv -fh "$run/link-$platform" "$base/$platform"
    [[ -L "$base/$platform" && $(readlink "$base/$platform") == "$dest" ]] || return 66
}
targets=("$active")
for name in "${platforms[@]}"; do
    if [[ $name != "$active" ]]; then targets+=("$name"); fi
done
failed=0
step=0
for target in "${targets[@]}"; do
    step=$((step+1))
    echo "[$step/${#targets[@]}] $target"
    set +e
    (set -e; build "$target") > "$run/$target.log" 2>&1
    rc=$?
    set -e
    if ((rc)); then
        echo "FAIL $target ($rc)" >&2
        tail -12 "$run/$target.log" >&2
        failed=1
    else
        echo "PASS сборка $target"
        case "$target" in
            macOS|Linux) sed -nE '/^(FUMOS|Linux) motion |^Linux KVM |^PASS очередь Tk,/p' "$run/$target.log" ;;
            iOS|visionOS) sed -nE '/^(UIKit |Сверен |Обновлён |FUMA .* выключен)/p' "$run/$target.log" ;;
            Android) sed -nE '/^(INSTRUMENTATION_RESULT: (swipe|systemKeys)=PASS|Android Emulator .* выключен)/p' "$run/$target.log" ;;
        esac
    fi
done
if ((replay)); then
    [[ $(git -C "$repo" rev-parse HEAD) == "$revision" ]] || exit 66
    for target in "${targets[@]}"; do
        [[ $(cd "$base/$target" && pwd -P) == "${common%/*}/$target" ]] || exit 66
    done
    if ((!failed)); then echo "PASS сверка с $revision — ${targets[*]}"; fi
fi
exit "$failed"
