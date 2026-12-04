#!/bin/bash
set -euo pipefail
if [[ $# == 1 ]]; then
  case "$1" in
    --значения-Swift|--значения-Foundation)
      module=${1#--значения-}; dir="образы-Values-$module"; input="$module/Values"; compiled="перевод-$module" ;;
    --кортежи) dir=образы; input=Swift; compiled=перевод-кортежей ;;
    --полная-разрядность) dir=образы-FullWidth; input=Swift/FullWidth; compiled=перевод-полной-разрядности ;;
    --перегрузки) dir=образы-Overloads; input=Swift/Overloads; compiled=перевод-перегрузок ;;
    --текст) dir=образы-Text; input=Swift/Text; compiled=перевод-текста ;;
    --utf16) dir=образы-UTF16; input=Swift/UTF16; compiled=перевод-utf16 ;;
    --sequence) dir=образы-Sequence; input=Swift/Sequence; compiled=перевод-sequence ;;
    --collection) dir=образы-Collection; input=Swift/Collection; compiled=перевод-collection ;;
    --edits) dir=образы-Edits; input=Swift/Edits; compiled=перевод-edits ;;
    --dictionary) dir=образы-Dictionary; input=Swift/Dictionary; compiled=перевод-dictionary ;;
    --optional) dir=образы-Optional; input=Swift/Optional; compiled=перевод-optional ;;
    --mutation) dir=образы-Mutation; input=Swift/Mutation; compiled=перевод-mutation ;;
    --set) dir=образы-Set; input=Swift/Set; compiled=перевод-set ;;
    --переносимые-типы) dir=образы-Portable; input=Foundation/Portable; compiled=перевод-типов ;;
    --запись-свойств) dir=образы-Запись; input=Foundation/Portable/Запись; compiled=перевод-записи ;;
    --время) dir=образы-Время; input=Foundation/Portable/Время; compiled=перевод-времени ;;
    --ресурс) dir=образы-Ресурс; input=Foundation/Portable/Ресурс; compiled=перевод-ресурса ;;
    *) exit 2 ;;
  esac
  test "$(uname -m)" = aarch64
  test -x fum && test -x "$compiled"
  # Нужны оба распакованных дерева и два архива. Проверяем до первого mkdir.
  bytes=$(( $(stat -c %s fum) + $(stat -c %s "$compiled") + 2 * $(stat -c %s "$input/проверка.jsonl") ))
  need=$(( 2 * bytes + 32 * 1024 * 1024 ))
  free=$(df -Pk . | awk 'NR==2 {print $4}')
  if [[ ! "$free" =~ ^[0-9]+$ ]] || (( free * 1024 < need )); then
    echo "Для сборки $dir требуется не меньше $need свободных байт" >&2
    exit 1
  fi
  umask 022
  mkdir "$dir"
  # При прямой компоновке GCC оставляет случайное имя объекта в таблице символов init.
  gcc -c init.S -o "$dir/init.o"
  gcc -static -nostdlib "$dir/init.o" -o "$dir/init"
  for exe in fum "$compiled"; do
    tree="$dir/$exe"
    mkdir -p "$tree"/{dev,proc,empty}
    install -m 755 "$dir/init" "$tree/init"
    entries=(dev proc empty init input program)
    if [[ $1 == --значения-* ]]; then
      bash значения.sh поток . linux "$module" проверка > "$tree/input"
      chmod 644 "$tree/input"
    elif [[ $1 == --запись-свойств ]]; then
      # Ресурс существует только внутри отдельного initramfs. Ядро сохраняет его mtime.
      jq -c 'if .id=="4" or .id=="10" then .["аргументы"]["1"]=("/fixture"|tojson) else . end' \
        "$input/проверка.jsonl" > "$tree/input"
      printf 'FUMA\n' > "$tree/fixture"
      touch -m -d @978393600 "$tree/fixture"
      entries+=(fixture)
    else
      install -m 644 "$input/проверка.jsonl" "$tree/input"
      if [[ $1 == --ресурс ]]; then
        resource=FUMA-resource-419c.txt
        install -m 644 "$input/$resource" "$tree/$resource"
        touch -d @0 "$tree/$resource"
        entries+=("$resource")
      fi
    fi
    strip -o "$tree/program" "$exe"
    chmod 755 "$tree/program"
    (cd "$tree"
     touch -d @0 dev proc empty init input program
     printf '%s\n' "${entries[@]}" |
       cpio -o -H newc --owner=0:0 --reproducible | gzip -n -1) >"$dir/${exe%%-*}.cpio.gz"
  done
  (cd "$dir" && sha256sum fum.cpio.gz перевод.cpio.gz >SHA256SUMS)
  exit
fi
test "$#" = 0
bash таблица.sh
swiftc=./swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -static-executable)
"$swiftc" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION main.swift ПривязкиAPI.swift Минимум.swift КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ЯдроAPI.swift ФайлыAPI.swift ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift -D FUMA_PORTABLE ПереносимыеТипы.swift -o fum
./fum --перевести-вызовы-в-swift <linux-вход >linux-перевод.swift
"$swiftc" "${flags[@]}" linux-перевод.swift -o перевод
gcc -static -nostdlib init.S -o init
mkdir -p fs/{dev,proc,empty}
cp init fs/init
cp linux-вход fs/input
for exe in fum перевод; do
  strip -o fs/program "$exe"
  (cd fs; printf '%s\n' dev proc empty init input program | cpio -o -H newc --owner=0:0 |gzip -1) > "$exe.cpio.gz"
done
