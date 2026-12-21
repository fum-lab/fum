#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
launch="$here/../../исправить-журнал.sh"
check_build_files() {
    local remaining
    remaining=$(find "$1" -type f \( -name граф -o -name перевод \) -print)
    [[ -z $remaining ]] || { echo "Остались исполняемые файлы в $1" >&2; return 1; }
}
bash "$here/проверить-состояние-цикла.sh"
result=$(bash "$launch")
[[ $result == /*/итог.json && -f $result ]] || exit 1
run=${result%/*}
check_build_files "$run"
jq -e '."шаги"[0]."аргументы"."граф"."результат"[1] == ["меньше",["переменная","состояние"],-2]' "$result" >/dev/null
# Отдельный Bash исполняет настоящий стенд в новом каталоге.
package="$here/../../../Прототипы/память-структурирующих-операторов"
probe="$(swift build --package-path "$package" --show-bin-path)/FUMStructuringOperatorMemoryProbe"
partial="$run/сбой сборки"
rc=0
bash -c '
    bash() {
        [[ $1 == */скомпилировать.sh ]] || exit 91
        touch "$3/перевод" "$3/граф" "$3/оставить"
        mkdir "$scratch/другой"
        touch "$scratch/другой/граф"
        return 17
    }
    source "$0"
' "$here/проверить.sh" "$probe" --исправить-журнал "$partial" "$here/продолжить-журнал.json" || rc=$?
[[ $rc == 17 && -f $partial/другой/граф ]] || exit 1
[[ $(find "$partial" -type f -name оставить | wc -l) -eq 1 ]] || exit 1
[[ -z $(find "$partial" -type f -name перевод) && $(find "$partial" -type f -name граф) == "$partial/другой/граф" ]] || exit 1
echo 'FUMA: при сбое сборки сохранены посторонние файлы'
# Проверяем обе формы внешнего условия на настоящих отчётах.
for form in прямое обратное вложенное; do
    source_path="$run/$form.json"
    jq --arg form "$form" '."шаги"[0]."аргументы"."граф"."результат" |= (
        ["переменная","адрес"] as $a |
        ["если", (if $form == "прямое" then ["равно",$a,37] else ["равно",37,$a] end), -2,
            (if $form == "вложенное" then ["если",["равно",733,$a],-2,.] else . end)])' "$result" > "$source_path"
    rejected="$run/отказ-$form"
    rc=0
    bash "$here/проверить.sh" "$probe" --исправить-журнал "$rejected" "$source_path" || rc=$?
    [[ $rc == 2 && ! -e "$rejected/итог.json" ]] || exit 1
    jq -e '."ошибки" | length == 3 and all(.[]; ."вход"."адрес" == 37 and ."факт" == -2)' "$rejected/отказ.json" >/dev/null
    fixed="$run/повтор-$form"
    rc=0
    bash "$here/проверить.sh" "$probe" --исправить-отказ "$fixed" "$source_path" "$rejected/отказ.json" 2> "$fixed.err" || rc=$?
    check_build_files "$rejected"
    check_build_files "$fixed"
    if [[ $form == вложенное ]]; then
        [[ $rc == 2 && ! -e "$fixed/итог.json" ]] || exit 1
        jq -e '."вход"."адрес" == 733 and ."ожидание" == 733 and ."факт" == -2' "$fixed.err" >/dev/null
        [[ -s "$fixed/отклонено.json" && -s "$fixed/отказ.json" ]] || exit 1
        jq -e --slurpfile e "$fixed.err" '."ошибки"==$e' "$fixed/отказ.json" >/dev/null
        jq '."ошибки"[0]."ожидание"=734' "$fixed/отказ.json" > "$run/подмена-733.json"
        rc=0
        bash "$here/проверить.sh" "$probe" --исправить-отказ "$run/ложный-733" "$fixed/отклонено.json" "$run/подмена-733.json" || rc=$?
        [[ $rc == 2 && ! -e "$run/ложный-733/итог.json" ]] || exit 1
        bash "$here/проверить.sh" "$probe" --исправить-отказ "$run/после-733" "$fixed/отклонено.json" "$fixed/отказ.json"
        cmp "$result" "$run/после-733/итог.json"
    else
        [[ $rc == 0 ]] || { cat "$fixed.err" >&2; exit 1; }
        cmp "$result" "$fixed/итог.json"
    fi
    echo "FUMA: $form условие проверено"
