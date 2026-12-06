#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
dir=.fum-sdk/linux
b=Приложения/FUMA/Симуляторы
backend=${1:-linux}
case "$backend" in linux|qemu) ;; *) exit 2;;esac
image="$dir/Image"
case "${2:-}" in
  --самосборка) image=.fum-sdk/linux-build/Image; cmp "$dir/Image" "$image";;
  --7.3.7) image=.fum-sdk/linux-7.3.7/Image
           echo "b43d5ee4d367ba13c1b9344eb07da8a0c9a3d3c7e9fe59c76bb4ebca6bedf85d  $image" | shasum -a256 -c -;;
  "") ;;
  *) exit 2;;
esac
test "$#" -le 3
expected="$b/linux-эталон"
foundation=false
ramfs=false
case "${3:-}" in
  --целые)
    ramfs=true
    dir="${FUMA_INTEGER_INITRAMFS_DIR:-$dir/Целые}"
    api=Приложения/FUMA/Привязки/Swift/Целые-Linux-ARM64
    (cd "$api" && awk '$2 == "примеры.jq" || $2 == "ключи.json"' SHA256SUMS | shasum -a 256 -c -)
    if [[ ${2:-} != --7.3.7 ]]; then
      echo "776921191685ca4d1cfccde69d5905aad3cd0cec238ef93f7edd199f9ece1125  $image" | shasum -a 256 -c -
    fi
    (cd "$dir" && shasum -a 256 fum.cpio.gz перевод.cpio.gz | cmp SHA256SUMS -)
    integerCases=$(jq -cn -f "$api/примеры.jq")
    printf '%s\n' "$integerCases" | jq -sS 'map(select(.["штатныйКортеж"] != true and .["операция"] != "освободить-значение") | .["операция"]) | unique' |
      cmp "$api/ключи.json" -
    integerInput=$(printf '%s\n' "$integerCases" | jq -c 'del(.["результат"], .["ошибка"], .["сбой"], .["штатныйКортеж"])')
    integerExpected=$(printf '%s\n' "$integerCases" | jq -cS 'del(.["операция"], .["аргументы"], .["штатныйКортеж"])')
    for archive in fum перевод; do
      tar -xOf "$dir/$archive.cpio.gz" ./input | cmp - <(printf '%s\n' "$integerInput")
    done
    ;;
  --весь-foundation|--foundation-с-дополнениями)
    foundation=true
    ramfs=true
    test "${2:-}" = --7.3.7 || exit 2
    dir="$dir/Foundation-Full"
    api=Приложения/FUMA/Привязки/Foundation/Выпуск-Linux
    expected="$api/ожидание.jsonl"
    foundationExpected=$(patch -s -F0 -o - "$expected" < "$api/ожидание-Linux.diff")
    foundationInputs=("$api/проверка.jsonl")
    if [[ $3 == --foundation-с-дополнениями ]]; then
      dir=".fum-sdk/linux/Foundation-Additions-Full"
      foundationExpected+=$'\n'$(cat "$api/Дополнения/ожидание.jsonl")
      foundationInputs+=("$api/Дополнения/проверка.jsonl")
    fi
    (cd "$dir" && shasum -a 256 fum.cpio.gz перевод.cpio.gz | cmp SHA256SUMS -)
    for archive in fum перевод; do
      tar -xOf "$dir/$archive.cpio.gz" input | cmp - <(cat "${foundationInputs[@]}")
    done
    ;;
  --значения-Swift|--значения-Foundation)
    test "${2:-}" = --7.3.7 || exit 2
    module=${3#--значения-}
    dir="$dir/Values-$module"
    values(){ bash "$b/значения.sh" "$1" Приложения/FUMA/Привязки linux "${@:2}"; }
    count=$(values поток "$module" ожидание | wc -l | tr -d ' ')
    values поток "$module" проверка > /dev/null
    (cd "$dir" && shasum -a 256 fum.cpio.gz перевод.cpio.gz | cmp SHA256SUMS -)
    for archive in fum перевод; do
      tar -xOf "$dir/$archive.cpio.gz" input | values сверить "$module" проверка
    done
    ;;
  --кортежи|--полная-разрядность|--перегрузки|--весь-swift|--текст|--utf16|--sequence|--collection|--edits|--dictionary|--optional|--mutation|--set|--переносимые-типы|--запись-свойств|--ресурс|--время)
    api=Приложения/FUMA/Привязки/Swift
    case "$3" in
      --кортежи) dir="$dir/Swift"; count=362 ;;
      --полная-разрядность) dir="$dir/FullWidth"; api="$api/FullWidth"; count=324 ;;
      --перегрузки) dir="$dir/Overloads"; api="$api/Overloads"; count=39 ;;
      --весь-swift) dir="$dir/Overloads-FullSwift"; api="$api/Overloads"; count=39 ;;
      --текст) dir="$dir/Text"; api="$api/Text"; count=58 ;;
      --utf16) dir="$dir/UTF16"; api="$api/UTF16"; count=42 ;;
      --sequence) dir="$dir/Sequence-v3"; api="$api/Sequence"; count=864 ;;
      --collection) dir="$dir/Collection"; api="$api/Collection"; count=354 ;;
      --edits) dir="$dir/Edits-v2"; api="$api/Edits"; count=192 ;;
      --dictionary) dir="$dir/Dictionary"; api="$api/Dictionary"; count=260 ;;
      --optional) dir="$dir/Optional"; api="$api/Optional"; count=447 ;;
      --mutation) dir="$dir/Mutation"; api="$api/Mutation"; count=705 ;;
      --set) dir="$dir/Set"; api="$api/Set"; count=644 ;;
      --переносимые-типы) dir="$dir/Portable-v9"; api=Приложения/FUMA/Привязки/Foundation/Portable; count=412 ;;
      --запись-свойств) dir="$dir/Запись-v4"; api=Приложения/FUMA/Привязки/Foundation/Portable/Запись; count=13 ;;
      --время) dir="$dir/Время-v2"; api=Приложения/FUMA/Привязки/Foundation/Portable/Время; count=707 ;;
      --ресурс) dir="$dir/Ресурс-v3"; api=Приложения/FUMA/Привязки/Foundation/Portable/Ресурс; count=16 ;;
    esac
    expected="$api/ожидание.jsonl"
    test "$(wc -l <"$expected")" -eq "$count"
    if [[ $3 == --перегрузки || $3 == --весь-swift ]]; then
      overloadsExpected=$(bash "$api/сверить-linux.sh" --ожидание)
    fi
    if test "${2:-}" != --7.3.7; then
      echo "776921191685ca4d1cfccde69d5905aad3cd0cec238ef93f7edd199f9ece1125  $image" | shasum -a256 -c -
    fi
    (cd "$dir" && shasum -a 256 fum.cpio.gz перевод.cpio.gz | cmp SHA256SUMS -)
    for archive in fum перевод; do
      if [[ $3 == --запись-свойств ]]; then
        tar -xOf "$dir/$archive.cpio.gz" fixture | cmp - <(printf 'FUMA\n')
        tar -xOf "$dir/$archive.cpio.gz" input |
          jq -c 'if .id=="4" or .id=="10" then
            if .["аргументы"]["1"]!=("/fixture"|tojson) then error("Путь вне стенда")
            else .["аргументы"]["1"]=("/dev/null/fum"|tojson) end
          else . end' | cmp "$api/проверка.jsonl" -
      else
        tar -xOf "$dir/$archive.cpio.gz" input | cmp "$api/проверка.jsonl" -
        if [[ $3 == --ресурс ]]; then
          tar -xOf "$dir/$archive.cpio.gz" FUMA-resource-419c.txt | cmp "$api/FUMA-resource-419c.txt" -
        fi
      fi
    done
    ;;
  "") ;;
  *) exit 2 ;;
