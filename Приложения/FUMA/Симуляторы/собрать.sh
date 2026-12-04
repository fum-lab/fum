#!/bin/bash
# Запуск из корня FUM. Машина fuma-kernel подготовлена и работает.
set -euo pipefail
b=Приложения/FUMA/Симуляторы
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
dir=.fum-sdk/linux
case "${1:-}" in ""|--проверить-ядро) ;; *) exit 2;; esac
guest(){ limactl shell fuma-kernel "$@"; }
k="$PWD/Зависимости/linux/ядро"
test -e "$k/.git" || { echo "Подключите том и проверьте подмодуль Linux" >&2; exit 1; }
kernel(){ GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 git -C "$k" "$@"; }
test "$(kernel rev-parse --show-toplevel)" = "$k"
test -f "$k/include/uapi/linux/netfilter/xt_CONNMARK.h"
test -f "$k/include/uapi/linux/netfilter/xt_connmark.h"
[[ ! "$k/include/uapi/linux/netfilter/xt_CONNMARK.h" -ef "$k/include/uapi/linux/netfilter/xt_connmark.h" ]]
oid=fa3ff5a9ce6f5ada4510bda0d8b891018a0be4b7
test "$(kernel rev-parse HEAD)" = "$oid"
test "$(kernel remote get-url origin)" = https://github.com/fum-lab/linux.git
test "$(kernel remote get-url upstream)" = https://github.com/gregkh/linux.git
if test "${1:-}" = --проверить-ядро; then
  kernel ls-files -z | perl -0ne '
    chomp;
    @st = lstat("Зависимости/linux/ядро/" . $_);
    die "Missing path" unless @st;
    if (exists $seen{lc $_}) {
      die "Case collision" if $seen{lc $_} == $st[1];
      ++$pairs;
    }
    $seen{lc $_} = $st[1];
    ++$count;
    END { die "Tree mismatch" unless $count == 86738 && $pairs == 13; }
  '
  kernel diff --quiet HEAD --
  echo "Linux $oid OK"
  exit 0
fi
mkdir -p "$dir" .fum-sdk/bin
portable=$(bash "$b/проверить.sh" --подготовить-foundation)
COPYFILE_DISABLE=1 tar cf - -C "$PWD/$portable" ПереносимыеТипы.swift -C "$PWD/$src" КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ФайлыAPI.swift ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift | guest tar xf -
COPYFILE_DISABLE=1 tar cf - -C "$b" . | guest tar xf -
if ! guest test -d ядро;then
  kernel archive "$oid" | guest bash ядро.sh
fi
guest cat ядро/.config | cmp "$b/linux.config" -
guest cat ядро/arch/arm64/boot/Image >"$dir/Image"
echo "776921191685ca4d1cfccde69d5905aad3cd0cec238ef93f7edd199f9ece1125  $dir/Image" | shasum -a256 -c -
swift build --product фум-привязки
generator="$(swift build --show-bin-path)/фум-привязки"
glibc=$(mktemp -d "$PWD/$dir/glibc.XXXXXX")
graph=$(guest mktemp -d)
swiftc="$(guest realpath ./swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin)/swiftc"
guest bash -s -- "$swiftc" / "$graph/unistd" < "$b/граф-glibc.sh"
guest cat "$graph/unistd/Glibc.symbols.json" > "$glibc/Glibc.symbols.json"
"$generator" --точка-подключения подключитьLinux "$b/Glibc.md" "$glibc/Glibc.symbols.json" > "$glibc/ЯдроAPI.swift"
cmp "$glibc/ЯдроAPI.swift" "$b/ЯдроAPI.swift"
integers=Приложения/FUMA/Привязки/Swift/Целые-Linux-ARM64
guest mkdir -p целые-linux
COPYFILE_DISABLE=1 tar cf - -C "$integers" Модуль0.swift Подключение.swift SHA256SUMS ключи.json примеры.jq проверить.sh |
  guest tar xf - -C целые-linux
data=Приложения/FUMA/Привязки/Foundation/Data-Linux-ARM64
guest mkdir -p data-linux
COPYFILE_DISABLE=1 tar cf - -C "$data" Data.swift примеры.jq SHA256SUMS |
  guest tar xf - -C data-linux
uuid=Приложения/FUMA/Привязки/Foundation/UUID-Linux-ARM64
guest mkdir -p uuid-linux
COPYFILE_DISABLE=1 tar cf - -C "$uuid" UUID.swift примеры.jq SHA256SUMS проверить.sh |
  guest tar xf - -C uuid-linux
guest bash гость.sh --проверенные-привязки
uuid_count=$(guest bash uuid-linux/проверить.sh "$swiftc" ./fum "$graph/результат-uuid")
printf 'UUID Foundation: %s сверенных ответов у каждого исполнителя\n' "$uuid_count"
integers_count=$(guest bash целые-linux/проверить.sh "$swiftc" ./fum "$graph/результат-целых")
printf 'Целые Swift: %s сверенных ответов у каждого исполнителя\n' "$integers_count"
guest mkdir "$graph/проверка-данных"
COPYFILE_DISABLE=1 tar cf - -C "$(dirname "$data")" \
  Data-Linux-ARM64/примеры.jq Data-Linux-ARM64/проверить.sh Base64/проверка.jsonl Base64/ожидание.jsonl |
  guest tar xf - -C "$graph/проверка-данных"
data_count=$(guest bash "$graph/проверка-данных/Data-Linux-ARM64/проверить.sh" "$swiftc" ./fum "$graph/результат-данных")
printf 'Data и Base64: %s сверенных ответов у каждого исполнителя\n' "$data_count"
dates=Приложения/FUMA/Привязки/Foundation/Values
guest mkdir "$graph/проверка-дат"
COPYFILE_DISABLE=1 tar cf - -C "$dates" даты.jq проверить-даты.sh |
  guest tar xf - -C "$graph/проверка-дат"
dates_count=$(guest bash "$graph/проверка-дат/проверить-даты.sh" "$swiftc" ./fum "$graph/результат-дат")
printf 'Даты Foundation: %s сверенных ответов у каждого исполнителя\n' "$dates_count"
for f in linux-перевод.swift ЯдроAPI.swift вызовы.tsv;do guest cat "$f" | cmp "$b/$f" -;done
for f in fum.cpio.gz перевод.cpio.gz;do guest cat "$f" > "$dir/$f";done
swift build --product fum-linux
cp "$(swift build --show-bin-path)/fum-linux" .fum-sdk/bin/
codesign -s - -f --entitlements "$b/vz.plist" .fum-sdk/bin/fum-linux
bash "$b/проверить.sh" linux
