#!/bin/bash
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
base=Приложения/FUMA/Привязки
bash "$base/охват-рантайма.sh" "$fum" --проверить-остаток | cmp "$base/охват-рантайма-macOS.tsv" -
exec bash "$base/проверить-перевод.sh" "$fum" WebKit
