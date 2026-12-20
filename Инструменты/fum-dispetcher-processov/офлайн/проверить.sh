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
bash check.sh > ../log
test "$(tail -1 ../log)" = "FUM OFFICE PASS $2"
grep -Fx 'FUM EXECUTOR unchanged=verified' ../log
printf X >> snapshot.pack
if bash check.sh > ../bad 2>&1; then exit 1; fi
grep -Fx 'OFFICE FAIL stage=checksum exit=1' ../bad
echo "FUM OFFICE TEST PASS $2"
