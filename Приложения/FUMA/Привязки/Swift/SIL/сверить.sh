#!/bin/bash
# Из корня FUM. На stdout приходит только итог после всех проверок.
set -euo pipefail
export LC_ALL=C
[[ $# == 2 ]] || { echo 'Нужны генератор и каталог двух новых проверок SIL' >&2; exit 2; }
tool=$1
out=$2
here=$(dirname "$0")
base=Приложения/FUMA/Привязки
target=arm64-apple-macos27.3
root=.fum-sdk/$target
old=$root/reports
plan=Приложения/FUMA/macOS/docs/специализации-Swift.json
swift=$out/swift/модуль-0.json
cl=$out/opencl/модуль-0.json
prior=$old/base/модуль-179.json
drops=$out/swift/отсев-специализаций.json
key='OpenCL.CL_FLT_MIN() get'
sha() { shasum -a256 "$@" | awk '{print $1}'; }
for dir in "$old/base" "$old/swift" "$out/opencl" "$out/swift"; do
  cmp "$root/graphs/реестр.json" "$dir/реестр.json"
done
for dir in "$out/opencl" "$out/swift"; do
  [[ $(cat "$dir/стадия.txt") == -emit-sil ]]
  file=$dir/модуль-0.json
  [[ $(sha "$file") == "$(jq -er '."отчёт"' "$file.sil")" ]]
  "$tool" --диагностика-sdk "$dir" | cmp - "$dir/диагностика.json"
done
cmp "$drops" "$here/отсев-специализаций.json"
stats=$(jq -es -f "$here/сравнить.jq" "$old/swift/модуль-0.json" "$swift" "$drops")
"$tool" --сравнить-sdk "$old/swift" "$out/swift" |
  jq -e --argjson n "$(jq '."принято"' <<<"$stats")" '
    . == {"новые":0,"потери":[],"сохранились":$n,"уточнения":{}}' >/dev/null
"$tool" --диагностика-sdk "$out/opencl" отклонено точность-литерала |
  jq -e --arg k "$key" '. == [$k]' >/dev/null

# Две формы одного вызова. Независимо проверяем все исходники и диагностику.
controls=("$out/opencl"/пакет-*-контроль.swift)
[[ ${#controls[@]} == 2 ]]
plain=0
actor=0
reason="<unknown>:0: error: '1.17549435E-38' underflows and loses precision during conversion to 'Float'"
for control in "${controls[@]}"; do
  stem=${control%-контроль.swift}
  cmp "$stem.swift" "$stem-повтор.swift"
  cmp "$stem.swift.log" "$stem-повтор.swift.log"
  printf '%s\n' "$reason" | cmp - "$stem.swift.log"
  [[ -f $control.log && ! -s $control.log ]]
  { sed '$d' "$stem.swift"; printf 'func проба0() {}'; } | cmp - "$control"
  case "$(tail -1 "$stem.swift")" in
    'func проба0() { принять({ OpenCL.CL_FLT_MIN } as @Sendable () -> Float) }') plain=1 ;;
    'func проба0() { принять({ OpenCL.CL_FLT_MIN } as @MainActor @Sendable () -> Float) }') actor=1 ;;
    *) exit 1 ;;
  esac
done
[[ $plain == 1 && $actor == 1 ]]
opencl=$(jq -es --arg k "$key" --arg why "Одиночная проба, чистый контроль и совпавший повтор. $reason" '
  select(length == 2) | .[0] as $a | .[1] as $b
  | select(($a|del(.[$k])) == ($b|del(.[$k])))
  | select($a[$k]."исход"."статус" == "неизвестно")
  | select($b[$k]."исход" == {"статус":"отклонено","причина":$why}
      and $b[$k]."безИзоляции" == $b[$k]."исход")
  | select(all($b|to_entries[]; .key == $k or .value."исход"."статус" == "проверено"))
  | {"ключ":$k,"принято":(($b|length)-1),"отклонено":1,"неизвестно":0,"диагностика":$why}
' "$prior" "$cl")

# Для остальных 283 модулей берём исторические результаты.
# Сверяем отсортированные ключи со всеми регистрациями компактного выпуска.
"$tool" --проверить-библиотеку-sdk "$base/$target" >&2
files=("$old/base"/модуль-*.json)
[[ ${#files[@]} == 284 ]]
inputs=("$cl" "$swift")
for f in "${files[@]}"; do
  if [[ $f != "$prior" ]]; then inputs+=("$f"); fi
done
keys=$(jq -r 'to_entries[] | select(.value."исход"."статус"=="проверено") | .key' "${inputs[@]}" | sort | sha)
library=$(
  cd "$base/Библиотеки"
  sources=()
  while IFS= read -r f; do sources+=("$f"); done < "цели/$target.txt"
  awk -F'"' '/^        добавить/ {print $2}' "${sources[@]}" | sort | sha
)
[[ $keys == "$library" && $keys == 247d944ee7c12055afe37664737af4762dd1fe8474679351e9d005a0438e4c9c ]]
# Воспроизводимый отчёт не зависит от абсолютных путей, номера пакета и сборки CLI.
hashes=$(for f in "$root/graphs/реестр.json" "$root/graphs/Swift/Swift.symbols.json" \
  "$root/graphs/OpenCL/OpenCL.symbols.json" "$plan" "$prior" "$old/swift/модуль-0.json" \
  "$cl" "$swift" "$drops"; do
  name=${f#"$root/"}
  if [[ $f == "$out/"* ]]; then
    relative=${f#"$out/"}
    name="повтор/$relative"
  fi
  h=$(sha "$f")
  printf '%s\t%s\n' "$name" "$h"
done | jq -Rn '[inputs | split("\t") | {key:.[0],value:.[1]}] | from_entries | select(length==9)')
jq -n --arg target "$target" --argjson swift "$stats" --argjson cl "$opencl" \
  --arg keys "$keys" --argjson hashes "$hashes" '{
    "цель":$target,"повторноПроверены":["специализации Swift","OpenCL"],
    "изПрежнегоОсновногоПрохода":283,"Swift":$swift,"OpenCL":$cl,
    "ключиВыпускаSHA256":$keys,"SHA256":$hashes
  }'
