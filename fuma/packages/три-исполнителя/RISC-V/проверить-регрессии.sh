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
trap 'rm -f -- "$output/подмена.json" "$output/неизвестный-профиль.json"; rmdir -- "$output"' EXIT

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

profile=целые64-без-дробей
check_numeric_profile() {
    jq -e --arg profile "$profile" '
        [."шаги"[] | select(."оператор" == "вычислить-JSON")
            | ."аргументы"."граф"."числа"]
        | length > 0 and all(. == $profile)
    ' "$1" > /dev/null
}

historical="$own/деление-историческое.json"
[[ $(git -C "$repo" hash-object --no-filters "$historical") == 0e054262a5fd5826f8fc30c39e0103e7b6964796 ]]
check_numeric_profile "$historical"
historical_input='[-7,2,5]'
match '{"значение":"-1"}' "$(observe "$historical" "$historical_input")"
printf 'Историческое деление: -1\n'

jq -ce '."шаги"[0]."аргументы"."граф"."числа" = "контрольный-неизвестный-профиль"' \
    "$historical" > "$output/неизвестный-профиль.json"
status=0
rejected=$(printf '%s' "$historical_input" |
    "$probe" исполнить --определение "$output/неизвестный-профиль.json" --вход текст --профиль 2>&1) || status=$?
[[ $status == 1 ]]
jq -es '
    length == 2 and
    .[0]."стадия" == "загрузка" and .[0]."исход" == "успешно" and
    .[1] == {"код": "граф", "пояснение": "Неизвестная схема или числовой профиль графа"}
' <<< "$rejected" > /dev/null
printf 'Неизвестный числовой профиль отклонён до исполнения\n'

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
    check_numeric_profile "$graph"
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
