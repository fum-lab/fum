#!/bin/bash
set -euo pipefail
fum=${1:?Укажите путь к fum}
translation=.fum-sdk/arm64-apple-macos27.3/проверка-Swift-Lanes/перевод
base=Приложения/FUMA/Привязки
input="$base/Swift/Lanes/проверка.jsonl"
expected="$base/Swift/Lanes/ожидание.jsonl"
test -x "$fum" && test -x "$translation" || exit 2

probe() {
    local key=$1 field=$2 before=$3 after=$4 offset=$5 index diagnostic backend message rc
    local -a commandLine
    index=$(jq -ser --arg key "$key" --arg field "$field" --arg before "$before" '
        [to_entries[] | select(.value."операция"==$key and .value."аргументы"[$field]==$before) | .key] |
        if length==1 then .[0] else error("Неоднозначный вход " + $key) end' "$input")
    diagnostic=$(jq -ser --argjson i "$((index + offset))" '
        .[$i] | select(."операция" | contains(".==(")) |
        "\($i+1) \(.id) \(."операция") результат"' "$input")
    for backend in runtime swift; do
        if [[ $backend == runtime ]]; then commandLine=("$fum" --поток-нативных-вызовов)
        else commandLine=("$translation"); fi
        rc=0
        message=$(jq -c --argjson n "$((index + 1))" --arg field "$field" --arg after "$after" '
            if input_line_number==$n then ."аргументы"[$field]=$after else . end' "$input" |
            "${commandLine[@]}" |
            jq -cnS --arg backend "$backend" --slurpfile requests "$input" --slurpfile expected "$expected" \
                -f "$base/сверить-ответы.jq" 2>&1 >/dev/null) || rc=$?
        [[ $rc == 5 && $message == *": $backend $diagnostic" ]] || {
            echo "Сбой проверки $backend $key ($rc) $message" >&2
            exit 1
        }
        echo "$backend $key $((index+1)) → $((index+offset+1))"
    done
}
probe 'Swift.SIMD2<Double>..==(Double,SIMD2<Double>)' 1 2 1 3
probe 'Swift.SIMD2<Int8>.%(Int8,SIMD2<Int8>)' 1 -7 7 2
probe 'Swift.SIMD3<Int8>.&>>(Int8,SIMD3<Int8>)' 1 -7 7 2
probe 'Swift.SIMD3<Int8>.init(Int8,Int8,Int8)' 2 -128 1 8
probe 'Swift.SIMD3<Int8>.&+(Int8,SIMD3<Int8>)' 1 127 126 2
probe 'Swift.SIMD3<Int8>.&*(Int8,SIMD3<Int8>)' 1 127 126 2
probe 'Swift.SIMD3<Int8>.init(x:Int8,y:Int8,z:Int8)' 2 2 1 2
probe 'Swift.SIMD3<Int8>.init(SIMD2<Int8>,Int8)' 2 3 4 2
for method in clamped clamp; do
    key="Swift.SIMD3<Int8>.$method(SIMD3<Int8>,SIMD3<Int8>,SIMD3<Int8>)"
    if [[ $method == clamp ]]; then key="$key mutating"; fi
    bounds=$(jq -ser --arg key "$key" '
        map(select(."операция"==$key)) | if length==1 then .[0]."аргументы" | [.["2"],.["3"]] | @tsv
        else error("Неоднозначные границы") end' "$input")
    read -r lower upper <<< "$bounds"
    [[ -n $lower && -n $upper && $lower != "$upper" ]] || exit 1
    probe "$key" 2 "$lower" "$upper" 2
done
