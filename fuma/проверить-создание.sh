#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
c=.build/debug/fum-konstruktor
p=fuma/packages/типизация/тип-ветвей.json
t=${p%.json}.fuma
v=Приложения/FUMA/Симуляторы/ARM64/проверить-поток-vz.sh
tmp=$(mktemp -d "$PWD/.build/type-test.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
# Повторная сборка с именем в NFC обязана дать точные байты исходника.
jq -L fuma 'include "вызовы"; create_source("тип-ветвей")' "$p" > "$tmp/expected"
cmp "$tmp/expected" "$t"
if "$c" создать "$t" "$p" 2>"$tmp/error"; then exit 1; fi
grep -q 'Для создания нужен новый путь' "$tmp/error"
cmp "$tmp/expected" "$t"
# Проверяем отказ до записи и при несогласии результата с примером в VM.
target="fuma/packages/типизация/$(basename "$tmp").fuma"
reject() {
    jq "$1" "$p" > "$tmp/rejected.json"
    if "$c" создать "$target" "$tmp/rejected.json" 2>"$tmp/error"; then exit 1; fi
    [[ ! -e "$target" ]]
    grep -q "$2" "$tmp/error"
}
reject '.result=1' 'Результат не соответствует контракту'
reject '.cases[0]."ожидание"="строка"' 'Ошибка графа created'
# Для 4³ выражений ожидания вычисляет прежний анализатор, граф исполняет FUMOS.
jq -L fuma 'include "вызовы"; .cases=(def sample:
  {"целое":1,"строка":"а","логическое":["истина"],"пусто":["null"]};
def scalar: sample|keys[];
[scalar as $c | scalar as $a | scalar as $b |
  ["если",sample[$c],sample[$a],sample[$b]] as $expr |
  (try ($expr|infer_kind({};true)) catch
    if .=="Неверный тип аргумента" then "ошибка-условия"
    elif type=="object" and .operation=="если" and .reason=="Не выведен тип вложенного выражения"
    then "разные-типы" else error(.) end) as $result |
  {"вход":[$c,$a,$b],"ожидание":$result}])' "$p" > "$tmp/matrix.json"
jq -e '(.cases|length)==64 and (.cases|unique_by(."вход")|length)==64' "$tmp/matrix.json" >/dev/null
echo тип-ветвей | bash "$v" --создание "$tmp/matrix.json" | cmp - "$t"
