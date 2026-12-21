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
    index=$(jq -ser --arg key "$key" --arg field "$field" --arg before "$before" --arg receiver "${6:-}" '
        [to_entries[] | select(.value."операция"==$key and .value."аргументы"[$field]==$before and ($receiver=="" or .value."аргументы"["1"]==$receiver)) | .key] |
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
probe 'Swift.SIMD3<Int8>.random(in:ClosedRange<Int8>)' 1 '[7,7]' '[8,8]' 2
probe 'Swift.SIMD3<Int8>.random(in:Range<Int8>)' 1 '[7,8]' '[8,9]' 2
probe 'Swift.SIMD2<Float16>..<(SIMD2<Float16>,Float16)' 2 1 0 3
probe 'Swift.SIMD2<Float16>..>=(SIMD2<Float16>,Float16)' 2 0 1 3
probe 'Swift.SIMD2<Double>..==(Double,SIMD2<Double>)' 1 2 1 4
probe 'Swift.SIMD2<Int8>.%(Int8,SIMD2<Int8>)' 1 -7 7 2
probe 'Swift.SIMD3<Int8>.&>>(Int8,SIMD3<Int8>)' 1 -7 7 2
probe 'Swift.SIMD3<Int8>.init(Int8,Int8,Int8)' 2 -128 1 8 0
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
vector='SIMD3<Int8>'
for kind in Int8 "$vector"; do
    key="Swift.$vector.replace($vector,$kind,SIMDMask<$vector.MaskStorage>) mutating"
    # Первая скалярная маска выбирает вторую координату, вторая векторная — первые две.
    args=$(jq -ser --arg key "$key" --arg kind "$kind" '
        . as $all | [to_entries[] | select(.value."операция"==$key)] |
        .[if $kind=="Int8" then 0 else 1 end] |
        .value."аргументы" as $a |
        [$a["1"], $a["2"], (if $kind=="Int8" then "7" else
            [$all[] | select(."операция" | contains(".replacing(")) |
             ."аргументы" | select(.["3"]==$a["3"]) | .["1"]] | first end)] | @tsv' "$input")
    read -r receiver before after <<< "$args"
    [[ -n $receiver && -n $after && $before != "$after" ]] || exit 1
    probe "$key" 2 "$before" "$after" 1 "$receiver"
done
probe 'Swift.SIMD3<Int8>./=(SIMD3<Int8>,Int8) mutating' 2 2 4 2
probe 'Swift.SIMD3<Int8>.%=(SIMD3<Int8>,Int8) mutating' 2 2 4 2
probe 'Swift.SIMD2<Double>./=(SIMD2<Double>,Double) mutating' 2 2 4 2
for op in '&' '|' '^' '&<<' '&>>' '&+' '&*' '&-'; do
    case "$op" in
        '&<<'|'&>>') before=9 ;;
        '&+'|'&*') before=127 ;;
        '&-') before=1 ;;
        *) before=5 ;;
    esac
    probe "Swift.SIMD3<Int8>.$op=(SIMD3<Int8>,Int8) mutating" 2 "$before" "$((before-1))" 2
done
probe 'Swift.SIMD2<Float16>.*(Float16,SIMD2<Float16>)' 1 -0.5 0.5 2
probe 'Swift.SIMD2<Float16>.-=(SIMD2<Float16>,Float16) mutating' 2 -0.5 0.5 2
probe 'Swift.SIMD2<Float16>.addProduct(SIMD2<Float16>,Float16,SIMD2<Float16>) mutating' 2 -0.5 0.5 2
probe 'Swift.SIMD2<Float16>.addingProduct(SIMD2<Float16>,SIMD2<Float16>,Float16)' 3 -0.5 0.5 2
for key in 'Swift.SIMD2<Float16>.squareRoot(SIMD2<Float16>)' 'Swift.SIMD2<Float16>.rounded(SIMD2<Float16>,FloatingPointRoundingRule)'; do
    refs=$(jq -ser --arg key "$key" '
        (map(select(."операция"=="Swift.SIMD2<Float16>.init(Float16,Float16)")) | first | ."аргументы"."сохранить") as $initial |
        map(select(."операция"==$key)) | if length==1 then [.[0]."аргументы"["1"],"@"+$initial] | @tsv
        else error("Неоднозначный вызов") end' "$input")
    read -r before after <<< "$refs"
    probe "$key" 1 "$before" "$after" 2
done
# Явные образцы не используют начальную позицию и шаг генератора.
jq -se '
    {"x":[99,2,3,4],"y":[1,99,3,4],"z":[1,2,99,4],"w":[1,2,3,99],
     "lowHalf":[64,65,3,4],"highHalf":[1,2,64,65],
     "evenHalf":[64,2,65,4],"oddHalf":[1,64,3,65]} as $expected |
    . as $all | [to_entries[] | select(.value."операция" | startswith("Swift.SIMD4<Int8>.") and endswith(" set")) |
        .key as $i | (.value."операция" | split(".")[2] | split("(")[0]) as $field |
        ($all[$i+1]."аргументы" | [.["1"],.["2"],.["3"],.["4"]] | map(tonumber)) as $actual |
        select($actual==$expected[$field] and .value."аргументы"["1"]==$all[$i+2]."аргументы"["1"]) |
        $field] | sort == ($expected | keys)' "$input" >/dev/null || exit 1
for field in x y z w; do
    probe "Swift.SIMD4<Int8>.$field(SIMD4<Int8>,Int8) set" 2 99 98 2
done
refs=$(jq -ser '
    [ .[] | select(."операция"=="Swift.SIMD2<Int8>.init(Int8,Int8)") | ."аргументы" ] |
    [first(.[] | select(.["1"]=="64" and .["2"]=="65")),
     first(.[] | select(.["1"]=="1" and .["2"]=="2"))] |
    map("@"+."сохранить") | @tsv' "$input")
read -r before after <<< "$refs"
for field in lowHalf highHalf evenHalf oddHalf; do
    probe "Swift.SIMD4<Int8>.$field(SIMD4<Int8>,SIMD2<Int8>) set" 2 "$before" "$after" 2
done
# Изменяем только ответ с диапазоном, оставляя входные данные и эталон неизменными.
key='Swift.SIMD2<Double>.indices(SIMD2<Double>)'
index=$(jq -ser --arg key "$key" '[to_entries[] | select(.value."операция"==$key)] |
    if length==1 then .[0].key else error("Неоднозначный диапазон") end' "$input")
id=$(jq -ser --argjson i "$index" '.[$i].id' "$input")
for backend in runtime swift; do
    if [[ $backend == runtime ]]; then commandLine=("$fum" --поток-нативных-вызовов)
    else commandLine=("$translation"); fi
    rc=0
    message=$("${commandLine[@]}" < "$input" |
        jq -c --arg id "$id" 'if .id==$id then
            if ."результат"=="[0,2]" then ."результат"="[0,1]" else error("Исходный диапазон") end
            else . end' |
        jq -cnS --arg backend "$backend" --slurpfile requests "$input" --slurpfile expected "$expected" \
            -f "$base/сверить-ответы.jq" 2>&1 >/dev/null) || rc=$?
    [[ $rc == 5 && $message == *": $backend $((index+1)) $id $key результат" ]] || {
        echo "Сбой проверки границы $backend ($rc) $message" >&2
        exit 1
    }
    echo "$backend $key $((index+1))"
done
