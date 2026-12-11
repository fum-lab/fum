#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && -x $1 ]] || exit 2
probe=$1
source_dir=$(cd "$(dirname "$0")" && pwd -P)
snapshot="$source_dir/образец-экспорта-ttf.json"
snapshot_hash=sha256:e4aec82ce200f892ca547cd856ae2af92d4f11fdf16db28f65f545c2aa0a4bf0
graph_hash=sha256:278e16846812fa40def39fcc121f256bb13bba8aa86005bd048139097d177c1c
scratch=$(mktemp -d)
trap 'rm -f -- "$scratch/первый.ttf" "$scratch/второй.ttf" "$scratch/отказ.ttf"; rmdir -- "$scratch"' EXIT

export_font() {
    "$probe" экспорт-ttf "$source_dir" "$1" "$2" "$3" < "$snapshot"
}
first=$(export_font "$snapshot_hash" "$graph_hash" "$scratch/первый.ttf")
second=$(export_font "$snapshot_hash" "$graph_hash" "$scratch/второй.ttf")
cmp "$scratch/первый.ttf" "$scratch/второй.ttf"
[[ $first == sha256:6304b38bc41828d3bdf6387ebefd90eb4090de85771467a99485d487b9888d28 ]]
[[ $first == "$second" && $first == "sha256:$(shasum -a 256 "$scratch/первый.ttf" | cut -d ' ' -f 1)" ]]

if export_font "$graph_hash" "$graph_hash" "$scratch/отказ.ttf"; then exit 1; fi
[[ ! -e "$scratch/отказ.ttf" ]]
if export_font "$snapshot_hash" "$snapshot_hash" "$scratch/отказ.ttf"; then exit 1; fi
[[ ! -e "$scratch/отказ.ttf" ]]
if export_font "$snapshot_hash" "$graph_hash" "$scratch/первый.ttf"; then exit 1; fi
cmp "$scratch/первый.ttf" "$scratch/второй.ttf"
printf 'Два независимых выпуска TTF совпали, три отказа проверены. %s\n' "$first"
