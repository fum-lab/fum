#!/bin/bash
set -euo pipefail
script=$PWD/fum-check.sh
tmp=$(mktemp -d)
cd -P "$tmp"
git -C "$PWD" init -q -b fum-lab/fum/master
git -C "$PWD" -c user.name=Example -c user.email=example@example.invalid -c commit.gpgsign=false commit --allow-empty -qm sample
route() {
  local result
  result=$(bash "$script" --route)
  test "$result" = "$1"
}
reject() {
  local code=0
  bash "$script" --route >/dev/null 2>&1 || code=$?
  test "$code" = 3
}
reject
git -C "$PWD" remote add origin https://github.com/fum-lab/fum.git
route source
git -C "$PWD" remote set-url origin git@github.com:example/FUM.git
route executor
git -C "$PWD" branch -m example/fum/master
route executor
git -C "$PWD" remote set-url origin https://github.com/other/fum.git
reject
git -C "$PWD" remote set-url origin https://github.com/example/other.git
reject
git -C "$PWD" checkout -q --detach
reject
echo 'FUM ROUTES PASS'
