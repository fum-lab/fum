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
bash report.sh --unknown > ../usage 2>&1 || rc=$?
test "$rc" = 2
if compgen -G "./FUM-report-*" >/dev/null; then exit 1; fi
rc=0
bash report.sh > ../missing 2>&1 || rc=$?
test "$rc" = 73
first=$(sed -n '1s/^Log: //p' ../missing)
grep -Fx 'OFFICE FAIL stage=swift exit=73' "$first"
test "$(tail -1 "$first")" = 'FUM EXIT 73'
cp "$first" ../saved
unset -f swiftc
bash report.sh > ../log
second=$(sed -n '1s/^Log: //p' ../log)
test "$second" != "$first"
test "$(head -1 "$second")" = "$(uname -sm)"
test "$(tail -1 "$second")" = 'FUM EXIT 0'
grep -Fx "FUM OFFICE PASS $2" "$second"
grep -Fx 'FUM EXECUTOR unchanged=verified' "$second"
printf X >> snapshot.pack
if bash report.sh > ../bad 2>&1; then exit 1; fi
grep -Fx 'OFFICE FAIL stage=checksum exit=1' ../bad
cmp ../saved "$first"
test "$(tail -1 "$second")" = 'FUM EXIT 0'
echo "FUM OFFICE TEST PASS $2"
