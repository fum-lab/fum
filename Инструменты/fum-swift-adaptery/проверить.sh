#!/bin/bash
# Git-адаптер. Разрешения читает только из доверенной исходной ревизии.
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
root=$(cd -P "$(dirname "$0")/../.." && pwd)
repo() { git -C "$root" "$@"; }
list=Инструменты/fum-swift-adaptery/допуск.json
base=$(repo rev-parse --verify "${2:-HEAD}^{commit}")
empty='{"версия":1,"адаптеры":[]}'
if repo cat-file -e "$base:$list" 2>/dev/null; then
    policy=$(repo show "$base:$list")
else
    policy=$empty
fi
printf '%s\n' "$policy" | jq -e '."версия" == 1 and (."адаптеры" | type == "array" and all(.[];
    (."путь" | endswith(".swift")) and (."граница" | length > 0) and
    (."согласование" | length > 0) and (."sha256" | test("^[0-9a-f]{64}$"))))' >/dev/null
work=$(mktemp -d)
trap 'unlink "$work/files"; rmdir "$work"' EXIT
mode=${1:-изменения}
case "$mode" in
    изменения)
        repo diff --no-renames --name-only -z --diff-filter=ACMRTUXB "$base" -- '*.swift' > "$work/files"
        repo ls-files -z --others --exclude-standard -- '*.swift' >> "$work/files" ;;
    индекс)
        repo diff --cached --no-renames --name-only -z --diff-filter=ACMRTUXB "$base" -- '*.swift' > "$work/files" ;;
    все)
        repo ls-files -z --cached --others --exclude-standard -- '*.swift' > "$work/files" ;;
    *) exit 2 ;;
esac
if [[ "$mode" == индекс ]]; then
    if repo cat-file -e ":$list" 2>/dev/null; then candidate=$(repo show ":$list"); else candidate=$empty; fi
else
    [[ -f "$root/$list" && ! -L "$root/$list" ]] || exit 2
    candidate=$(cat "$root/$list")
fi
if ! jq -es --argjson trusted "$policy" 'length == 1 and .[0] == $trusted' <<< "$candidate" >/dev/null; then
    echo "SWIFT: изменение допуска требует отдельного согласования с пользователем" >&2
    exit 2
fi
allowed=$(jq '."адаптеры"|length' <<< "$policy")
count=0
while IFS= read -r -d '' path; do
    if (( allowed > 0 )); then
        if [[ "$mode" == индекс ]]; then
            [[ $(repo ls-files -s -- "$path" | cut -c1-3) == 100 ]] || exit 2
            digest=$(repo show ":$path" | shasum -a 256 | cut -d' ' -f1)
        else
            [[ -f "$root/$path" && ! -L "$root/$path" ]] || exit 2
            digest=$(shasum -a 256 < "$root/$path" | cut -d' ' -f1)
        fi
        if jq -e --arg p "$path" --arg h "$digest" 'any(."адаптеры"[]; ."путь" == $p and .sha256 == $h)' <<< "$policy" >/dev/null; then continue; fi
    fi
    printf 'SWIFT:НЕТ-ДОПУСКА %s\n' "$path" >&2
    count=$((count+1))
done < "$work/files"
printf 'Swift без согласования: %d\n' "$count"
[[ $count == 0 ]]
