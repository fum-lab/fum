#!/bin/bash
set -euo pipefail
b=Приложения/FUMA/Симуляторы
d=.fum-sdk/linux-7.3.7
tools=.fum-sdk/linux-build
(cd "$tools" && shasum -a256 -c комплект.sha256)
mkdir -p "$d/payload"
gl(){ GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C "$PWD/Зависимости/linux/ядро" "$@"; }
test "$(gl remote get-url origin)" = https://github.com/fum-lab/linux.git
test "$(gl remote get-url upstream)" = https://github.com/gregkh/linux.git
oid=c75c928bb4af01748aa107d9fb254e7ac79c49a9
test "$(gl rev-parse 'v7.3.7^{commit}')" = "$oid"
gl archive "$oid" | gzip -1 > "$d/payload/input"
cp "$b/самосборка/program" "$d/payload/program"
chmod +x "$d/payload/program"
cp "$b/ядро.sh" "$d/payload/kernel.sh"
cp "$b/таблица.awk" "$d/payload/abi.awk"
echo 7.3.7 > "$d/payload/target"
{ cat .fum-sdk/linux-build/комплект.cpio.gz; (cd "$d/payload";printf '%s\n' program kernel.sh abi.awk target input | /usr/bin/cpio -o -H newc |gzip -1); } > "$d/сборка.cpio.gz"
.fum-sdk/bin/fum-linux .fum-sdk/linux/Image "$d/сборка.cpio.gz" --собрать-ядро >"$d/console"
grep -q '^FUMA:OK' "$d/console" || {tail -10 "$d/console"|cut -c1-125;exit 1;}
tool=.fum-sdk/bin/fum-linux
if test -e "$d/Image";then
  "$tool" --принять-7.3.7 6.12.120 < "$d/console" | cmp "$d/Image" -
else
  (set -C; "$tool" --принять-7.3.7 6.12.120 < "$d/console" > "$d/Image")
fi
"$tool" "$d/Image" "$d/сборка.cpio.gz" --собрать-ядро > "$d/rebuilt"
bash "$b/linux-7.3.7/проверить.sh"
