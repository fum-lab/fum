#!/bin/bash
# Запуск из корня FUM. Подготовленный комплект нужен, запущенная Ubuntu не нужна.
set -euo pipefail
b=Приложения/FUMA/Симуляторы
d=.fum-sdk/linux-build
test -s "$d/комплект.cpio.gz"
(cd "$d" && shasum -a256 -c комплект.sha256)
bash "$b/собрать.sh" --проверить-ядро
mkdir -p "$d/payload"
GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C "$PWD/Зависимости/linux/ядро" archive fa3ff5a9ce6f5ada4510bda0d8b891018a0be4b7 | gzip -1 > "$d/payload/input"
cp "$b/самосборка/program" "$d/payload/program"
chmod +x "$d/payload/program"
cp "$b/ядро.sh" "$d/payload/kernel.sh"
cp "$b/linux.config" "$d/payload/config"
{ cat "$d/комплект.cpio.gz";(cd "$d/payload";printf '%s\n' program config kernel.sh input | /usr/bin/cpio -o -H newc | gzip -1); } > "$d/сборка.cpio.gz"
.fum-sdk/bin/fum-linux .fum-sdk/linux/Image "$d/сборка.cpio.gz" --собрать-ядро > "$d/console"
bash "$b/самосборка/проверить-возврат.sh"
.fum-sdk/bin/fum-linux --принять-образ < "$d/console" > "$d/Image"
bash "$b/linux.sh" linux --самосборка
