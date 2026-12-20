#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
launch="$here/../../исправить-журнал.sh"
result=$(bash "$launch")
[[ $result == /*/итог.json && -f $result ]]
run=${result%/*}
jq -e '."шаги"[0]."аргументы"."граф"."результат"[1] == ["меньше",["переменная","состояние"],-2]' "$result" >/dev/null
again=$(bash "$launch" --продолжить "$run")
[[ $again != "$result" ]]
cmp "$again" "$result"
source_file="$run/моя программа.json"
cp "$result" "$source_file"
same=$(bash "$launch" "$source_file")
cmp "$result" "$same"
cmp "$result" "$source_file"
rc=0
output=$(bash "$launch" "$here/развить-журнал.json") || rc=$?
[[ $rc == 2 && -z $output ]]
echo 'FUMA: пример, восстановление, путь с пробелом и отказ проверены'
english="$here/../../repair-journal.sh"
bash "$english" --help | grep -F -- '--resume' >/dev/null
translated=$(bash "$english")
cmp "$result" "$translated"
resumed=$(bash "$english" --resume "${translated%/*}")
cmp "$translated" "$resumed"
rc=0
output=$(bash "$english" --retry "$source_file" 2>"$run/help.txt") || rc=$?
[[ $rc == 2 && -z $output ]]
grep -F -- '--retry' "$run/help.txt" >/dev/null
echo 'FUMA: English and Russian commands produced identical programs'
