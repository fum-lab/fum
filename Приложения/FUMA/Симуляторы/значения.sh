#!/bin/bash
# Общие потоки для компилятора, рантайма и перевода. Все пути задаёт вызывающий сценарий.
set -euo pipefail
profile=${3:?Нужен профиль}
base=${2:?Нужен каталог привязок}
case "$profile" in
  apple|watchos) modules=(Swift Foundation UniformTypeIdentifiers Spatial Accelerate Vision) ;;
  linux) modules=(Swift Foundation) ;;
  *) exit 2 ;;
esac

stream(){
  local m=$1 mode=$2 d="$base/$1/Values" replace=/dev/null
  case "$mode" in проверка|ожидание) ;; *) return 2 ;; esac
  case " ${modules[*]} " in *" $m "*) ;; *) return 2 ;; esac
  case "$profile/$m" in
    linux/Swift) replace="$d/различие-linux.json" ;;
    linux/Foundation|watchos/Vision) ;;
    *) cat "$d/$mode.jsonl"; return ;;
  esac
  # Проверка одной пары заканчивается освобождением a. Пропускаем пару целиком.
  # Последнюю пару с разными значениями сохраняем, при необходимости меняя её ключи.
  jq -nceS --arg mode "$mode" --slurpfile bad "$d/отказы-$profile.json" \
      --slurpfile replace "$replace" --slurpfile input "$d/проверка.jsonl" --slurpfile expected "$d/ожидание.jsonl" '
    ($bad[0] | keys) as $excluded |
    ($replace[0] // {}) as $map |
    ($input | map(."операция") | unique) as $all |
    if ($bad|length) != 1 or ($replace|length) > 1 or ($excluded|length) == 0 or
       (all($bad[0][]; type=="array" and length>0 and all(.[]; type=="string" and length>0)) | not) or
       ($excluded - $all) != [] or (($map|keys) - $excluded) != [] or
       ($input|map(.id)) != ($expected|map(.id))
    then error("состав операций или порядок ответов") else . end |
    [range(0; $input|length) | select($input[.]."аргументы"."сохранить" == "a")] as $starts |
    if $starts[0] != 0 then error("начало пары") else . end |
    range(0; $starts|length) as $i |
    ($i == ($starts|length)-1) as $last |
    $starts[$i] as $a | ($starts[$i+1] // ($input|length)) as $b |
    $input[$a:$b] as $part |
    if $part[-1]."операция" != "освободить-значение" or $part[-1]."аргументы"."имя" != "a"
    then error("конец пары") else . end |
    (if $last then
       if (($map|keys) - ($part|map(."операция"))) != [] then error("лишняя замена") else . end |
       $part | map(."операция" |= ($map[.] // .))
     else $part end) as $calls |
    if any($calls[]; $bad[0][."операция"] != null)
    then if $last then error("потеря проверки различия") else empty end
    elif $mode == "проверка" then $calls[] else $expected[$a:$b][] end'
}

manifest="$(dirname "$0")/значения.json"
sha(){
  if [[ $(uname -s) == Darwin ]]; then shasum -a 256; else sha256sum; fi | cut -d' ' -f1
}
verify(){
  local want got
  want=$(jq -er --arg p "$profile" --arg m "$1" --arg k "$2" '
    if $k == "регистрации" then .[$p][$k]
    else (.[$p]."модули"[$m] // (if $p == "watchos" then .apple."модули"[$m] else null end))[$k]
    end | select(type=="string" and test("^[0-9a-f]{64}$"))' "$manifest") || return 1
  got=$(sha) || return 1
  if [[ $got != "$want" ]]; then
    echo "$profile $1 $2 SHA-256 $got, ожидается $want" >&2
    return 1
  fi
}
checked(){
  local content counts
  content=$(stream "$1" "$2" && printf '.') || return 1
  content=${content%.}
  printf '%s' "$content" | verify "$1" "$2" || return 1
  if [[ $2 == проверка ]]; then
    counts=$(jq -ce --arg p "$profile" --arg m "$1" '
      (.[$p]."модули"[$m] // (if $p == "watchos" then .apple."модули"[$m] else null end)) |
      [."запросы", ."ключи"]' "$manifest") || return 1
    printf '%s' "$content" | jq -es --arg m "$1" --argjson counts "$counts" '
      [length, ([.[]."операция" | select(startswith($m+"."))] | unique | length)] == $counts
    ' >/dev/null || return 1
  fi
  printf '%s' "$content"
}

case "$1" in
  модули) printf '%s\n' "${modules[@]}" ;;
  поток) test "$#" = 5; checked "$4" "$5" ;;
  сверить) test "$#" = 5; verify "$4" "$5" ;;
  регистрации)
    test "$#" = 4
    for m in "${modules[@]}"; do checked "$m" проверка || exit 1; done |
      "$4" --регистрации-потока-sdk "$base/Библиотеки"
    ;;
  *) exit 2 ;;
esac
