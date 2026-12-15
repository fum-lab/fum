#!/bin/bash
# Мост сборки. В stdout попадают только проверенные SHA-256 по порядку.
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1
state=${1:?Каталог состояния}
cycle=${2:?Каталог эталонов}
manifest=${3:?Список SHA-256 приложения}
db="$state/память.git"
ref=refs/heads/fumos
tip=$(git -C "$db" rev-parse --verify "$ref")
[[ $(git -C "$db" rev-list --count "$tip") == 3 ]] || exit 1
[[ $(git -C "$db" rev-list --count --merges "$tip") == 0 ]] || exit 1
git -C "$db" fsck --strict >&2
digests=()
for name in meter-start meter-six next-reference; do
    version="$tip~$((2-${#digests[@]})):cycle.raw"
    git -C "$db" cat-file blob "$version" | cmp - "$cycle/$name.raw" >&2
    sum=$(git -C "$db" cat-file blob "$version" | shasum -a 256)
    digests+=("${sum%% *}")
done
printf '%s\n' "${digests[@]}" | cmp - "$manifest" >&2
git -C "$db" cat-file blob "$tip:cycle.raw" | cmp - "$state/цикл.raw" >&2
[[ $(git -C "$db" rev-parse --verify "$ref") == "$tip" ]] || exit 1
printf '%s\n' "${digests[@]}"
