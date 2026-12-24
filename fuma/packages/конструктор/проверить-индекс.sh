#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../.." && pwd -P)
here="$root/Приложения/FUMA/Симуляторы/ARM64"
kernel_dir=$here
llvm=${FUMA_LLVM:-/opt/homebrew/opt/llvm/bin}
vz=${FUMA_VZ:-"$root/.fum-sdk/голая-машина-arm64/vz"}
link=("${FUMA_LLD:-$llvm/ld.lld}")
if [[ -z ${FUMA_LLD:-} && ! -x ${link[0]} ]]; then link=("${ANDROID_HOME:-$HOME/Library/Android/sdk}/build-tools/36.0.0/lld"); fi
if [[ ${link[0]##*/} == lld ]]; then link+=(-flavor gnu); fi
profile=()
source "$here/граф-vz.sh.inc"
d=$(mktemp -d "$root/.build/index-vz.XXXXXXXX")
trap 'rm -rf -- "$d"' EXIT
cd "$d"
src="$root/fuma/packages/конструктор/заменить-индекс"
node - "$src" > cases.json <<'END'
const read = ext => JSON.parse(require("fs").readFileSync(process.argv[2] + ext, "utf8"))
const cases = read(".json").cases
const vars = read(".fuma").шаги[0].аргументы.граф.переменные
const [a,b] = vars.map(v => v.значение)
require("assert").deepStrictEqual(cases[0], {вход:[a,0,1], ожидание:[true,b]})
cases[0].вход[0] = a
console.log(JSON.stringify(cases))
END
node "$here/выпустить-граф-json-a64.mjs" "$src.fuma" cases.json > graph.c
run_guest_check index fuma_check_graph
