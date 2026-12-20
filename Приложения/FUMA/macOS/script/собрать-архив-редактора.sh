#!/bin/bash
# Только собственный локальный пакет редактора. Ничего не публикует.
set -euo pipefail
export LC_ALL=C
fail() { printf '%s\n' "$1" >&2; exit 2; }
[[ $# == 3 && $1 == /*/FUMA.app && $2 =~ ^[0-9a-f]{40}$ && $3 == /*.zip ]] ||
    fail 'Укажите абсолютный путь к FUMA.app, точную ревизию и новый абсолютный путь .zip.'
app=$1
rev=$2
archive=$3
[[ ! -e $archive && ! -L $archive ]] || fail 'Путь архива занят.'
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
    for file in "$contents"/MacOS/*; do
        [[ -f $file && -x $file ]] || fail 'Повреждён исполняемый файл.'
        result=0
        grep -aEq '/Users/|/private/var/folders/|\.fum-editor-build\.' "$file" || result=$?
        [[ $result == 1 ]] || fail 'Проверьте локальные пути. Соберите редактор с --для-архива.'
    done
}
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
