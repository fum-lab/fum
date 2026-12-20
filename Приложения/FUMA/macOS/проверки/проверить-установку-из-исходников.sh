#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
mac=$(cd -P "$(dirname "$0")/.." && pwd)
installer="$mac/script/установить-редактор.sh"
revision=$(git -C "$mac" rev-parse --verify HEAD)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd -P "$work"
mkdir previous
printf 'keep\n' > previous/marker
ln -s missing link
for path in relative "$PWD/previous" "$PWD/link" "$PWD/missing/new"; do
    code=0
    bash "$installer" "$path" >out 2>err || code=$?
    [[ $code == 2 && ! -s out && -s err ]] || { cat err >&2; exit 1; }
done
[[ $(cat previous/marker) == keep && -L link && ! -e missing && ! -e relative ]] || exit 1
destination="$PWD/Локальная сборка"
bash "$installer" "$destination" >out
app="$destination/FUMA.app"
printf '%s\n' "$app" | cmp - out
[[ $(cat "$app/Contents/Resources/Ревизия-Git.txt") == "$revision" ]]
bash "$mac/проверки/проверить-первый-запуск.sh" "$app"
printf 'FUMA LOCAL INSTALL PASS %s\n' "$revision"
