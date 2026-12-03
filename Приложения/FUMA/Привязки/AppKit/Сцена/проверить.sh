#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
fum=${1:?Укажите абсолютный путь к fum}
[[ "$fum" = /* && -x "$fum" && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
echo '[[0,56],[1728,1028]]' | jq -c -f сцена.jq | cmp показ.jsonl -
# До показа проверяем настоящие объекты, не входя в цикл событий.
echo '[[0,56],[1728,1028]]' | jq -c -f сцена.jq | jq -c 'select(.id != "run" and (.id | startswith("show") | not))' |
  "$fum" --поток-нативных-вызовов | jq -es '
    def result($id): map(select(.id == $id)) | if length == 1 then .[0]."результат" | fromjson else error($id) end;
    if any(.[]; has("ошибка")) then error(map(select(has("ошибка")))|tostring) else . end |
    (map(."процесс") | unique | length) == 1 and
    (map(.id)|unique|length) == length and
    (map(select(.id|test("^bar[0-9]+Attach$"))) | length) == 33 and
    result("canvasTitle") == "FUMA · Сигнал" and result("editorTitle") == "FUMA · Блокнот" and
    (result("editorBounds")[1] | .[0] == 400 and .[1] >= 300) and result("toolbarVisible") == true and
    (result("documentBounds")[1][0] > 0) and
    result("lastBar")[1][0] == 8 and result("canvasVisible") == false and result("editorVisible") == false'
if message=$(echo '[[0,0],[440,250]]' | jq -c -f сцена.jq 2>&1); then exit 1; fi
[[ "$message" == *'920 × 440'* ]]
echo 'Два окна, 33 слоя, прокрутка, панель и отказ для малого экрана проверены.'
