#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
launch="$here/../../исправить-журнал.sh"
result=$(bash "$launch")
[[ $result == /*/итог.json && -f $result ]] || exit 1
run=${result%/*}
jq -e '."шаги"[0]."аргументы"."граф"."результат"[1] == ["меньше",["переменная","состояние"],-2]' "$result" >/dev/null
# Отдельный Bash исполняет настоящий стенд в новом каталоге.
package="$here/../../../Прототипы/память-структурирующих-операторов"
probe="$(swift build --package-path "$package" --show-bin-path)/FUMStructuringOperatorMemoryProbe"
for phase in before after; do
    interrupted="$run/обрыв $phase"
    rc=0
    PHASE="$phase" bash -c '
        # Сигнал получает только этот отдельный процесс Bash, без поиска PID.
        mv() {
            if [[ $1 == "$scratch/подготовка-улучшения" && $2 == "$scratch/первое-улучшение" ]]; then
                if [[ $PHASE == before ]]; then kill -KILL "$$"; fi
                command mv "$@" || exit 1
                kill -KILL "$$"
            else
                command mv "$@"
            fi
        }
        source "$0"
    ' "$here/проверить.sh" "$probe" --продолжить-правку "$interrupted" "$run" || rc=$?
    [[ $rc == 137 && ! -e "$interrupted/итог.json" ]] || exit 1
    if [[ $phase == before ]]; then
        [[ -f "$interrupted/подготовка-улучшения/запись.json" && ! -e "$interrupted/первое-улучшение" ]] || exit 1
        rc=0
        output=$(bash "$launch" --продолжить "$interrupted") || rc=$?
        [[ $rc == 2 && -z $output ]] || exit 1
    else
        [[ ! -e "$interrupted/подготовка-улучшения" ]] || exit 1
        for item in начало.json шаг.json запись.json; do
            cmp "$run/первое-улучшение/$item" "$interrupted/первое-улучшение/$item"
        done
        recovered=$(bash "$launch" --продолжить "$interrupted")
        cmp "$result" "$recovered"
    fi
done
echo 'FUMA: остановка до и после публикации снимка проверена'
again=$(bash "$launch" --продолжить "$run")
[[ $again != "$result" ]] || exit 1
cmp "$again" "$result"
resumed=${again%/*}
for item in начало.json шаг.json запись.json; do
    cmp "$run/первое-улучшение/$item" "$resumed/первое-улучшение/$item"
done
# После обрыва доступен только снимок последнего запуска.
isolated="$resumed/только снимок"
mkdir "$isolated"
cp -R "$resumed/первое-улучшение" "$isolated/"
third=$(bash "$launch" --продолжить "$isolated")
cmp "$third" "$result"
printf x >> "$isolated/первое-улучшение/шаг.json"
rc=0
output=$(bash "$launch" --продолжить "$isolated") || rc=$?
[[ $rc == 2 && -z $output ]] || exit 1
source_file="$run/моя программа.json"
cp "$result" "$source_file"
same=$(bash "$launch" "$source_file")
cmp "$result" "$same"
cmp "$result" "$source_file"
rc=0
output=$(bash "$launch" "$here/развить-журнал.json") || rc=$?
[[ $rc == 2 && -z $output ]] || exit 1
echo 'FUMA: пример, два восстановления, повреждение снимка, путь с пробелом и отказ проверены'
english="$here/../../repair-journal.sh"
bash "$english" --help | grep -F -- '--resume' >/dev/null
translated=$(bash "$english")
cmp "$result" "$translated"
resumed=$(bash "$english" --resume "${translated%/*}")
cmp "$translated" "$resumed"
rc=0
output=$(bash "$english" --retry "$source_file" 2>"$run/help.txt") || rc=$?
[[ $rc == 2 && -z $output ]] || exit 1
grep -F -- '--retry' "$run/help.txt" >/dev/null
echo 'FUMA: English and Russian commands produced identical programs'
