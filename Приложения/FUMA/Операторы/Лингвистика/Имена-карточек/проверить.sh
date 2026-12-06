#!/bin/bash
set -euo pipefail

if [[ $# != 4 || ( ${1:-} != проверка && ${1:-} != свидетельство ) ]]; then
    echo 'Нужны режим проверка|свидетельство, пути к ПроверкаТранслитерации и preobrazovatj-nazvaniya, рабочий каталог' >&2
    exit 2
fi
mode=$1
runner=$2
translator=$3
scratch=$4
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
commit=1b7e6432b674aa2c3dd4fab2cc5b4b105200f60a
index=корень/диспетчер/карточки.md
blob=cc8cb1bdc29592ef3278fed442595ee21f0649b8
mkdir -p -- "$scratch"
test "$(git -C "$root" rev-parse "$commit:$index")" = "$blob"

node "$here/../Транслитерация-строки/граф.mjs" --имена-карточек > "$scratch/определение.json"
cmp "$scratch/определение.json" "$here/определение.json"
node "$here/../Транслитерация-строки/граф.mjs" > "$scratch/русский-профиль.json"
cmp "$scratch/русский-профиль.json" "$here/../Транслитерация-строки/определение.json"

git -C "$root" show "$commit:$index" |
    jq -Rs --arg commit "$commit" --arg blob "$blob" -f "$here/снимок.jq" > "$scratch/снимок.json"
if [[ "$mode" == проверка ]]; then cmp "$scratch/снимок.json" "$here/снимок.json"; fi

jq -r '."строки"[] | select(."путь" != null) | [.pid, ."путь"] | @tsv' "$scratch/снимок.json" |
    while IFS=$'\t' read -r pid linked_file; do
        git -C "$root" show "$commit:$linked_file" |
            jq -e --arg pid "$pid" '."блок"."номерПроцесса" == $pid' >/dev/null
    done

# Эталон повторяет контракт Bash и непосредственно вызывает LinguisticKit,
# а входы графа остаются исходными строками без обработки.
oracle() {
    jq 'map(if test("[А-Яа-яЁё]") and (test("[^А-Яа-яЁёA-Za-z0-9 -]")|not)
      then gsub("[ -]+";" ") | sub("^ ";"") | sub(" $";"") else null end)' "$1" > "$scratch/нормализовано.json"
    jq -c 'map(select(. != null))' "$scratch/нормализовано.json" | "$translator" > "$scratch/переводы.json"
    jq -n --slurpfile source "$scratch/нормализовано.json" --slurpfile oracle "$scratch/переводы.json" '
      if ($source[0] | map(select(. != null)) | length) != ($oracle[0] | length)
      then error("Не совпало число ответов LinguisticKit") else
      reduce $source[0][] as $title ({i:0, results:[]};
        if $title == null then .results += [{"отказ":"Нужно русское название, допускаются обозначения платформ и цифры"}]
        else $oracle[0][.i] as $translation |
          ($translation | ascii_downcase | gsub(" ";"-")) as $name |
          .i += 1 |
          if ($name | length) <= 100 and ($name | test("^[a-z0-9]+(-[a-z0-9]+)*$"))
          then .results += [{"имя":$name,"нормализовано":$title,"перевод":$translation}]
          else .results += [{"отказ":"Недопустимое имя карточки"}] end
        end) | .results end
    '
}

run_graph() {
    jq 'map(tojson)' "$1" > "$scratch/входы.json"
    "$runner" FUMA "$here/определение.json" "$scratch/входы.json" 1 |
        jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]'
}

compare() {
    jq -n --slurpfile expected "$1" --slurpfile actual "$2" '
        [{"ожидание":$expected[0], "наблюдение":$actual[0]} | tojson]
    ' > "$scratch/сверка.json"
    "$runner" FUMA "$root/fuma/packages/сверка-результата-теста/определение.json" "$scratch/сверка.json" 1 |
        jq -e --argjson expected "$3" '(."результаты"[0]."наблюдение"."результат"."значение" | fromjson) == $expected' >/dev/null
}

jq '[."строки"[]."название"]' "$scratch/снимок.json" > "$scratch/названия.json"
oracle "$scratch/названия.json" > "$scratch/эталон.json"
run_graph "$scratch/названия.json" > "$scratch/результаты.json"
compare "$scratch/эталон.json" "$scratch/результаты.json" 1
jq '.[0]."имя" = "подмена"' "$scratch/эталон.json" > "$scratch/подмена.json"
compare "$scratch/подмена.json" "$scratch/результаты.json" 0

# Отдельные свидетели регистра, буквенного контекста и действующих отказов.
jq -n '["Е","FUMA Е","sе","aе","ъa","ъb","  --Вход--FUMA--  ",
        "развивать графический интерфейс FUMA.app","ASCII 123"," --- ",("щ" * 51)]' > "$scratch/случаи.json"
oracle "$scratch/случаи.json" > "$scratch/эталон-случаев.json"
run_graph "$scratch/случаи.json" > "$scratch/результаты-случаев.json"
compare "$scratch/эталон-случаев.json" "$scratch/результаты-случаев.json" 1

report() {
    jq -n --slurpfile snapshot "$1" --slurpfile results "$2" -f "$here/отчёт.jq"
}
report "$scratch/снимок.json" "$scratch/результаты.json" > "$scratch/отчёт.json"
jq -e '."всего" == 72 and ."имен" == 71 and ."основных-JSON-ссылок" == 61 and ."локальных-JSON-ссылок" == 11 and
    (."коллизии" | all(.[]; length == 0)) and (."расхождения" | length == 5) and
    ([."отказы"[] | .pid] == ["razvivatj-gui-fuma"])' "$scratch/отчёт.json" >/dev/null

# Искусственная подмена свежего имени на уже занятое проверяет оба вида коллизий.
jq '[."строки"[0], ."строки"[1]] | {"строки":.}' "$scratch/снимок.json" > "$scratch/коллизия.json"
jq '[.[0], .[1]] | .[1]."имя" = .[0]."имя"' "$scratch/результаты.json" > "$scratch/совпадение.json"
report "$scratch/коллизия.json" "$scratch/совпадение.json" |
    jq -e '."коллизии"."совпавшие-имена" | length == 1' >/dev/null
jq --slurpfile input "$scratch/коллизия.json" '
  [.[0], .[1]] | .[1]."имя" = $input[0]."строки"[0].pid
' "$scratch/результаты.json" > "$scratch/чужой-PID.json"
report "$scratch/коллизия.json" "$scratch/чужой-PID.json" |
    jq -e '."коллизии"."чужие-PID" | length == 1' >/dev/null

if [[ "$mode" == проверка ]]; then cmp "$scratch/отчёт.json" "$here/отчёт.json"; fi
printf '%s\n' 'Проверены 72 строки, 61 связанный PID, 11 дополнительных случаев, подмена и два вида коллизий.'
