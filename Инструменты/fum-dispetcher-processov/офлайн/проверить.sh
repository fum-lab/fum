#!/bin/bash
set -euo pipefail
umask 077
here=$(cd -P "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
test -d "$1"
if bash "$here/собрать.sh" "$1" 0000000000000000000000000000000000000000 "$tmp"; then exit 1; fi
test -z "$(ls -A "$tmp")"
bash "$here/собрать.sh" "$1" "$2" "$tmp"
if bash "$here/собрать.sh" "$1" "$2" "$tmp"; then exit 1; fi
mkdir "$tmp/with space"
unzip -q "$tmp/FUM-office-$2.zip" -d "$tmp/with space"
cd "$tmp/with space/FUM-office-$2"
swiftc() { echo UNEXPECTED_SWIFT >&2; return 73; }
export -f swiftc
bash check.sh --verify-only > ../preflight 2>&1 || { cat ../preflight; exit 1; }
grep -Fx "FUM OFFICE VERIFIED $2" ../preflight
if grep -Eq 'UNEXPECTED_SWIFT|PASS' ../preflight; then exit 1; fi
for arg in --unknown '--verify-only extra'; do
  rc=0
  bash check.sh $arg > ../usage 2>&1 || rc=$?
  test "$rc" = 2
done
rc=0
bash check.sh > ../missing 2>&1 || rc=$?
test "$rc" = 73
grep -Fx 'OFFICE FAIL stage=swift exit=73' ../missing
unset -f swiftc
bash check.sh > ../log
test "$(tail -1 ../log)" = "FUM OFFICE PASS $2"
grep -Fx 'FUM EXECUTOR unchanged=verified' ../log
printf X >> snapshot.pack
if bash check.sh > ../bad 2>&1; then exit 1; fi
grep -Fx 'OFFICE FAIL stage=checksum exit=1' ../bad
echo "FUM OFFICE TEST PASS $2"
