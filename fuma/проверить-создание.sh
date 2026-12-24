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
# Сверка производного модуля и двух путей исполнения с независимым эталоном.
b=fuma/packages/типизация/тип-бинарной-операции
jq -rsf fuma/выпустить-правила-типов.jq "$t" "$b.fuma" | cmp - fuma/правила-типов.jq
jq -L fuma 'include "вызовы"; create_source("тип-бинарной-операции")' "$b.json" | cmp - "$b.fuma"
jq -n -L fuma 'include "вызовы";
def sample: {"целое":1,"строка":"а","логическое":["истина"],"пусто":["null"]};
def scalar: sample|keys[];
def test($input;$expr;$expected):
  (try ($expr|infer_kind({};true)) catch
    if .=="Неверный тип аргумента" then
      if $expr[0]=="если" then "ошибка-условия" else "ошибка-аргумента" end
    elif type=="object" and .operation=="если" and .reason=="Не выведен тип вложенного выражения"
    then "разные-типы" else error(.) end) as $result |
  if $result!=$expected then error({input:$input,actual:$result,expected:$expected})
  else {"вход":$input,"ожидание":$expected} end;
{branch:[scalar as $c | scalar as $a | scalar as $b |
  test([$c,$a,$b]; ["если",sample[$c],sample[$a],sample[$b]];
    if $c!="логическое" then "ошибка-условия" elif $a!=$b then "разные-типы" else $a end)],
 binary:[("сложить","вычесть","умножить","разделить-точно","разделить-неотрицательные-вниз",
          "побитовое-и","побитовое-или","побитовое-исключающее-или","меньше") as $op |
  scalar as $a | scalar as $b |
  test([$op,$a,$b]; [$op,sample[$a],sample[$b]];
    if [$a,$b]!=["целое","целое"] then "ошибка-аргумента"
    elif $op=="меньше" then "логическое" else "целое" end)]}' > "$tmp/cases.json"
check_matrix() {
    jq -e --slurpfile matrix "$tmp/cases.json" --arg key "$2" --argjson count "$3" '
      .cases=$matrix[0][$key] | select((.cases|length)==$count and (.cases|unique_by(."вход")|length)==$count)
    ' "$1.json" > "$tmp/matrix.json"
    basename "$1" | bash "$v" --создание "$tmp/matrix.json" | cmp - "$1.fuma"
}
check_matrix "${t%.fuma}" branch 64
check_matrix "$b" binary 144
