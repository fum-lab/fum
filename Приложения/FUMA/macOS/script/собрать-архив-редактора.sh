#!/bin/bash
# Только собственный локальный пакет редактора. Ничего не публикует.
set -euo pipefail
export LC_ALL=C
fail() { printf '%s\n' "$1" >&2; exit 2; }
architectures_of() {
    /usr/bin/codesign -dvvvv "$1" 2>&1 |
        sed -En 's/^Format=.*Mach-O (thin|universal) \(([a-zA-Z0-9_ ]+)\)$/\2/p'
}
check_mac() {
    local contents="$1/Contents" native slices minimum current
    native=$(/usr/bin/uname -m) || fail 'Не удалось определить архитектуру Mac.'
    if [[ $(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null || true) == 1 ]]; then
        native=arm64
    fi
    [[ $native == arm64 || $native == x86_64 ]] || fail 'Неизвестная архитектура Mac.'
    slices=$(architectures_of "$contents/MacOS/fum-text-window") || fail 'Нет архитектуры редактора.'
    [[ " $slices " == *" $native "* ]] || fail "Для этого Mac нужен редактор $native."
    minimum=$(plutil -extract LSMinimumSystemVersion raw "$contents/Info.plist") || fail 'Нет минимума macOS.'
    current=$(/usr/bin/sw_vers -productVersion) || fail 'Не удалось определить версию macOS.'
    /usr/bin/awk -v have="$current" -v need="$minimum" '
        BEGIN {
            if (have !~ /^[0-9]+([.][0-9]+){1,2}$/ || need !~ /^[0-9]+([.][0-9]+){1,2}$/) exit 1
            split(have, a, "[.]")
            split(need, b, "[.]")
            for (i = 1; i <= 3; i++) {
                if (a[i]+0 > b[i]+0) exit 0
                if (a[i]+0 < b[i]+0) exit 1
            }
        }' || fail "Требуется macOS $minimum или новее. Получена версия $current."
}
check() {
    local package=$1 contents=$1/Contents key file result
    [[ -d $package && ! -L $package ]] || fail 'Нет пакета редактора.'
    [[ -z $(find "$package" ! -type d ! -type f -print -quit) ]] || fail 'В пакете есть ссылки или специальные файлы.'
    [[ -x $contents/MacOS/fum-text-window && ! -e $contents/Resources/Профиль-Codex.json ]] ||
        fail 'Нужен редактор без локального профиля.'
    [[ $(plutil -extract CFBundleExecutable raw "$contents/Info.plist") == fum-text-window ]] || fail 'Неверный исполняемый файл.'
    for key in FUMACodexExecutable FUMACodexVersion FUMAChangeWorktree; do
        if plutil -extract "$key" raw "$contents/Info.plist" >/dev/null 2>&1; then fail 'Локальные настройки Codex.'; fi
    done
    printf '%s\n' "$rev" | cmp -s - "$contents/Resources/Ревизия-Git.txt" || fail 'Ревизия не совпадает.'
    codesign --verify --deep --strict "$package" || fail 'Подпись пакета повреждена.'
    local architectures helper="$contents/MacOS/fum-replay-input"
    architectures=$(architectures_of "$contents/MacOS/fum-text-window") ||
        fail 'Не удалось определить архитектуру редактора.'
    if [[ " $architectures " == *" arm64 "* ]]; then
        [[ -f $helper && -x $helper ]] && [[ " $(architectures_of "$helper") " == *" arm64 "* ]] ||
            fail 'Для ARM64 нужен исполняемый fum-replay-input с архитектурой arm64.'
    fi
    local minimum
    minimum=$(plutil -extract LSMinimumSystemVersion raw "$contents/Info.plist") ||
        fail 'Минимальная версия macOS не задана.'
    for file in "$contents"/MacOS/*; do
        [[ -f $file && -x $file ]] || fail 'Повреждён исполняемый файл.'
        architectures=$(architectures_of "$file") || fail 'Не удалось прочитать архитектуры.'
        [[ -n $architectures ]] || fail 'Неизвестный формат Mach-O.'
        local arch
        for arch in $architectures; do
            /usr/bin/codesign -dvvvv --arch "$arch" "$file" 2>&1 |
                awk -F= -v expected="$minimum" '
                    $1 == "VersionPlatform" && $2 == 1 { platform++ }
                    $1 == "VersionMin" && $2 ~ /^[0-9]+$/ {
                        version = int($2/65536) "." int($2/256)%256
                        if ($2%256) version = version "." $2%256
                        if ("v" version == "v" expected) matches++
                    }
                    END { exit (platform != 1 || matches != 1) }
                ' || fail "Минимальная версия macOS в ${file##*/} не соответствует $minimum."
        done
        result=0
        grep -aEq '/Users/|/private/var/folders/|\.fum-editor-build\.' "$file" || result=$?
        [[ $result == 1 ]] || fail 'Проверьте локальные пути. Соберите редактор с --для-архива.'
    done
}
if [[ ${1-} == --проверить-архив || ${1-} == --установить-архив ]]; then
    destination=
    if [[ $1 == --установить-архив ]]; then
        [[ $# == 5 && $5 == /* && $5 != */ && ! -e $5 && ! -L $5 ]] ||
            fail 'Нужен новый каталог установки по абсолютному пути.'
        destination=$5
    else
        [[ $# == 4 ]] || fail 'Лишние или недостающие аргументы проверки.'
    fi
    [[ $2 == /*.zip && -f $2 && ! -L $2 &&
       $3 =~ ^[0-9a-f]{40}$ && $4 =~ ^[0-9a-f]{64}$ ]] ||
        fail 'Нужны обычный файл ZIP по абсолютному пути, ревизия и SHA-256.'
    rev=$3
    if [[ -n $destination ]]; then
        # Один том позволяет переместить проверенный пакет без повторной распаковки.
        work=$(mktemp -d "$(dirname "$destination")/.fum-install.XXXXXXXX")
    else
        work=$(mktemp -d)
    fi
    trap 'rm -rf -- "$work"' EXIT
    cp "$2" "$work/FUMA.zip"
    digest=$(shasum -a 256 < "$work/FUMA.zip" | cut -d' ' -f1)
    [[ $digest == "$4" ]] || fail 'SHA-256 архива не совпадает.'
    ditto -x -k "$work/FUMA.zip" "$work/проверка" || fail 'Ошибка распаковки ZIP.'
    check "$work/проверка/FUMA.app"
    if [[ -n $destination ]]; then
        check_mac "$work/проверка/FUMA.app"
        mkdir -m 700 "$destination" || fail 'Каталог установки занят или недоступен.'
        if ! mv -n "$work/проверка/FUMA.app" "$destination/FUMA.app" ||
           [[ -e $work/проверка/FUMA.app ]]; then
            rmdir "$destination" 2>/dev/null || true
            fail 'Не удалось перенести проверенный пакет.'
        fi
        printf '%s\n' "$destination/FUMA.app"
    else
        printf '%s\n' "$rev"
    fi
    exit 0
fi

[[ $# == 3 && $1 == /*/FUMA.app && $2 =~ ^[0-9a-f]{40}$ && $3 == /*.zip ]] ||
    fail 'Укажите абсолютный путь к FUMA.app, точную ревизию и новый абсолютный путь .zip.'
app=$1
rev=$2
archive=$3
[[ ! -e $archive && ! -L $archive ]] || fail 'Путь архива занят.'
check "$app"
parent=$(cd -P "$(dirname "$archive")" && pwd)
source_path=$(cd -P "$app" && pwd)
[[ "$parent/" != "$source_path/"* ]] || fail 'Архив должен находиться вне пакета.'
work=$(mktemp -d "$parent/.fum-zip.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
ditto -c -k --norsrc --keepParent "$app" "$work/FUMA.zip"
ditto -x -k "$work/FUMA.zip" "$work/проверка"
copy="$work/проверка/FUMA.app"
check "$copy"
diff -qr "$app" "$copy" >&2 || fail 'Файлы изменились при переносе.'
mv -n "$work/FUMA.zip" "$archive"
[[ ! -e $work/FUMA.zip ]] || fail 'Путь архива занят.'
printf '%s\n' "$archive"
