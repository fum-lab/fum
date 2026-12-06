#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
graphs=$(cd "$own/.." && pwd -P)
repo=$(cd "$graphs/../../.." && pwd -P)
build="$repo/.fum-sdk/граф-три-исполнителя"
fixture_path=fuma/packages/три-исполнителя/RISC-V/регрессии.json
case "${1:-}" in
    "") [[ $# == 0 ]]; fixture="HEAD:$fixture_path" ;;
    --индекс) [[ $# == 1 ]]; fixture=":$fixture_path" ;;
    *) exit 2 ;;
esac
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
catalog=$(git -C "$repo" show "$fixture" | jq -ce 'select(type == "array" and length > 0) | .[]')
if [[ -n ${FUMA_REGRESSION_PROBE:-} ]]; then
    probe=$FUMA_REGRESSION_PROBE
    [[ $probe == /* && -x $probe ]]
    build=$(dirname "$probe")
else
    swift build --package-path "$repo/Прототипы/память-структурирующих-операторов" \
        --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
    probe="$build/debug/FUMStructuringOperatorMemoryProbe"
fi
output=$(mktemp -d "$build/rv64-regressions.XXXXXXXX")
trap 'rm -- "$output/подмена.json"; rmdir -- "$output"' EXIT

observe() {
    local graph=$1 input=$2 answer
    if answer=$(printf '%s' "$input" | "$probe" исполнить --определение "$graph" --вход текст 2>&1); then
        jq -ce '{"значение": (."результат"."значение" | strings)}' <<< "$answer"
    else
        [[ $? == 1 ]] || { printf '%s\n' "$answer" >&2; return 2; }
        jq -ce '{"код": (."код" | strings)}' <<< "$answer"
    fi
}

match() {
    local result
    result=$(jq -cn --argjson expected "$1" --argjson observed "$2" '[$expected, $observed]' |
        "$probe" исполнить --определение "$own/сверка-регрессии.json" --вход текст |
        jq -er '."результат"."значение" | strings') || return 2
    case "$result" in
        true) return 0 ;;
        false) return 1 ;;
        *) return 2 ;;
    esac
}

jq -ce 'walk(if . == "умножить" then "сложить" else . end)' \
    "$graphs/программа.json" > "$output/подмена.json"
checked=0
mutation=0
while IFS= read -r row; do
    name=$(jq -er '."граф" | strings | select(test("^[а-яё][а-яё-]*$"))' <<< "$row")
    input=$(jq -ce '."вход" | select(type == "array" and length == 3)' <<< "$row")
    expected=$(jq -ce '."ожидание" | select(type == "object" and length == 1)
        | select((."значение" // ."код") | type == "string")' <<< "$row")
    graph="$graphs/ARM64/$name.json"
    [[ $name != программа ]] || graph="$graphs/программа.json"
    observed=$(observe "$graph" "$input")
    if ! match "$expected" "$observed"; then
        printf '%s %s\nожидание %s\nнаблюдение %s\n' "$name" "$input" "$expected" "$observed" >&2
        exit 1
    fi
    checked=$((checked + 1))

    if [[ $name == программа && $input == '[2,3,4]' ]]; then
        changed=$(observe "$output/подмена.json" "$input")
        status=0
        match "$expected" "$changed" || status=$?
        [[ $status == 1 && $changed == '{"значение":"9"}' ]]
        printf 'Подмена отклонена\nожидание %s\nнаблюдение %s\n' "$expected" "$changed"
        mutation=$((mutation + 1))
    fi
done <<< "$catalog"
[[ $checked -gt 0 && $mutation == 1 ]]
printf 'RV64: %d хостовых регрессий и %d контрольная подмена\n' "$checked" "$mutation"
