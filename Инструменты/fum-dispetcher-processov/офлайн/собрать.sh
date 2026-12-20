#!/bin/bash
set -euo pipefail
umask 077
export GIT_NO_REPLACE_OBJECTS=1 GIT_NO_LAZY_FETCH=1 GIT_OPTIONAL_LOCKS=0
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_COMMON_DIR
here=$(cd -P "$(dirname "$0")" && pwd)
source_dir=$(cd -P "${1:?Укажите каталог клона FUMA}" && pwd)
oid=${2:?Укажите проверенный полный SHA}
dest=$(cd -P "${3:?Укажите существующий каталог выдачи}" && pwd)
name="FUM-office-$oid"
[[ $oid =~ ^[0-9a-f]{40}$ && $# == 3 ]] || exit 2
git_source() { git -C "$source_dir" "$@"; }
test "$(git_source remote get-url --all origin)" = https://github.com/fum-lab/fuma.git
test "$(git_source rev-parse --verify "$oid^{commit}")" = "$oid"
test "$(git_source cat-file -t "$oid:fum-check.sh")" = blob
test ! -e "$dest/$name.zip"
tmp=$(mktemp -d "$dest/.office.XXXXXXXX")
mkdir "$tmp/$name"
cd "$tmp/$name"
# Только дерево и выбранный коммит. Не переносим индекс, reflog и настройки клона.
{
  echo "$oid"
  git_source rev-parse "$oid^{tree}"
  git_source ls-tree -r -t "$oid" | awk '$2!="commit"{print $3}'
} | LC_ALL=C sort -u | git_source pack-objects --stdout > snapshot.pack
sed "s/@OID@/$oid/g" "$here/check.sh.in" > check.sh
sed "s/@OID@/$oid/g" "$here/README.txt.in" > README.txt
cp "$here/report.sh" .
cp "$here/../../../FUM-REPORT.md" .
if command -v sha256sum >/dev/null; then
  sha256sum snapshot.pack check.sh report.sh FUM-REPORT.md README.txt > SHA256.txt
else
  shasum -a 256 snapshot.pack check.sh report.sh FUM-REPORT.md README.txt > SHA256.txt
fi
cd "$tmp"
COPYFILE_DISABLE=1 zip -q -0 -X kit.zip "$name"/*
ln kit.zip "$dest/$name.zip"
rm kit.zip "$name"/{snapshot.pack,check.sh,report.sh,README.txt,FUM-REPORT.md,SHA256.txt}
rmdir "$name"
cd "$dest"
rmdir "$tmp"
echo "$dest/$name.zip"
