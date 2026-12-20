#!/bin/bash
# Только собственный локальный пакет редактора. Ничего не публикует.
set -euo pipefail
export LC_ALL=C
fail() { printf '%s\n' "$1" >&2; exit 2; }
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
    architectures=$(/usr/bin/lipo -archs "$contents/MacOS/fum-text-window") ||
        fail 'Не удалось определить архитектуру редактора.'
    if [[ " $architectures " == *" arm64 "* ]]; then
        [[ -f $helper && -x $helper ]] && /usr/bin/lipo -verify_arch arm64 "$helper" ||
            fail 'Для ARM64 нужен исполняемый fum-replay-input с архитектурой arm64.'
    fi
    local minimum
    minimum=$(plutil -extract LSMinimumSystemVersion raw "$contents/Info.plist") ||
        fail 'Минимальная версия macOS не задана.'
    for file in "$contents"/MacOS/*; do
        [[ -f $file && -x $file ]] || fail 'Повреждён исполняемый файл.'
        /usr/bin/xcrun vtool -show-build "$file" | awk -v expected="$minimum" '
            $1 == "platform" { if ($2 != "MACOS") invalid=1; platforms++ }
            $1 == "minos" { if (("v" $2) != ("v" expected)) invalid=1; versions++ }
            END { exit (invalid || !versions || versions != platforms) }
        ' || fail "Минимальная версия macOS в ${file##*/} не соответствует $minimum."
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
