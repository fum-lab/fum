#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

root=$(cd "$(dirname "$0")/../../.." && pwd -P)
d="$root/fuma/packages/разбор-ucd"
archive="Приложения/FUMA/Симуляторы/ARM64/начальные-данные"
pin=621725661e0ba641d74ff71c8649575ec9c995fd
output=${FUMA_UCD_OUTPUT:-"$root/.fum-sdk/разбор-ucd"}
source_file="$output/UnicodeData.txt"
build="$root/.fum-sdk/граф-три-исполнителя"
mkdir -p "$output"
if [[ -z ${FUMA_UCD_PROBE:-} ]]; then
    swift build --package-path "$root/Прототипы/память-структурирующих-операторов" \
        --scratch-path "$build" --jobs 1 --product FUMStructuringOperatorMemoryProbe >&2
    bin=$(swift build --package-path "$root/Прототипы/память-структурирующих-операторов" \
        --scratch-path "$build" --show-bin-path)
fi
probe=${FUMA_UCD_PROBE:-"$bin/FUMStructuringOperatorMemoryProbe"}
record="$d/определение-записи.json"
jq -n -f "$d/собрать-определение.jq" | cmp - "$record"
fold="$d/определение-свёртки.json"
jq -cf "$d/свернуть-пакет.jq" "$record" | cmp - "$fold"

# Поле 0 подаётся как байты, поля 1–14 сохраняют исходные значения.
sample='["0041","LATIN CAPITAL LETTER A","Lu","0","L","","","","","N","","","","0061",""]'
execute() {
    "$probe" исполнить --определение "$1" --вход текст
}
fixture() {
    jq -cn --argjson row "$sample" "$1 | .[0] |= explode"
}
for code in 0041 D800; do
    if [[ $code == D800 ]]; then
        fixture '($row | .[0] = "D800" | .[1] = "<High Surrogate, First>" | .[2] = "Cs" | .[13] = "")' |
            execute "$record" | jq -e '."результат"."значение" | fromjson |
                ."кодоваяТочка" == 55296 and ."скаляр" == null and ."категория" == "Cs"' >/dev/null
    else
        fixture '$row' | execute "$record" | jq -e '."результат"."значение" | fromjson |
            ."кодоваяТочка" == 65 and ."скаляр" == 65 and ."нижнийРегистр" == "0061"' >/dev/null
    fi
done
reject() {
    local status=0
    fixture "$1" | execute "$record" > "$output/отказ.stdout" 2> "$output/отказ.stderr" || status=$?
    [[ $status == 1 && ! -s "$output/отказ.stdout" ]]
    jq -e --arg code "$2" '."код" == $code' "$output/отказ.stderr" >/dev/null
}
reject '$row[0:14]' диапазон-JSON
reject '$row | .[0] = "004G"' диапазон-JSON
reject '$row | .[0] = "110000"' диапазон-JSON
reject '$row | .[2] = "XX"' путь-JSON

run_fold() {
    local source=$1
    local batch_size=$2
    perl "$d/подготовить-пакеты.pl" "$source" "$batch_size" |
        while IFS= read -r batch; do
            printf '%s' "$batch" | execute "$fold" |
                jq -ac '."результат"."значение" | fromjson | .[] | select(. != null)'
        done
}

# Пакет из одной новой строки принуждает First/Last пересечь границу.
printf '%s\n' '0100;<RANGE, First>;Lu;0;L;;;;;N;;;;;' '0101;<RANGE, Last>;Lu;0;L;;;;;N;;;;;' > "$output/стык.txt"
run_fold "$output/стык.txt" 1 | jq -ac '."интервал" | select(. != null)' > "$output/стык.jsonl"
printf '%s\n' '[256,257,"RANGE","Lu","0","L","","","","","N","","","","",""]' | cmp - "$output/стык.jsonl"

jq -c '.[]' "$d/ошибки.json" | while IFS= read -r test_case; do
    jq -r '."строки"[]' <<< "$test_case" > "$output/повреждённый.txt"
    status=0
    perl "$d/эталон.pl" intervals "$output/повреждённый.txt" \
        > "$output/эталон.stdout" 2> "$output/эталон.stderr" || status=$?
    [[ $status -ne 0 ]]
    jq -r '."ожидание" | ."отказ" + "@" + (."смещение"|tostring)' <<< "$test_case" |
        cmp - "$output/эталон.stderr"
    run_fold "$output/повреждённый.txt" 1 | jq -acS 'select(has("отказ"))' > "$output/отказы.jsonl"
    jq -acS '."ожидание"' <<< "$test_case" | cmp - "$output/отказы.jsonl"
done

git -C "$root" show "$pin:$archive/ucd/UnicodeData.txt" > "$source_file"
git -C "$root" show "$pin:$archive/manifest.json" |
    jq -er '.[] | select(.id==1 and .release=="17.0.0") | [.sha256,.bytes] | @tsv' |
    while IFS=$'\t' read -r sha size; do
        printf '%s  %s\n' "$sha" "$source_file" | shasum -c
        [[ $(wc -c < "$source_file") -eq $size ]]
    done
perl "$d/эталон.pl" full "$source_file" > "$output/ожидания.jsonl"
perl "$d/эталон.pl" intervals "$source_file" > "$output/интервалы-эталона.jsonl"
run_fold "$source_file" 128 > "$output/свёртка.jsonl"
jq -ac '."строка"' "$output/свёртка.jsonl" > "$output/наблюдения.jsonl"
jq -ac '."интервал" | select(. != null)' "$output/свёртка.jsonl" > "$output/интервалы.jsonl"
cmp "$output/ожидания.jsonl" "$output/наблюдения.jsonl"
cmp "$output/интервалы-эталона.jsonl" "$output/интервалы.jsonl"
[[ $(wc -l < "$output/наблюдения.jsonl") -eq 40575 ]]
[[ $(wc -l < "$output/интервалы.jsonl") -eq 40555 ]]
[[ $(shasum -a 256 < "$output/интервалы.jsonl" | cut -d' ' -f1) == bff3261ee31d0a0e240467b408f34ba459213166ddec9f2a6f67e16e7c67c1e2 ]]
printf 'FUMA: 40575 записей по 15 полей, 40555 интервалов, стык порций и %s адресных отказов.\n' \
    "$(jq length "$d/ошибки.json")"
