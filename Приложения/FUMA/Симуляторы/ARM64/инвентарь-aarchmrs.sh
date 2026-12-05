#!/bin/bash
# Печатает сводку AARCHMRS. Входные материалы Arm остаются вне Git.
set -euo pipefail
[[ $# == 1 && -d "$1" ]] || exit 2
cd "$1"
shasum -a 256 -c - >&2 <<'HASHES'
633259000ffd3da32900bd0c0c1beae4a9eea7095c278f74d62a00c846b41187  Features.json
a1ad2c6538a47cd97d8762791ac5af88bce1d5f6aff096c9b77aef853e76acfe  Instructions.json
5bd76c3c3ce90322eb4fd179675dafe82df2fd1cb789beee516e5b29c471b874  Registers.json
HASHES
jq -ne --slurpfile features Features.json --slurpfile instructions Instructions.json --slurpfile registers Registers.json '
  def counts(key): group_by(key) | map({"категория": (.[0] | key), "записей": length});
  [$features[0].parameters[].name] as $parameters |
  [$instructions[0].instructions[] | select(.name == "A64")] as $a64 |
  if ($a64 | length) != 1 or ($parameters | length) != ($parameters | unique | length) then
    error("Неоднозначный инвентарь AARCHMRS")
  else {
    "источник": "b8b6041da4f27c5fd8974532ac8a0c40a5405450",
    "выпуск": $features[0]._meta.version.ref,
    "версияСхемы": $features[0]._meta.version.schema,
    "параметрыАрхитектуры": ($parameters | length),
    "параметрыFEAT": ([$parameters[] | select(startswith("FEAT_"))] | length),
    "деревоA64": ([$a64[0] | recurse(.children[]?)] | counts(._type)),
    "записиРегистров": ($registers[0] | counts(.state))
  } end
'
