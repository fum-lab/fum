#!/bin/bash
set -euo pipefail

[[ $# == 1 && -n $1 ]]
instance=$1
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
path=fuma/packages/диапазоны-fumos/определение.json
lowering="$root/Приложения/FUMA/Симуляторы/ARM64"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

git -C "$root" show "e9f05b297f3df199cf60263abfed5f2cbd128f49:$path" > "$scratch/old.json"
git -C "$root" show "4a0b79a5c4f8ab7295b0887d3d24dcb9bac65205:$path" > "$scratch/new.json"
for role in old new; do
    if [[ $role == old ]]; then key=до; else key=после; fi
    jq -ce --arg key "$key" '
        . as $corpus | [."случаи"[] |
            {"вход": ($corpus."основа" + ."добавить"), "ожидание": $corpus."исходы"[.[$key]]}]
    ' "$package/границы-ожидания.json" > "$scratch/$role-cases.json"
    node "$lowering/выпустить-граф-json-a64.mjs" "$scratch/$role.json" "$scratch/$role-cases.json" > "$scratch/$role.c"
done
node "$lowering/выпустить-граф-json-a64.mjs" "$scratch/old.json" "$scratch/new-cases.json" > "$scratch/negative.c"
cp "$lowering/граф-json-a64.h" "$scratch/"
cat > "$scratch/main.c" <<'C'
#include <stdio.h>
extern int fuma_check_graph(void);
int main(void) {
    const int result = fuma_check_graph();
    puts(result == 0 ? "FUMA:OK" : "FUMA:NO");
    return result;
}
C

tar -C "$scratch" -cf - old.c new.c negative.c main.c граф-json-a64.h |
    limactl shell "$instance" -- bash -c '
        set -euo pipefail
        [[ $(uname -sm) == "Linux aarch64" ]]
        directory=$(mktemp -d)
        trap '\''rm -rf -- "$directory"'\'' EXIT
        cd "$directory"
        tar -xf -
        for role in old new negative; do
            cc -O2 -Wall -Wextra -Werror main.c "$role.c" -o "$role"
            file -b "$role" | grep -E "ELF 64-bit.*ARM aarch64"
            result=0
            actual=$(./"$role") || result=$?
            if [[ $role == negative ]]; then
                [[ $result == 3 && $actual == FUMA:NO ]]
            else
                [[ $result == 0 && $actual == FUMA:OK ]]
            fi
            printf "%s: %s (%s)\n" "$role" "$actual" "$result"
        done
    '
