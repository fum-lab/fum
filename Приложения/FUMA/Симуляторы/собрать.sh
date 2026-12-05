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
graph=$(guest mktemp -d /dev/shm/fum-linux-build.XXXXXX)
guest mkdir "$graph/swift-tmp"
swiftc="$(guest realpath ./swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin)/swiftc"
# Сверяем общий выпуск с публичными графами гостевого комплекта Swift.
bindings=Приложения/FUMA/Привязки
guest mkdir "$graph/swift-symbols"
extract_swift_graph() {
  local module=$1 source copy digest
  source="$graph/swift-symbols/$module.symbols.json"
  copy="$glibc/$module-linux.symbols.json"
  guest env TMPDIR="$graph/swift-tmp" "$(dirname "$swiftc")/swift-symbolgraph-extract" \
    -target aarch64-unknown-linux-gnu -minimum-access-level public -module-name "$module" \
    -module-cache-path "$graph/swift-tmp/cache" -output-dir "$graph/swift-symbols"
  guest cat "$source" > "$copy"
  jq -e --arg module "$module" '
    .module.name == $module and .module.platform.architecture == "aarch64" and
    .module.platform.operatingSystem.name == "linux" and .module.platform.environment == "gnu"
  ' "$copy" >/dev/null
  digest=$(shasum -a 256 "$copy" | awk '{print $1}')
  printf '%s  %s\n' "$digest" "$source" | guest sha256sum --strict -c -
  guest rm -- "$source"
}

verify_graph_bindings() {
  local module=$1 release=$2 card=$3 entry=$4 file=$5
  shift 5
  "$generator" "$@" --точка-подключения "$entry" \
    "$bindings/$release/$card" "$glibc/$module-linux.symbols.json" > "$glibc/$file"
  cmp "$bindings/$release/$file" "$glibc/$file"
  printf '%s: привязки из графа Linux совпали\n' "$file"
}

extract_swift_graph Swift
verify_graph_bindings Swift Swift/Целые-Linux-ARM64 Карточка-сдвигов.md \
  подключитьОбычныеСдвиги Сдвиги.swift --цель arm64-apple-macos27.3
extract_swift_graph FoundationEssentials
verify_graph_bindings FoundationEssentials Foundation/Data-Linux-ARM64 Карточка.md подключитьDataLinux Data.swift
verify_graph_bindings FoundationEssentials Foundation/Date-Linux-ARM64 Карточка-интервалов.md подключитьИнтервалыDate ИнтервалыDate.swift

verify_graph_bindings FoundationEssentials Foundation/URLComponents-Linux-ARM64 Карточка.md подключитьURLComponentsLinux URLComponents.swift
verify_graph_bindings FoundationEssentials Foundation/URLComponents-Linux-ARM64 Шаблоны.md подключитьСпискиШаблоновURL СпискиШаблонов.swift --цель arm64-apple-macos27.3
guest bash -s -- "$swiftc" / "$graph/unistd" < "$b/граф-glibc.sh"
guest cat "$graph/unistd/Glibc.symbols.json" > "$glibc/Glibc.symbols.json"
"$generator" --точка-подключения подключитьLinux "$b/Glibc.md" "$glibc/Glibc.symbols.json" > "$glibc/ЯдроAPI.swift"
cmp "$glibc/ЯдроAPI.swift" "$b/ЯдроAPI.swift"
releases=$(jq -ce -f "$b/проверить-выпуски-linux.jq" "$b/выпуски-linux.json")
platform_files=()
while IFS= read -r file; do
  platform_files+=("Приложения/FUMA/Привязки/$file")
done < <(printf '%s\n' "$releases" | jq -r '.[] | .["каталог"] as $dir |
  (.["исходники"] - [.["выборка"]["файл"]])[] | $dir + "/" + .')
if (("${#platform_files[@]}" > 0)); then
  "$generator" --сверить-дубликаты-sdk Приложения/FUMA/Привязки/Библиотеки \
    '{"FoundationEssentials":"Foundation"}' "${platform_files[@]}" > "$glibc/сверка-дубликатов.json"
  if ! jq -e '.["совпадают"] | length == 0' "$glibc/сверка-дубликатов.json" >/dev/null; then
    jq -r '.["совпадают"][]' "$glibc/сверка-дубликатов.json" >&2
    echo 'Возьмите совпадающие регистрации из общей библиотеки' >&2
    exit 1
  fi
fi
release_root="$graph/выпуски"
guest mkdir "$release_root"
printf '%s\n' "$releases" | guest tee "$release_root/список.json" >/dev/null
files=()
while IFS= read -r file; do
  files+=("$file")
done < <(printf '%s\n' "$releases" | jq -r '
  [.[] | ."каталог" as $dir |
    (((."исходники" - [."выборка"."файл"]) + ."файлы" + [."проверка"])[] | $dir + "/" + .),
    ."дополнительно"[]] | unique[]')
COPYFILE_DISABLE=1 tar cf - -C Приложения/FUMA/Привязки -- "${files[@]}" |
  guest tar xf - -C "$release_root"
while IFS=$'\t' read -r selection_dir module entry keys file namespace; do
  selection="$glibc/$file"
  "$generator" --выборка-библиотеки-sdk Приложения/FUMA/Привязки/Библиотеки "$module" "$entry" \
    "Приложения/FUMA/Привязки/$selection_dir/$keys" "$namespace" > "$selection"
  guest tee "$release_root/$selection_dir/$file" < "$selection" >/dev/null
done < <(printf '%s\n' "$releases" | jq -r '.[] | select(has("выборка")) |
  [.["каталог"], (.["выборка"] | .["модуль"], .["подключение"], .["ключи"], .["файл"], (.["пространствоКлючей"] // .["модуль"]))] | @tsv')
guest env TMPDIR="$graph/swift-tmp" bash гость.sh --проверенные-привязки "$release_root"
verified=0
while IFS= read -r release; do
  checker=$(jq -r '."каталог" + "/" + ."проверка"' <<< "$release")
  name=$(jq -r '."имя"' <<< "$release")
  title=$(jq -r '."надпись"' <<< "$release")
  count=$(guest env TMPDIR="$graph/swift-tmp" bash "$release_root/$checker" "$swiftc" ./fum "$graph/результат-$name" </dev/null)
  verified=$((verified + 1))
  printf '%s: %s сверенных ответов у каждого исполнителя\n' "$title" "$count"
done < <(printf '%s\n' "$releases" | jq -c '.[]')
[[ "$verified" -eq "$(jq length <<< "$releases")" ]] || {
  echo 'Выполнены не все проверки выпусков Linux' >&2
  exit 1
}
bash "$b/проверить-glibc.sh" "$generator" "$swiftc" "$(guest realpath ./fum)"

for f in linux-перевод.swift ЯдроAPI.swift вызовы.tsv;do guest cat "$f" | cmp "$b/$f" -;done
for f in fum.cpio.gz перевод.cpio.gz;do guest cat "$f" > "$dir/$f";done
swift build --product fum-linux
cp "$(swift build --show-bin-path)/fum-linux" .fum-sdk/bin/
codesign -s - -f --entitlements "$b/vz.plist" .fum-sdk/bin/fum-linux
bash "$b/проверить.sh" linux
