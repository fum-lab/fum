#!/bin/bash
set -euo pipefail

зависимостиELF() {
    local LC_ALL=C
    export LC_ALL
    local executable=$1 loader=/lib/ld-linux-aarch64.so.1 interpreter libraries
    interpreter=$(readelf -lW "$executable" | sed -n 's/^ *\[Requesting program interpreter: \(.*\)\]$/\1/p') || return
    [[ $interpreter == "$loader" ]] || { echo "Неожиданный загрузчик ELF: $executable" >&2; return 1; }
    libraries=$(/usr/bin/env -i LC_ALL=C "$loader" --list "./$executable" | awk '
        NF==1 && $1~/^\(0x[0-9a-f]+\)$/ {next}
        NF==2 && $1=="linux-vdso.so.1" && $2~/^\(0x[0-9a-f]+\)$/ {next}
        NF==2 && $1=="/lib/ld-linux-aarch64.so.1" && $2~/^\(0x[0-9a-f]+\)$/ {next}
        NF==4 && $1~/^[A-Za-z0-9_+.-]+\.so(\.[A-Za-z0-9_.-]+)?$/ && $2=="=>" &&
            $3~/^\// && $4~/^\(0x[0-9a-f]+\)$/ {print "lib/aarch64-linux-gnu/" $1 "\t" $3; next}
        {print "Не удалось разрешить зависимость ELF: " $1 > "/dev/stderr"; exit 1}
    ' | sort -u) || return
    [[ -n $libraries ]] || return 1
    printf '%s\t%s\n' "${loader#/}" "$loader"
    printf '%s\n' "$libraries"
}

размерЗависимостей() {
    while IFS=$'\t' read -r target source; do
        [[ -f $source ]] || return 1
        stat -Lc %s "$source" || return
    done <<< "$1" | awk '{bytes+=$1} END {printf "%.0f\n",bytes}'
}

if [[ $# == 1 && $1 != --проверенные-привязки ]]; then
  case "$1" in
    --значения-Swift|--значения-Foundation)
      module=${1#--значения-}; dir="образы-Values-$module"; input="$module/Values"; compiled="перевод-$module" ;;
    --кортежи) dir=образы; input=Swift; compiled=перевод-кортежей ;;
    --полная-разрядность) dir=образы-FullWidth; input=Swift/FullWidth; compiled=перевод-полной-разрядности ;;
    --перегрузки) dir=образы-Overloads; input=Swift/Overloads; compiled=перевод-перегрузок ;;
    --весь-foundation) dir=образы-Foundation-Full; input=.; compiled=перевод ;;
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
  if [[ $1 == --весь-foundation ]]; then
    libraries_fum=$(зависимостиELF fum)
    libraries_translation=$(зависимостиELF "$compiled")
    extra_fum=$(размерЗависимостей "$libraries_fum")
    extra_translation=$(размерЗависимостей "$libraries_translation")
    bytes=$(( bytes + extra_fum + extra_translation ))
  fi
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
    if [[ $1 == --весь-foundation ]]; then
      libraries=$libraries_translation
      if [[ $exe == fum ]]; then libraries=$libraries_fum; fi
      mkdir -p "$tree/lib/aarch64-linux-gnu"
      entries+=(lib lib/aarch64-linux-gnu)
      files=()
      while IFS=$'\t' read -r target source; do
        [[ ! -e "$tree/$target" ]] || { echo "Повтор библиотеки: $target" >&2; exit 1; }
        install -m 755 "$source" "$tree/$target"
        files+=("$target")
      done <<< "$libraries"
      (cd "$tree"
       sha256sum "${files[@]}" > libraries.sha256
       touch -d @0 lib lib/aarch64-linux-gnu "${files[@]}" libraries.sha256)
      entries+=("${files[@]}" libraries.sha256)
    fi
    (cd "$tree"
     touch -d @0 dev proc empty init input program
     printf '%s\n' "${entries[@]}" |
       cpio -o -H newc --owner=0:0 --reproducible | gzip -n -1) >"$dir/${exe%%-*}.cpio.gz"
  done
  (cd "$dir" && sha256sum fum.cpio.gz перевод.cpio.gz >SHA256SUMS)
  exit
fi
checked=()
case "${1:-}" in
  --проверенные-привязки)
    [[ $# == 2 && "$2" == /* ]]
    release_root=$2
    releases=$(jq -ce -f проверить-выпуски-linux.jq "$release_root/список.json")
    while IFS= read -r release; do
      directory="$release_root/$(jq -r '."каталог"' <<< "$release")"
      definition=$(jq -r '."определение"' <<< "$release")
      (cd "$directory"; sha256sum --strict -c SHA256SUMS)
      checked+=(-D "$definition")
      while IFS= read -r file; do
        checked+=("$directory/$file")
      done < <(jq -r '."исходники"[]' <<< "$release")
    done < <(printf '%s\n' "$releases" | jq -c '.[] | select(."определение" != null)')
    ;;
  "") test "$#" = 0 ;;
  *) exit 2 ;;
esac
bash таблица.sh
swiftc=./swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -static-executable)
"$swiftc" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION main.swift ПривязкиAPI.swift Минимум.swift КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ЯдроAPI.swift ФайлыAPI.swift ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift -D FUMA_PORTABLE ПереносимыеТипы.swift "${checked[@]}" -o fum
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