esac
сверитьОтветы(){
  if [[ ${3:-} == --целые ]]; then
    cmp - <(printf '%s\n' "$integerExpected")
  elif [[ ${3:-} == --значения-* ]]; then
    values сверить "$module" ожидание
  elif [[ ${3:-} == --перегрузки || ${3:-} == --весь-swift ]]; then
    cmp - <(printf '%s\n' "$overloadsExpected")
  elif $foundation; then
    cmp - <(printf '%s\n' "$foundationExpected")
  else
    cmp "$expected" -
  fi
}
if [[ ${3:-} == --целые ]]; then
  count=$(printf '%s\n' "$integerExpected" | wc -l | tr -d ' ')
elif $foundation; then
  count=$(printf '%s\n' "$foundationExpected" | wc -l | tr -d ' ')
elif [[ ${3:-} != --значения-* ]]; then
  count=$(wc -l <"$expected" | tr -d ' ')
fi
for exe in fum перевод;do
  flag=''
  if test "$exe" = fum;then flag=--поток-нативных-вызовов;fi
  launch=("$image" "$dir/$exe.cpio.gz" "$flag")
  rootfs=
  if $ramfs; then
    launch+=(--ramfs)
    rootfs=' rootfstype=ramfs'
  fi
  if test "$backend" = linux;then
    .fum-sdk/bin/fum-linux "${launch[@]}"
  else
    /usr/bin/perl -e 'alarm 60; exec @ARGV or die $!' /opt/homebrew/bin/qemu-system-aarch64 -no-user-config -nodefaults -machine virt -cpu cortex-a72 -accel tcg -smp 1 -m 256M -display none -monitor none -serial stdio -nic none -no-reboot -kernel "$image" -initrd "$dir/$exe.cpio.gz" -append "console=ttyAMA0 quiet panic=1${rootfs} rdinit=/init -- $flag" </dev/null
  fi | tr -d '\r' | awk '
    /^FUMA:OK$/ && !ok {ok=1;next}
    /^reboot: Power down$/ && ok && !down {down=1;next}
    ok {exit 1}
    {print}
    END {if(!ok)exit 1}
  ' | jq -csS '
    if (map(.["процесс"])|unique|length)!=1 or .[0]["процесс"]<=1 then error("PID") else .[] end |
    if .id=="getpid" then
      if .["результат"]==(.["процесс"]|tostring) then .["результат"]="PID" else error("getpid") end
    else . end | del(.["процесс"])' | сверитьОтветы "$@"
  echo "$backend $exe $count OK"
done
echo "$backend OK"
