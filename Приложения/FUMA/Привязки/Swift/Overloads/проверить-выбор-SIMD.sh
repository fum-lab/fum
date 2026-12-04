#!/bin/bash
set -euo pipefail

[[ $# -le 1 ]] || exit 2
plan=${1:-Приложения/FUMA/Привязки/Swift/Overloads/сопоставление.json}
sdk=$(xcrun --sdk macosx --show-sdk-version)
[[ $sdk = 27.3 ]] || exit 2
target=arm64-apple-macos27.3
compiler=$(xcrun --sdk macosx swiftc --version)
digest=$(shasum -a 256 "$plan")

cases=$(jq -ce '
    .["ключи"] | to_entries |
    map(select((.value | length>1) and
        (.key | test("^Swift[.]SIMD[0-9]+<[^>]+>[.]init[(](repeating:|lowHalf:)")))) |
    if length==0 then error("В сопоставлении нет многозначных конструкторов SIMD") else . end
' "$plan")

source=$(jq -er '
    to_entries[] | .key as $index | .value.key |
    if contains(".init(repeating:") then
        (capture("^Swift[.](?<vector>SIMD[0-9]+<[A-Za-z0-9]+>)[.]init[(]repeating:(?<scalar>[A-Za-z0-9]+)[)]$") //
            error("Неизвестная сигнатура повторения")) as $type |
        "public func probe\($index)(_ value: \($type.scalar)) -> \($type.vector) { \($type.vector)(repeating: value) }"
    else
        (capture("^Swift[.](?<vector>SIMD[0-9]+<[A-Za-z0-9]+>)[.]init[(]lowHalf:(?<low>SIMD[0-9]+<[A-Za-z0-9]+>),highHalf:(?<high>SIMD[0-9]+<[A-Za-z0-9]+>)[)]$") //
            error("Неизвестная сигнатура соединения половин")) as $type |
        "public func probe\($index)(_ low: \($type.low), _ high: \($type.high)) -> \($type.vector) { \($type.vector)(lowHalf: low, highHalf: high) }"
    end
' <<<"$cases")

references=$(printf '%s\n' "$source" |
    xcrun --sdk macosx swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -target "$target" -module-name FUMASIMDOverloads -emit-silgen -o - - |
    awk '
        /^\/\/ probe[0-9]+\(/ { name=$2; sub(/[(].*/, "", name); sub(/^probe/, "", name) }
        /^}/ { name="" }
        name!="" && / = function_ref @/ {
            for (i=1;i<NF;i++) if ($i=="function_ref") {
                ref=$(i+1); sub(/^@/, "", ref); print name "\t" ref
            }
        }
    ' |
    jq -Rcs 'split("\n") | map(select(length>0) | split("\t") | {index:(.[0]|tonumber), symbol:.[1]})')

printf '%s\n' "$cases" "$references" |
jq -es --arg sha "${digest%% *}" --arg sdk "$sdk" --arg target "$target" --arg compiler "$compiler" '
    # В графе указан инициализатор, а функция выделения памяти в SIL заканчивается на fC.
    def allocator:
        split("::SYNTHESIZED::")[0] | sub("^s:"; "$s") | sub("cfc$"; "cfC");
    .[0] as $cases | .[1] as $refs |
    if ($refs | map(.index) | sort) != [range(0; $cases|length)]
    then error("В SIL требуется одна ссылка для каждого вызова") else . end |
    ($refs | INDEX(.index|tostring)) as $byIndex |
    ($cases | to_entries | map(
        .value as $case | $byIndex[(.key|tostring)].symbol as $symbol |
        ($case.value | map(select(allocator==$symbol))) as $matching |
        if ($matching|length) != 1 then error("Не выбран единственный кандидат для " + $case.key)
        else {"ключ":$case.key, "кандидат":$matching[0], sil:$symbol} end
    )) as $selected |
    {"схема":"fum.выбор-перегрузок-SIMD.1","sdk":$sdk,"цель":$target,"компилятор":$compiler,
     "сопоставлениеSHA256":$sha,"конструкторов":($selected|length),"выбор":$selected}
'
