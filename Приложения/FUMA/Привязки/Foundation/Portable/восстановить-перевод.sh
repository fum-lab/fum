#!/bin/bash
# Восстановить один полный исходник из проверенного перевода Mac, сохранив конечные LF.
set -euo pipefail
test "$#" = 2 || exit 2
base=$(cd "$(dirname "$0")" && pwd -P)
case "$1" in
  чтение) d=$base; count=356 ;;
  запись) d=$base/Запись; count=13 ;;
  время) d=$base/Время; count=515 ;;
  ресурс) d=$base/Ресурс; count=13 ;;
  *) exit 2 ;;
esac
minimal(){
  patch -s -F0 -o - "$d/перевод.swift" < "$base/../../Swift/Simulator.diff" |
    awk -v count="$count" '/^    if #available\(macOS 27.3, \*\) \{$/ {
      if (getline <= 0 || !/^        try выполнить(Изменение)?\(&память, "(Foundation\.|FUMA\.(Dictionary|Set)\.)/) exit 1
      key=$0
      sub(/^[^"]*"/,"",key)
      sub(/".*$/,"",key)
      print substr($0,5)
      if (getline <= 0 || $0!="    } else {") exit 1
      if (getline <= 0 || $0!="        try обработать(\"" key "\") { _ in throw ПамятьAPI.Отказ.имя }") exit 1
      if (getline <= 0 || $0!="    }") exit 1
      n++
      next
    } { print } END { if (n!=count) exit 1 }'
}
sha(){ shasum -a 256 | cut -d' ' -f1; }
linux(){
  minimal | sed -e '2d' -e '3s/^import Foundation$/import Foundation\
import Glibc/'
}
test "$(sha < "$d/перевод.swift")" = "$(jq -er .macOS "$d/переводы.json")"
test "$(grep -Fc '    if #available(macOS 27.3, *) {' "$d/перевод.swift")" = "$count"
case "$2" in
  macOS) cat "$d/перевод.swift"; exit ;;
  Simulator) code=$(minimal && printf '.') ;;
  Linux)
    code=$(linux && printf '.')
    if [[ $1 == время ]]; then
      # Поток DateInterval включает проверку типа перед приведением к протоколу.
      code=$(printf '%s' "${code%.}" | sed -E \
        's/if let владелец = (значение|вход) as\?/if Swift.type(of: \1 as Any) is any СостояниеВладенияAPI.Type, let владелец = \1 as?/' &&
        printf '.')
    fi
    ;;
  *) exit 2 ;;
esac
code=${code%.}
test "$(printf '%s' "$code" | sha)" = "$(jq -er --arg target "$2" '.[$target]' "$d/переводы.json")"
printf '%s' "$code"
