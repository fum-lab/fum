#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -x $1 && $2 == /* && -d $2 ]] || exit 2
own=$(cd "$(dirname "$0")" && pwd -P)
probe=$1
output=$2
"$probe" суффикс-nfc "$own/../правила-unicode/таблицы.json" > "$output/суффикс-nfc"
catalog="$own/ARM64/эталоны.json"
names=$(jq -er '
    if type == "array" and length > 0
       and all(.[]; (."граф" | strings | test("^[a-zа-яё][a-zа-яё0-9-]*$")) == true)
       and length == (unique_by(."граф") | length)
    then .[]."граф"
    else error("Неверный перечень эталонов")
    end' "$catalog")

record() {
    local input=$1 answer expected status=0
    if answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1); then
        expected=$(jq -er '."результат"."значение" | strings' <<< "$answer")
    else
        [[ $? == 1 ]] || exit 1
        status=1
        expected=$(jq -er '."код" | strings' <<< "$answer")
    fi
    if [[ $# == 2 ]]; then
        [[ "$status" == 0 && "$expected" == "$2" ]] || exit 1
    fi
    printf '%s' "$input" > "$output/вход-$index"
    printf '%s' "$expected" > "$output/ответ-$index"
    printf '    .quad .Lgraph_fixture_%d\n' "$graph_index"
    printf '    .word %d, %d, %d, %d\n' "$graph_size" "$(wc -c < "$output/вход-$index")" "$status" "$(wc -c < "$output/ответ-$index")"
    printf '    .incbin "%s"\n    .incbin "%s"\n    .balign 8\n' "$output/вход-$index" "$output/ответ-$index"
    index=$((index + 1))
}

index=0
graph_index=0
while IFS= read -r name; do
    graph="$own/ARM64/$name.json"
    cases="$own/ARM64/$name-входы.json"
    case $name in
        программа) graph="$own/программа.json"; cases="$own/входы.json" ;;
        произведение|перестановка) cases="$own/входы.json" ;;
    esac
    /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
        print JSON::PP->new->utf8->canonical->encode(decode_json($_)->{"шаги"}[0]{"аргументы"}{"граф"});
    ' "$graph" > "$output/граф-$graph_index"
    graph_size=$(wc -c < "$output/граф-$graph_index")
    /usr/bin/perl -Mutf8 -MJSON::PP -0777 -ne '
        my $cases = decode_json($_);
        ref($cases) eq "ARRAY" && @$cases > 0 or die "empty fixture";
        for my $case (@$cases) {
            my $input = $case->{"вход"};
            ref($input) eq "ARRAY" && @$input == 3 && !grep { !defined || !/\A-?[0-9]+\z/ } @$input
                or die "expected three signed integers";
            print "[", join(",", @$input), "]\n";
        }
    ' "$cases" > "$output/входы.jsonl"
    IFS=, read -r a b c < "$output/входы.jsonl"
    a=${a#\[}
    c=${c%\]}
    while IFS= read -r input; do
        record "$input"
    done < "$output/входы.jsonl"
    for edge in -1000001 1000001 -9223372036854775808 9223372036854775807; do
        record "[$edge,$b,$c]"
        record "[$a,$edge,$c]"
        record "[$a,$b,$edge]"
    done
    graph_index=$((graph_index + 1))
done <<< "$names" > "$output/эталоны.S"

while IFS=: read -r definition examples; do
    graph="$own/../текстовый-буфер/$definition.json"
    if [[ "$definition" == редактор-с-аккордом ]]; then
        linked="$output/редактор-с-аккордом.json"
        bash "$own/подготовить-граф-аккорда.sh" > "$linked"
        graph=$linked
        jq -cj . "$graph" > "$output/граф-$graph_index"
    else
        jq -cj '."шаги"[0]."аргументы"."граф"' "$graph" > "$output/граф-$graph_index"
    fi
    graph_size=$(wc -c < "$output/граф-$graph_index")
    bash "$own/подготовить-эталоны-клавиш.sh" "$own/../текстовый-буфер/$examples.json" > "$output/клавиши.jsonl"
    while IFS= read -r row; do
        input=$(jq -ce '."вход"' <<< "$row")
        expected_output=$(jq -cSe '."ожидание"' <<< "$row")
        record "$input" "$expected_output"
    done < "$output/клавиши.jsonl"
    graph_index=$((graph_index + 1))
done >> "$output/эталоны.S" <<'FIXTURES'
листы-и-холст:эталоны-листов
аккорд-переноса-строки:эталоны-аккорда-переноса
редактор-с-аккордом:эталоны-редактора-с-аккордом
FIXTURES
# Изолированный каталог нужен и при повторной сборке в том же output.
stored=$(mktemp -d "$output/call.XXXXXXXX")
graph="$own/../vyidelyatj-proceduryi/привязать.json"
jq -cj '."шаги"[0]."аргументы"."граф"' "$graph" > "$output/граф-$graph_index"
graph_size=$(wc -c < "$output/граф-$graph_index")
original='{"версия":1,"тело":["сложить",["умножить",["?",0],2],["?",0]],"входы":[7]}'
address=$(printf '%s' "$original" | "$probe" сохранить-вызов "$graph" "$stored/record")
pair=$(printf '%s' "$address" | "$probe" прочитать-вызов "$graph" "$stored/record")
expected_pair='[["сложить",["умножить",["?",0],2],["?",0]],[7]]'
[[ "$pair" == "$expected_pair" ]] || exit 1
input=$(jq -cn --argjson pair "$pair" --argjson call "$original" \
    '{"эталон":{"версия":1,"тело":$pair[0],"входы":$pair[1]},"вызов":$call}')
{
    record "$input" "$expected_pair"
    record "$(jq -c '."вызов"."входы"[0]=8' <<< "$input")" null
    record "$(jq -c '."эталон"."тело"[1][1][1]=1 | ."вызов"=."эталон"' <<< "$input")" null
} >> "$output/эталоны.S"
graph_index=$((graph_index + 1))
# План и примеры читаются из одного снимка. Граф FUMA выпускается
# самим стендом без зависимости от установленного конструктора.
for name in глубина-промежуточных-массивов ширина-промежуточных-скаляров ширина-вложенных-массивов \
    равенство-значений-json глубина-подсчёта-байтов граница-ячеек-чтения подготовить-поиск-полей завершить-поиск-полей; do
    "$probe" эталоны-гостя "$own/../типизация/$name.fuma" "$own/../типизация/развернуть-правило.fuma" > "$output/план-$graph_index"
    graph="$output/выпуск-$graph_index"
    {
        IFS= read -r definition
        IFS= read -r body
        printf '%s' "$definition" > "$graph"
        printf '%s' "$definition" > "$output/граф-$graph_index"
        graph_size=$(wc -c < "$output/граф-$graph_index")
        while IFS=$'\t' read -r input expected; do
            record "$input" "$expected"
        done
    } < "$output/план-$graph_index" >> "$output/эталоны.S"
    graph_index=$((graph_index + 1))
done
[[ $index -gt 0 ]] || exit 1
for ((i = 0; i < graph_index; i++)); do
    printf '.Lgraph_fixture_%d:\n    .incbin "%s"\n' "$i" "$output/граф-$i"
done >> "$output/эталоны.S"

printf '%s %s\n' "$graph_index" "$index"
