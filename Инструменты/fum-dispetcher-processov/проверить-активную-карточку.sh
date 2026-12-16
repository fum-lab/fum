#!/bin/bash
set -euo pipefail

bin=${1:?Передайте абсолютный путь к fum-dispetcher-processov}
test "${bin:0:1}" = / && test -x "$bin"
testdir=$(mktemp -d)
trap 'rm -rf -- "$testdir"' EXIT
state="$testdir/state.json"
effect="$testdir/effect"
run=$(uuidgen)
chat=$(uuidgen)
"$bin" "$state" инициализировать очередь >/dev/null
fixture="$PWD"/Инструменты/fum-dispetcher-processov/perenesti-dispetcher-na-fuma.json
block() {
    jq --arg id "$1" '.["блок"]["номерПроцесса"]=$id | .["блок"]["команды"] |= .[:1]' "$fixture"
}
cd "$testdir"
git init -q -b fixture
mkdir -p Журнал/проверка
printf '%s\n' 'Проверить возврат.' > Журнал/проверка/запрос.md
printf '%s\n' '<!-- FUM-ДИАЛОГ: dialog -->' '## Ответ' 'Проверено.' '## Выводы' 'Возврат к команде.' > Журнал/проверка/отчёт.md
git add Журнал
git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm fixture
block issues-01 | "$bin" "$state" 0 создать >/dev/null
block rezerv | "$bin" "$state" 1 создать >/dev/null
"$bin" "$state" 2 диспетчеризовать >/dev/null
"$bin" "$state" 3 закрепить-последовательный-сеанс "$chat" >/dev/null
admit() {
    "$bin" "$state" "$1" из-сеанса "$chat" начать-команду "$2" "$run" >/dev/null &&
        touch "$effect"
}
if admit 4 rezerv; then exit 31; fi
test ! -e "$effect"
printf '%s' 'точка возврата' | "$bin" "$state" 4 из-сеанса "$chat" контекст issues-01 >/dev/null
"$bin" "$state" 5 из-сеанса "$chat" начать-команду issues-01 "$run" >/dev/null
block dialog | jq '.["блок"] | .["вид"]="обработчикПрерывания" | .["команды"][0]["исполнитель"]="человек"' | "$bin" "$state" 6 из-сеанса "$chat" прервать >/dev/null
if admit 7 issues-01; then exit 32; fi
test ! -e "$effect"
answer=$(uuidgen)
"$bin" "$state" 7 из-сеанса "$chat" начать-команду dialog "$answer" >/dev/null
printf '%s' 'ответ' | "$bin" "$state" 8 из-сеанса "$chat" завершить-команду dialog "$answer" >/dev/null
cp "$state" "$testdir/before"
if printf '%s' 'ответ' | "$bin" "$state" 9 из-сеанса "$chat" завершить-процесс dialog Журнал/проверка/отчёт.md 'Проверен возврат' >/dev/null; then exit 33; fi
cmp "$state" "$testdir/before"
printf '%s\n' '## Граф задач' 'Пунктов 1' '- [ ] rezerv@1 Проверить резерв' >> Журнал/проверка/отчёт.md
git add Журнал
git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm graph
if printf '%s' 'ответ' | "$bin" "$state" 9 из-сеанса "$chat" завершить-процесс dialog Журнал/проверка/отчёт.md 'Проверен возврат' >/dev/null; then exit 34; fi
cmp "$state" "$testdir/before"
printf '%s\n' '## Решения по обращениям' '1 issues-01@1 Проверить возврат' >> Журнал/проверка/отчёт.md
git add Журнал
git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm links
printf '%s' 'ответ' | "$bin" "$state" 9 из-сеанса "$chat" завершить-процесс dialog Журнал/проверка/отчёт.md 'Проверен возврат' >/dev/null
"$bin" "$state" показать | jq -e --arg run "$run" '.["процессорныйСлот"]=="issues-01" and any(.["процессы"][]; .["начатаяКоманда"]==$run and .["контекст"]=="точка возврата")'
printf '%s' 'сверено' | "$bin" "$state" 10 из-сеанса "$chat" завершить-команду issues-01 "$run" | jq -e 'any(.["процессы"][]; .["блок"]["номерПроцесса"]=="issues-01" and .["счётчикКоманд"]==1)'
