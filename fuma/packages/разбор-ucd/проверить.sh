#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/../../.." && pwd -P)
d="$root/fuma/packages/разбор-ucd"
source_file="$root/Приложения/FUMA/Симуляторы/ARM64/начальные-данные/ucd/UnicodeData.txt"
output="$root/.fum-sdk/разбор-ucd"
build="$root/.fum-sdk/граф-три-исполнителя"
mkdir -p "$output"
if [[ -z ${FUMA_UCD_PROBE:-} ]]; then
    swift build --package-path "$root/Прототипы/память-структурирующих-операторов" \
        --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
fi
probe=${FUMA_UCD_PROBE:-"$build/debug/FUMStructuringOperatorMemoryProbe"}
record="$d/определение-записи.json"
jq -n -f "$d/собрать-определение.jq" | cmp - "$record"
jq -f "$d/пакет-записей.jq" "$record" > "$output/пакет.json"

# Поле 0 подаётся как байты, поля 1–14 сохраняют исходные значения.
sample='["0041","LATIN CAPITAL LETTER A","Lu","0","L","","","","","N","","","","0061",""]'
project='[."кодоваяТочка",."скаляр",."имя",."категория",."классКомбинирования",."двунаправленныйКласс",."отражаемый",."верхнийРегистр",."нижнийРегистр",."титульныйРегистр"]'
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

source_line=$(jq -rn --argjson row "$sample" '$row | join(";")')
check_offset() {
    local code=$1 bad=$2 status=0
    printf '%s\n%s\n' "$source_line" "$bad" > "$output/повреждённый.txt"
    perl "$d/эталон.pl" intervals "$output/повреждённый.txt" \
        > "$output/эталон.stdout" 2> "$output/эталон.stderr" || status=$?
    [[ $status -ne 0 ]]
    printf '%s@%s\n' "$code" "$(("${#source_line}" + 1))" | cmp - "$output/эталон.stderr"
}
check_offset fields "0042;TOO FEW"
check_offset range "0042;<RANGE, Last>;Lu;0;L;;;;;N;;;;;"

perl "$d/эталон.pl" intervals "$source_file" > "$output/интервалы.jsonl"
[[ $(wc -l < "$output/интервалы.jsonl") -eq 40555 ]]
[[ $(shasum -a 256 < "$output/интервалы.jsonl" | cut -d' ' -f1) == bff3261ee31d0a0e240467b408f34ba459213166ddec9f2a6f67e16e7c67c1e2 ]]
perl "$d/эталон.pl" rows "$source_file" > "$output/ожидания.jsonl"
perl "$d/эталон.pl" input "$source_file" > "$output/строки.jsonl"
perl -ne '
    chomp; push @batch, $_;
    if (@batch == 128 || eof) { print "[", join(",", @batch), "]\n"; @batch = (); }
' "$output/строки.jsonl" > "$output/пакеты.jsonl"
while IFS= read -r batch; do
    printf '%s' "$batch" | execute "$output/пакет.json" |
        jq -ac ".\"результат\".\"значение\" | fromjson | .[] | $project"
done < "$output/пакеты.jsonl" > "$output/наблюдения.jsonl"
cmp "$output/ожидания.jsonl" "$output/наблюдения.jsonl"
printf 'FUMA: %s записей совпали с эталоном, First/Last в эталоне дали 40555 интервалов\n' \
    "$(wc -l < "$output/наблюдения.jsonl" | tr -d ' ')"
