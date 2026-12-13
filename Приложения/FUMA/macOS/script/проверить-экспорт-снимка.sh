#!/bin/bash
set -euo pipefail
umask 077
window=${1:?Укажите абсолютный путь к fum-text-window}
history=${2:?Укажите каталог проверяемой истории}
out=${3:?Укажите новый каталог результата}
mkdir "$out"
"$window" --сверить-историю-fumos-unix --история "$history" --квитанция > "$out/receipt.json"
"$window" --экспорт-снимка-fumos-unix --история "$history" > "$out/snapshot.raw"
expected=$(plutil -extract sha256Снимка raw -o - "$out/receipt.json")
actual=$(shasum -a 256 "$out/snapshot.raw" | cut -d' ' -f1)
test "$actual" = "$expected"
test "$(wc -c < "$out/snapshot.raw")" -ge 512
echo FUMA:UNIX:SNAPSHOT:OK
