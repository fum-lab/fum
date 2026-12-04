#!/bin/bash
set -euo pipefail
export LC_ALL=C

[[ $# -eq 0 || $# -eq 2 || $# -eq 3 ]] || exit 2
dir=Приложения/FUMA/Привязки/Swift/Overloads
target=${3:-arm64-apple-macos27.3}
case "$target" in
    arm64-apple-macos27.3) sdk_name=macosx ;;
    arm64-apple-ios27.3) sdk_name=iphoneos ;;
    arm64-apple-ios27.3-simulator) sdk_name=iphonesimulator ;;
    arm64-apple-tvos27.3) sdk_name=appletvos ;;
    arm64-apple-tvos27.3-simulator) sdk_name=appletvsimulator ;;
    arm64-apple-watchos27.3) sdk_name=watchos ;;
    arm64-apple-watchos27.3-simulator) sdk_name=watchsimulator ;;
    arm64-apple-xros27.3) sdk_name=xros ;;
    arm64-apple-xros27.3-simulator) sdk_name=xrsimulator ;;
    *) echo "Цель вне профилей Apple SDK 27.3: $target" >&2; exit 2 ;;
esac
sdk=$(xcrun --sdk "$sdk_name" --show-sdk-version)
[[ $sdk = 27.3 ]] || exit 2
sdk_path=$(xcrun --sdk "$sdk_name" --show-sdk-path)
swiftc=$(xcrun --sdk "$sdk_name" --find swiftc)
compiler=$("$swiftc" --version)
plan=$(cat "${1:-$dir/сопоставление.json}" && printf .)
translation=$(cat "${2:-$dir/все.swift}" && printf .)
plan_sha=$(printf %s "${plan%.}" | shasum -a 256)
translation_sha=$(printf %s "${translation%.}" | shasum -a 256)

cases=$(printf %s "${plan%.}" | jq -ce '
    .["ключи"] | to_entries | map(select(.value|length>1)) |
    if length==0 then error("В сопоставлении нет неоднозначных ключей") else . end
')
source=$({
    printf '%s\n' "$cases" | jq -r 'to_entries[] | [.key,.value.key] | @tsv' &&
    printf '%s\n' -- &&
    printf %s "${translation%.}"
} | awk -F '\t' '
    BEGIN {
        print "import Darwin\nimport Foundation\nimport Swift"
        print "@MainActor @inline(never) private func observe<T>(_ value: T) {}"
    }
    $0=="--" { translation=1; next }
    !translation { probe[$2]=$1; next }
    /^ +try выполнить(Изменение|Ожидание)?\(&память, "/ {
        expression=$0
        sub(/^[^"]*"/, "", expression)
        key=expression
        sub(/".*$/, "", key)
        if (key in probe) {
            if (++seen[key]!=1 || expression !~ /", .+\)$/) {
                print "Неоднозначное выражение перевода для " key > "/dev/stderr"
                exit 1
            }
            sub(/^[^"]*", /, "", expression)
            sub(/\)$/, "", expression)
            print "@MainActor public func probe" probe[key] "() { observe(" expression ") }"
        }
    }
    END {
        missing=0
        for (key in probe) if (!seen[key]) {
            if (++missing==1) print "Отсутствует выражение перевода для " key > "/dev/stderr"
        }
        if (missing) exit 1
    }
')

references=$(printf '%s\n' "$source" |
    "$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -sdk "$sdk_path" -target "$target" -module-name FUMASwiftOverloads -emit-silgen -o - - |
    awk '
        /^\/\/ closure #1 in probe[0-9]+\(\)$/ {
            name=$NF; sub(/\(\)$/, "", name); sub(/^probe/, "", name)
        }
        /^}/ { name="" }
        name!="" && / = function_ref @/ {
            for (i=1;i<NF;i++) if ($i=="function_ref") {
                ref=$(i+1); sub(/^@/, "", ref); print name "\t" ref
            }
        }
    ' |
    jq -Rcs 'split("\n") | map(select(length>0) | split("\t") | {index:(.[0]|tonumber), symbol:.[1]})')

printf '%s\n' "$cases" "$references" |
jq -es --arg plan "${plan_sha%% *}" --arg translation "${translation_sha%% *}" \
    --arg sdk "$sdk" --arg target "$target" --arg compiler "$compiler" '
    # В графе указан инициализатор, а функция выделения памяти в SIL заканчивается на fC.
    def sil_name:
        split("::SYNTHESIZED::")[0] | sub("^s:"; "$s") | sub("cfc$"; "cfC");
    .[0] as $cases | .[1] as $refs |
    if ($refs | map(.index) | sort) != [range(0; $cases|length)]
    then error("В SIL требуется одна ссылка для каждого вызова") else . end |
    ($refs | INDEX(.index|tostring)) as $byIndex |
    ($cases | to_entries | map(
        .value as $case | $byIndex[(.key|tostring)].symbol as $symbol |
        ($case.value | map(select(sil_name==$symbol))) as $matching |
        if ($matching|length) != 1 then error("Не выбран единственный кандидат для " + $case.key)
        else {"ключ":$case.key, "кандидат":$matching[0], sil:$symbol} end
    )) as $selected |
    {"схема":"fum.выбор-перегрузок-Swift.1","sdk":$sdk,"цель":$target,"компилятор":$compiler,
     "сопоставлениеSHA256":$plan,"переводSHA256":$translation,
     "проверено":($selected|length),"выбор":$selected}
'