done
for phase in before after; do
    interrupted="$run/обрыв $phase"
    manifest="$run/сборки-$phase"
    rc=0
    PHASE="$phase" bash -c '
        # Сигнал получает только этот отдельный процесс Bash, без поиска PID.
        mv() {
            if [[ $1 == "$scratch/подготовка-улучшения" && $2 == "$scratch/первое-улучшение" ]]; then
                printf "%s\0" "${journal_builds[@]}" >&3 || exit 92
                if [[ $PHASE == before ]]; then kill -KILL "$$"; fi
                command mv "$@" || exit 1
                kill -KILL "$$"
            else
                command mv "$@"
            fi
        }
        source "$0"
    ' "$here/проверить.sh" "$probe" --продолжить-правку "$interrupted" "$run" 3>"$manifest" || rc=$?
    [[ $rc == 137 && ! -e "$interrupted/итог.json" ]] || exit 1
    # После SIGKILL обработчик EXIT дочернего процесса не сработает.
    [[ -s $manifest && -d $interrupted && ! -L $interrupted ]] || exit 1
    while IFS= read -r -d "" dir; do
        [[ ${dir%/*} == "$interrupted" && ${dir##*/} != . && ${dir##*/} != .. && -d $dir && ! -L $dir ]] || exit 1
        rm -f -- "$dir/граф" "$dir/перевод"
    done < "$manifest"
    check_build_files "$interrupted"
    rm -- "$manifest"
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
check_build_files "$resumed"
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
example=$(bash "$launch" 2>"$run/пример.err")
example_en=$(bash "$english" 2>"$run/example.err")
cmp "$result" "$example"
cmp "$example" "$example_en"
grep -F 'Состояние -3, адрес 19. До исправления -3, после -2, ожидание -2.' "$run/пример.err"
grep -F 'State -3, address 19. Before repair -3, after -2, expected -2.' "$run/example.err"
cmp "${example%/*}/пример.json" "${example_en%/*}/пример.json"
jq -e '."вход"=={"состояние":-3,"ввод":false,"результат":false,"адрес":19} and ."до" == -3 and ."после" == ."ожидание" and ."ожидание" == -2' "${example%/*}/пример.json" >/dev/null
echo 'FUMA: English and Russian commands produced identical programs'
for invalid in 1.5 01 9007199254740992 null; do
    rc=0
    answer=$(bash "$launch" --сравнить "$invalid" 41 false false 2>"$run/ввод.err") || rc=$?
    [[ $rc == 2 && -z $answer ]] || exit 1
done
rc=0
answer=$(bash "$english" --compare 0 41 true 1 2>"$run/input.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
changed=$(bash "$launch" --сравнить -17 41 false false 2>"$run/сравнить.err")
same=$(bash "$english" --compare 0 4294967297 true false 2>"$run/compare.err")
cmp "$result" "$changed"
cmp "$result" "$same"
grep -F 'До исправления -17, после -2.' "$run/сравнить.err"
grep -F 'Before repair 4294967297, after 4294967297.' "$run/compare.err"
jq -e '.=={"вход":{"состояние":-17,"адрес":41,"ввод":false,"результат":false},"до":-17,"после":-2}' "${changed%/*}/пример.json" >/dev/null
jq -e '."вход"."ввод" and ."вход"."результат"==false and ."после"==4294967297' "${same%/*}/пример.json" >/dev/null
echo 'FUMA: comparison on custom inputs passed'
saved="$run/принятая программа.json"
jq -cjS . "${example%/*}/итог.json" > "$saved"
checksum=$(shasum -a 256 < "$saved")
back=$(bash "$english" --compare -17 41 false false "$saved")
[[ $(shasum -a 256 < "$saved") == "$checksum" ]] || exit 1
jq -es '.==[{"вход":{"состояние":-17,"адрес":41,"ввод":false,"результат":false},"до":-2,"после":-2}]' "${back%/*}/пример.json" >/dev/null
rc=0
answer=$(bash "$launch" --сравнить -17 41 false false "$run/нет программы.json" 2>/dev/null) || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
if [[ $(uname -s) == Darwin ]]; then
    FUMA_MENU_MODULES="$(dirname "$probe")" \
    bash "$here/../../../Приложения/FUMA/macOS/проверки/проверить-меню-сравнения.sh" \
        "${example%/*}/пример.json" "${changed%/*}/пример.json" | tee "${example%/*}/меню.log"
    grep -Fxq "FUMA: пример редактора совпал с консолью" "${example%/*}/меню.log" || exit 1
fi
rc=0
out=$(bash "$launch" --цикл "$run/вложенное.json" 1 2>"$run/цикл.err") || rc=$?
[[ $rc == 2 && -z $out ]] || exit 1
last=$(sed -n 's/^Отклонённая программа //p' "$run/цикл.err" | tail -1)
[[ -f $last && ! -e ${last%/*}/итог.json ]] || exit 1
jq -e '."ошибки"[0]."вход"."адрес"==733' "${last%/*}/отказ.json" >/dev/null
out=$(bash "$english" --cycle "$run/вложенное.json" 2)
cmp "$result" "$out"
cmp "$run/вложенное.json" "${out%/*}/../run/отклонено.json"
cmp "$last" "${out%/*}/../retry-1/отклонено.json"
echo 'FUMA: ограничение и два исправления за один запуск проверены'
origin_dir="${out%/*}/../run"
checkpoint="$run/отказ с пробелом"
mkdir "$checkpoint"
cp "$origin_dir/отклонено.json" "$checkpoint/"
for fault in неполный итог подмена предел; do
    case $fault in
        итог) cp "$origin_dir/отказ.json" "$checkpoint/"; cp "$result" "$checkpoint/итог.json" ;;
        подмена) mv "$checkpoint/итог.json" "$checkpoint/копия.json"; jq '.sha256="0"' "$origin_dir/отказ.json" > "$checkpoint/отказ.json" ;;
        предел) cp "$origin_dir/отказ.json" "$checkpoint/" ;;
    esac
    rc=0
    answer=$(bash "$launch" --продолжить-цикл "$checkpoint" 1 2>"$run/$fault.err") || rc=$?
    [[ $rc == 2 && -z $answer ]] || exit 1
done
grep -F 'Отклонённая программа ' "$run/предел.err" >/dev/null
answer=$(bash "$english" --resume-cycle "$checkpoint" 2)
cmp "$answer" "$result"
cmp "$origin_dir/отклонено.json" "$checkpoint/отклонено.json"
cmp "$origin_dir/отказ.json" "$checkpoint/отказ.json"
echo 'FUMA: продолжение из каталога отказа проверено'
jq '."шаги"[0]."аргументы"."граф"."результат" |= (
    ["переменная","адрес"] as $a |
    ["если",["равно",$a,997],-2,["если",["равно",89,$a],-2,.]])' "$result" > "$run/порядок.json"
answer=$(bash "$launch" --цикл "$run/порядок.json" 2)
cmp "$answer" "$result"
series="${answer%/*}/.."
jq -e '."ошибки"[0]."вход"."адрес"==997' "$series/run/отказ.json" >/dev/null
jq -e '."ошибки"[0]."вход"."адрес"==89' "$series/retry-1/отказ.json" >/dev/null
echo 'FUMA: внешний запрет исправлен до вложенного'
accepted=${answer%/*}
jq '."шаги"[0]."аргументы"."граф"."результат" |= (
    ["переменная","адрес"] as $a |
    ["если",["равно",$a,997],-2,["если",["равно",37,$a],-2,.]])' "$result" > "$run/внутренний.json"
answer=$(bash "$launch" --цикл "$run/внутренний.json" 2)
cmp "$answer" "$result"
series="${answer%/*}/.."
jq -e '."ошибки"[0]."вход"."адрес"==37' "$series/run/отказ.json" >/dev/null
jq -e '."ошибки"[0]."вход"."адрес"==997' "$series/retry-1/отказ.json" >/dev/null
jq '."шаги"[0]."аргументы"."граф"."результат"[3] |= .[3]' "$run/внутренний.json" > "$run/только-внешний.json"
jq -es '.[0]==.[1]' "$run/только-внешний.json" "$series/retry-1/отклонено.json" >/dev/null
echo 'FUMA: при исправлении 37 сохранён внешний запрет 997'
jq '."шаги"[0]."аргументы"."граф"."результат" |= (
    ["переменная","адрес"] as $a |
    ["если",["равно",$a,997],-2,["если",["равно",733,$a],-2,
        ["если",["равно",$a,89],-2,["если",["равно",37,$a],-2,.]]]])' "$result" > "$run/цепочка.json"
answer=$(bash "$launch" --цикл "$run/цепочка.json" 4)
cmp "$answer" "$result"
series="${answer%/*}/.."
jq '."шаги"[0]."аргументы"."граф"."результат"[3][3][3] |= .[3]' "$run/цепочка.json" > "$run/три-условия.json"
jq -es '.[0]==.[1]' "$run/три-условия.json" "$series/retry-1/отклонено.json" >/dev/null
jq -es 'map(."ошибки"[0]."вход"."адрес")==[37,997,733,89]' "$series"/{run,retry-1,retry-2,retry-3}/отказ.json >/dev/null
echo 'FUMA: цепочка условий восстановлена в исходном порядке'
jq '."шаги"[0]."аргументы"."граф"."результат"[2] = -1' "$run/цепочка.json" > "$run/иная-ветвь.json"
rc=0
answer=$(bash "$launch" --цикл "$run/иная-ветвь.json" 4 2>"$run/иная-ветвь.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
grep -F 'retry-1' "$run/иная-ветвь.err" >/dev/null
echo 'FUMA: обход остановлен на неподдерживаемой ветви'
jq '."шаги"[0]."аргументы"."граф"."результат" |= (
    ["переменная","адрес"] as $a |
    ["если",["равно",$a,997],-2,["если",["равно",733,$a],-2,
        ["если",["равно",$a,["если",["истина"],997,0]],-2,.]]])' "$result" > "$run/регрессия.json"
rc=0
answer=$(bash "$launch" --цикл "$run/регрессия.json" 1 2>"$run/стоп.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
saved=$(sed -n 's/^Отклонённая программа //p' "$run/стоп.err" | tail -1)
saved=${saved%/*}
jq -e '."ошибки"[0]."вход"."адрес"==733' "$saved/отказ.json" >/dev/null
rc=0
answer=$(bash "$launch" --продолжить-цикл "$saved" 1 2>"$run/повторный-997.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
failure=$(sed -n 's/^Отчёт //p' "$run/повторный-997.err" | tail -1)
jq -e '."ошибки"[0]."вход"."адрес"==997' "$failure" >/dev/null
echo 'FUMA: после перезапуска обнаружена регрессия первого адреса'
jq '."адреса"=[998]' "$saved/отказ.json" > "$run/подмена-истории.json"
rc=0
answer=$(bash "$launch" --отказ "$saved/отклонено.json" "$run/подмена-истории.json" 2>"$run/подмена-истории.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
echo 'FUMA: изменение истории адресов отклонено'
[[ ! -e ${failure%/*}/итог.json ]] || exit 1
jq -e '."адреса"==[733,997]' "$failure" >/dev/null
jq -e '."адреса"==[89,997]' "$accepted/приёмка.json" >/dev/null
next=$(bash "$english" --next "$accepted")
cmp "$result" "$next"
cmp "$accepted/приёмка.json" "${next%/*}/приёмка.json"
jq '."шаги"[0]."аргументы"."граф"."результат" |= ["если",["равно",["переменная","адрес"],["если",["истина"],997,0]],-2,.]' "$next" > "$run/новая.json"
rc=0
answer=$(bash "$launch" --следующий "${next%/*}" "$run/новая.json" 2>"$run/следующий.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
failure=$(sed -n 's/^Отчёт //p' "$run/следующий.err" | tail -1)
jq -e '."ошибки"[0]."вход"."адрес"==997' "$failure" >/dev/null
bad="$run/ложная приёмка"
mkdir "$bad"
cp "$next" "$bad/итог.json"
jq '."адреса"=[89]' "$accepted/приёмка.json" > "$bad/приёмка.json"
rc=0
answer=$(bash "$english" --next "$bad" 2>"$run/ложная.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
echo 'FUMA: проверки принятой программы сохранены для следующего цикла'
improved=$(bash "$launch" --следующий "$accepted" "$here/продолжить-журнал.json")
copy="$run/снимок с адресами"
mkdir "$copy"
cp -R "${improved%/*}/первое-улучшение" "$copy/"
replayed=$(bash "$english" --resume "$copy")
cmp "$improved" "$replayed"
cmp "${improved%/*}/приёмка.json" "${replayed%/*}/приёмка.json"
record="$copy/первое-улучшение/запись.json"
jq -e '."адреса"==[89,997]' "$record" >/dev/null
jq '."адреса"=[89]' "$record" > "$copy/изменено.json"
mv "$copy/изменено.json" "$record"
rc=0
answer=$(bash "$launch" --продолжить "$copy" 2>"$run/подмена-снимка.err") || rc=$?
[[ $rc == 2 && -z $answer ]] || exit 1
echo 'FUMA: проверки принятой версии восстановлены из снимка'
