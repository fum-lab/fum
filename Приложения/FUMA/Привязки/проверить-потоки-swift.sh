#!/bin/bash
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd -P)
spec="$base/Swift/потоки.json"
suite="$base/Swift"
fail() { echo "Swift API: $1" >&2; exit 2; }
if [[ ${1:-} == --состав ]]; then
    [[ $# == 2 ]] || fail 'нужен каталог потоков'
    suite=$2
else
    [[ $# == 1 && -x $1 && -f $1 ]] || fail 'нужен путь к fum'
fi
groups=$(jq -er '."группы" | select(has("Swift")) | keys_unsorted[]' "$spec") || fail 'состав'
shopt -s nullglob
for item in "$suite"/*/{проверка.jsonl,ожидание.jsonl,перевод.swift}; do
    dir=${item%/*}
    name=${dir##*/}
    [[ $name != Swift ]] && jq -e --arg key "$name" '."группы"|has($key)' "$spec" >/dev/null || fail "$name"
done
inputs=()
while IFS= read -r name; do
    [[ $name =~ ^[A-Za-z_][A-Za-z_0-9]*$ ]] || fail "$name"
    dir="$suite/$name"
    if [[ $name == Swift ]]; then dir="$suite"; fi
    for path in "$dir"/{проверка.jsonl,ожидание.jsonl,перевод.swift}; do
        [[ -s $path && -f $path ]] || fail "$name — нет ${path##*/}"
    done
    jq -ne --arg key "$name" --slurpfile spec "$spec" --slurpfile q "$dir/проверка.jsonl" \
        --slurpfile a "$dir/ожидание.jsonl" '
        ($q|length)>0 and ($q|length)==($a|length) and
        [($q|length), ($a|map(select(has("ошибка")))|length)] == $spec[0]."группы"[$key] and
        all($q[]; (."операция"|type)=="string" and ."операция"!="")' >/dev/null || fail "$name — состав вызовов или отказов"
    jq -ne --slurpfile q "$dir/проверка.jsonl" --slurpfile a "$dir/ожидание.jsonl" '
        ($q | map(.id)) as $ids |
        all($ids[]; type=="string" and length>0) and
        ($ids | unique | length)==($ids | length) and $ids==($a | map(.id))
    ' >/dev/null || fail "$name — идентификаторы вызовов и ответов"
    inputs+=("$dir/проверка.jsonl")
done <<< "$groups"
if command -v sha256sum >/dev/null; then
    hash=(sha256sum)
else
    hash=(shasum -a 256)
fi
actual=$(jq -acs --slurpfile spec "$spec" '
    map(."операция") | unique |
    if length==$spec[0]."ключей" then . else error("число ключей") end
' "${inputs[@]}" | "${hash[@]}") || fail 'число ключей'
expected=$(jq -er '."sha256Ключей" | select(test("^[0-9a-f]{64}$"))' "$spec") || fail 'нет отпечатка ключей'
[[ ${actual%% *} == "$expected" ]] || fail 'состав ключей'
echo "Swift: проверен состав ${#inputs[@]} потоков"
if [[ $1 == --состав ]]; then exit 0; fi
bash "$base/проверить-сверку-эффектов.sh"
while IFS= read -r name; do
    args=(Swift)
    if [[ $name != Swift ]]; then args+=("$name"); fi
    bash "$base/проверить-перевод.sh" "$1" "${args[@]}" </dev/null
done <<< "$groups"
