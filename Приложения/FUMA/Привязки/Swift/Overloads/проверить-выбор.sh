#!/bin/bash
set -euo pipefail
export LC_ALL=C

dir=Приложения/FUMA/Привязки/Swift/Overloads
case "${1:-}" in
    --пробы)
        [[ $# == 3 ]] || exit 2
        mode=probes
        shift
        ;;
    --linux)
        [[ $# == 4 && -x $4 && $(uname -s) == Linux && $(uname -m) == aarch64 ]] || exit 2
        mode=linux
        swiftc=$4
        target=aarch64-unknown-linux-gnu
        platform=Glibc
        sdk=
        sdk_args=()
        hash=(sha256sum)
        shift
        ;;
    *)
        [[ $# == 0 || $# == 2 || $# == 3 ]] || exit 2
        mode=apple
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
        sdk_args=(-sdk "$(xcrun --sdk "$sdk_name" --show-sdk-path)")
        swiftc=$(xcrun --sdk "$sdk_name" --find swiftc)
        platform=Darwin
        hash=(shasum -a 256)
        ;;
esac
plan=$(cat "${1:-$dir/сопоставление.json}" && printf .)
translation=$(cat "${2:-$dir/все.swift}" && printf .)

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
        print "import Foundation\nimport Swift"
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

if [[ $mode == probes ]]; then printf '%s\n' "$source"; exit; fi

compiler=$("$swiftc" --version)
plan_sha=$(printf %s "${plan%.}" | "${hash[@]}")
translation_sha=$(printf %s "${translation%.}" | "${hash[@]}")
probes_sha=$(printf '%s\n' "$source" | "${hash[@]}")
references=$(printf 'import %s\n%s\n' "$platform" "$source" |
    "$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        ${sdk_args[@]+"${sdk_args[@]}"} -target "$target" -module-name FUMASwiftOverloads -emit-silgen -o - - |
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
    --arg sdk "$sdk" --arg target "$target" --arg compiler "$compiler" \
    --arg mode "$mode" --arg probes "${probes_sha%% *}" '
    # В графе указан инициализатор, а функция выделения памяти в SIL заканчивается на fC.
    def sil_name:
        split("::SYNTHESIZED::")[0] | sub("^s:"; "$s") | sub("cfc$"; "cfC");
    .[0] as $cases | .[1] as $refs |
    if ($refs | map(.index) | sort) != [range(0; $cases|length)]
    then error("В SIL требуется одна ссылка для каждого вызова") else . end |
    ($refs | INDEX(.index|tostring)) as $byIndex |
    if $mode == "linux" then
        {"схема":"fum.выбор-перегрузок-Swift-Linux.1","цель":$target,"компилятор":$compiler,
         "сопоставлениеSHA256":$plan,"переводSHA256":$translation,"пробыSHA256":$probes,
         "проверено":($cases|length),"выбор":($cases|to_entries|map(
             {"ключ":.value.key, sil:$byIndex[(.key|tostring)].symbol}))}
    else
    ($cases | to_entries | map(
        .value as $case | $byIndex[(.key|tostring)].symbol as $symbol |
        ($case.value | map(select(sil_name==$symbol))) as $matching |
        if ($matching|length) != 1 then error("Не выбран единственный кандидат для " + $case.key)
        else {"ключ":$case.key, "кандидат":$matching[0], sil:$symbol} end
    )) as $selected |
    {"схема":"fum.выбор-перегрузок-Swift.1","sdk":$sdk,"цель":$target,"компилятор":$compiler,
     "сопоставлениеSHA256":$plan,"переводSHA256":$translation,
     "проверено":($selected|length),"выбор":$selected}
    end
'
