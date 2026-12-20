#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
if [[ $# != 1 || $1 != /* || $1 == */ || -e $1 || -L $1 || ! -d $(dirname "$1") ]]; then
    echo 'Укажите абсолютный путь к новому каталогу внутри существующей папки.' >&2
    exit 2
fi
destination=$1
scripts=$(cd -P "$(dirname "$0")" && pwd)
builder="$scripts/собрать-приложение-редактора.sh"
packer="$scripts/собрать-архив-редактора.sh"
revision=$(/usr/bin/git -C "$scripts" rev-parse --verify HEAD)
bash "$builder" --проверить-среду >&2
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
archive="$work/FUMA.zip"
printf 'Сборка FUMA из %s\n' "$revision" >&2
bash "$builder" --ревизия "$revision" --для-архива "$work/FUMA.app" >&2
bash "$packer" "$work/FUMA.app" "$revision" "$archive" >&2
digest=$(shasum -a 256 < "$archive" | cut -d' ' -f1)
bash "$packer" --установить-архив "$archive" "$revision" "$digest" "$destination"
