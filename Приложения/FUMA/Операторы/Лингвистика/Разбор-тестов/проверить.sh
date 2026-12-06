#!/bin/bash
set -euo pipefail

if [[ $# != 4 ]]; then
    echo 'Нужны пути к LinguisticKit, ПроверкаТранслитерации, preobrazovatj-nazvaniya и рабочему каталогу' >&2
    exit 2
fi
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
dependency=$1
runner=$2
translator=$3
scratch=$4
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
revision=837e2ce107b97ee7b9d3344c9fe99142281fe393
source_path=Tests/LinguisticKitTests/ScriptTableTests/ScriptTableRuTests.swift
blob=7f70a3a547a00b631c73060df04a1ec93b6a5338

test "$(git -C "$dependency" rev-parse "$revision:$source_path")" = "$blob"
test "$(git -C "$root" rev-parse "HEAD:Зависимости/LinguisticKit")" = "$revision"
mkdir -p -- "$scratch"
git -C "$dependency" show "$revision:$source_path" > "$scratch/исходник.swift"

# Транспорт нумерует строки. Синтаксис вызова и литералов проверяет определение.
encode() {
    jq -Rcsa 'split("\n") | {"строки":., "индексы":[keys[]]} | [tojson]' "$1" > "$scratch/вход.json"
}
run() {
    "$runner" FUMA "$1" "$scratch/вход.json" 1 |
        jq -e '."результаты"[0]."наблюдение"."результат"."значение" | fromjson'
}

encode "$scratch/исходник.swift"
run "$here/определение.json" > "$scratch/разбор.json"
jq -e --arg revision "$revision" --arg path "$source_path" '
    ."ревизия" == $revision and ."путь" == $path
' "$scratch/разбор.json" >/dev/null
jq --slurpfile expected "$here/ожидание.json" '
    {"ожидание":$expected[0], "наблюдение":[."строки"[] | select(. != null)]} | [tojson]
' "$scratch/разбор.json" > "$scratch/вход.json"
test "$(run "$root/fuma/packages/сверка-результата-теста/определение.json")" = 1

# Подмена ожидания должна обнаруживаться тем же общим оператором.
jq 'map(fromjson | ."ожидание"[0].Latn = "подмена" | tojson)' \
    "$scratch/вход.json" > "$scratch/подмена.json"
mv -- "$scratch/подмена.json" "$scratch/вход.json"
test "$(run "$root/fuma/packages/сверка-результата-теста/определение.json")" = 0

jq '[.[].Cyrl]' "$here/ожидание.json" | "$translator" > "$scratch/проверка-эталона.json"
jq -e --slurpfile oracle "$scratch/проверка-эталона.json" '
    length == 45 and [.[].Latn] == $oracle[0]
' "$here/ожидание.json" >/dev/null

# Изменения входа проверяют отказы, эталон остаётся неизменным.
head -n 19 "$scratch/исходник.swift" > "$scratch/обрыв.swift"
encode "$scratch/обрыв.swift"
run "$here/определение.json" |
    jq -e '[."строки"[] | select(. != null)] ==
        [{"строка":19,"столбец":9,"отказ":"незакрытый вызов"}]' >/dev/null
sed '20s/\.Cyrl: "/.Cyrl: #"/; 20s/",$/"#,/' "$scratch/исходник.swift" > "$scratch/сырой.swift"
encode "$scratch/сырой.swift"
run "$here/определение.json" |
    jq -e '[."строки"[] | select(."отказ"? != null)] ==
        [{"строка":19,"столбец":9,"отказ":"ожидался словарь из пяти простых строковых литералов"}]' >/dev/null

printf '%s\n' 'Проверено 45 пар, два отказа и обнаружение подмены ожидания.'
