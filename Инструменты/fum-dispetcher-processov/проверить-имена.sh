#!/bin/bash
set -euo pipefail
tool=Инструменты/fum-dispetcher-processov/имена-карточек.sh
translate=${1:?путь к преобразователю}
dispatch=${2:?путь к диспетчеру}
name() { bash "$tool" "$translate" имя "$@"; }
fail() { if "$@" >/dev/null 2>&1; then echo "Ожидался отказ $1" >&2; exit 1; fi; }
# Независимое ожидание для уже зарегистрированного обработчика.
test "$(name 'Назвать  карточки задач')" = nazvatj-kartochki-zadach
fail name 'SDK'
fail name 'Имя/карточки'
fail name '---'
fail name 'Название' 'название'
test "$(name 'Назвать карточки задач' 'Перенести генератор на FUMA' | wc -l | tr -d ' ')" = 2
fail name "$(printf 'я%.0s' {1..101})"
state() { "$dispatch" --история "$PWD/корень/диспетчер" показать; }
check() { bash "$tool" "$translate" сверить "$@"; }
state | check
key=$(name 'перенести генератор на FUMA')
state | check "$key" | jq -e '."блок"."номерПроцесса" == "sdk-fuma-01"' >/dev/null
fail check 'нет-такого-имени' < <(state)
fail check < <(state | jq '."процессы" |= map(select(."блок"."номерПроцесса" != "sdk-fuma-01"))')
fail check < <(state | jq '."процессы" += [{"блок":{"номерПроцесса":"extra","вид":"задача"}}]')
echo 'Проверены перевод, отказы, полнота таблицы и поиск по имени.'
