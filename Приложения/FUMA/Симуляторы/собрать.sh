#!/bin/bash
# Запуск из корня FUM. Машина fuma-kernel подготовлена и работает.
set -euo pipefail
b=Приложения/FUMA/Симуляторы
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
dir=.fum-sdk/linux
mkdir -p "$dir" .fum-sdk/bin
guest(){ limactl shell fuma-kernel "$@"; }
kernel(){ GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C "$PWD/Зависимости/linux" "$@"; }
oid=fa3ff5a9ce6f5ada4510bda0d8b891018a0be4b7
test "$(kernel rev-parse HEAD)" = "$oid"
test "$(kernel remote get-url origin)" = https://github.com/fum-lab/linux.git
test "$(kernel remote get-url upstream)" = https://github.com/gregkh/linux.git
COPYFILE_DISABLE=1 tar cf - -C "$src" КаталогAPI.swift ПотокНативныхВызовов.swift ФайлыAPI.swift | guest tar xf -
COPYFILE_DISABLE=1 tar cf - -C "$b" . | guest tar xf -
if ! guest test -d ядро;then
  kernel archive "$oid" | guest bash ядро.sh
fi
guest cat ядро/.config | cmp "$b/linux.config" -
guest cat ядро/arch/arm64/boot/Image >"$dir/Image"
echo "776921191685ca4d1cfccde69d5905aad3cd0cec238ef93f7edd199f9ece1125  $dir/Image" | shasum -a256 -c -
guest bash гость.sh
for f in linux-перевод.swift ЯдроAPI.swift вызовы.tsv;do guest cat "$f" | cmp "$b/$f" -;done
for f in fum.cpio.gz перевод.cpio.gz;do guest cat "$f" > "$dir/$f";done
swift build --product fum-linux
cp "$(swift build --show-bin-path)/fum-linux" .fum-sdk/bin/
codesign -s - -f --entitlements "$b/vz.plist" .fum-sdk/bin/fum-linux
bash "$b/проверить.sh" linux
