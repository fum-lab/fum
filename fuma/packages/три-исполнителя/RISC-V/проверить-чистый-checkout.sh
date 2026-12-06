#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

if [[ $# != 1 || ! $1 =~ ^[0-9a-f]{40}$ ]]; then
    printf '%s\n' 'Передайте полный ожидаемый OID коммита.' >&2
    exit 2
fi
head=$(git -C "$repo" rev-parse HEAD)
if [[ $head != "$1" ]]; then
    printf 'Ожидался OID %s, получен %s\n' "$1" "$head" >&2
    exit 1
fi
status=$(git -C "$repo" status --porcelain=v1 --untracked-files=all --ignored=matching)
if [[ -n $status ]]; then
    printf 'Checkout содержит изменения или продукты прежнего прогона:\n%s\n' "$status" >&2
    exit 1
fi

printf 'OID %s\n' "$head"
printf 'Платформа %s %s\n' "$(uname -s)" "$(uname -m)"
git --version
swift --version
jq --version
bash "$own/проверить-регрессии.sh"

if [[ $(git -C "$repo" rev-parse HEAD) != "$head" ]] ||
    [[ -n $(git -C "$repo" status --porcelain=v1 --untracked-files=all) ]]; then
    printf '%s\n' 'Прогон изменил срез исходников.' >&2
    exit 1
fi
