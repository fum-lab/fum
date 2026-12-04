#!/bin/bash
# Из корня FUM. Большой поток предназначен только для перевода.
set -euo pipefail
export LC_ALL=C
[[ $# == 3 || ( $# == 4 && $4 == --обновить ) ]] || exit 2
fum=$1
gen=$2
graph=$3
base=Приложения/FUMA/Привязки
dir=$base/Swift/Overloads
spec=Приложения/FUMA/macOS/docs/специализации-Swift.json
audit=("$gen" --сверить-методы-swift "$graph" "$base/Библиотеки" "$spec")
plan=$("${audit[@]}")
keys=$(printf '%s\n' "$plan" | jq -c '."ключи"|keys|to_entries[]|{id:(.key|tostring),"операция":.value,"аргументы":{}}')
code=$(printf '%s\n' "$keys" | "$fum" --перевести-вызовы-в-swift && printf .)
small=$("$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" && printf .)
for name in code small; do
  [[ ${!name} == '// @generated FUMA --перевести-вызовы-в-swift '*$'\n.' ]] || exit 1
done
match=$(printf %s "${code%.}" | "${audit[@]}" --перевод)
printf '%s\n%s\n' "$plan" "$match" | jq -es '
  length == 2 and (.[1] | del(."безУсловия", ."ранниеУсловия")) == .[0] and
  (.[0] | (."объявлений" + ."послеПодстановки") ==
    (."несовместимыеТипы" + ."безРегистрации" + ([."неРазобраны"[]] | add // 0) +
     ([."ключи"[] | length] | add)) and
    (."ключи" | length) == ([."поВиду"[]] | add) and
    (."ключи" | length) == ([."графы"[]] | add))' >/dev/null
# Независимо требуем все конструкторы из общих файлов. Не теряем исчезнувшую перегрузку.
wanted=$(grep -h 'добавить("Swift\..*\.init(' "$base"/Библиотеки/Swift/*.swift | cut -d'"' -f2 | sort)
found=$(printf '%s\n' "$keys" | jq -r '."операция" | select(contains(".init("))' | sort)
[[ -n $wanted && $wanted == "$found" ]] || { echo "Разошёлся набор конструкторов" >&2; exit 1; }
selection=$(bash "$dir/проверить-выбор.sh" <(printf '%s\n' "$match") <(printf %s "${code%.}") && printf .)
files=(ключи.jsonl все.swift сопоставление.json перевод.swift выбор.json)
bodies=("$keys"$'\n' "${code%.}" "$match"$'\n' "${small%.}" "${selection%.}")
for name in "${files[@]}"; do
  path="$dir/$name"
  [[ ! -L $path && ( ! -e $path || -f $path ) ]] || exit 1
done
for i in "${!files[@]}"; do
  path="$dir/${files[i]}"
  if [[ $# == 4 ]] && ! { [[ -f $path ]] && printf %s "${bodies[i]}" | cmp -s - "$path"; }; then
    printf %s "${bodies[i]}" > "$path"
  fi
  printf %s "${bodies[i]}" | cmp - "$path"
done
if [[ $# == 4 ]]; then exit 0; fi
bash "$base/проверить-перевод.sh" "$fum" Swift Overloads >&2
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors)
targets='[]'
for pair in macosx:macos14.0 iphoneos:ios27.0 appletvos:tvos17.0 watchos:watchos10.0 xros:xros1.0; do
  sdk=${pair%:*}
  target=arm64-apple-${pair#*:}
  echo "SIL $target" >&2
  root=$(xcrun --sdk "$sdk" --show-sdk-path)
  for name in все перевод; do
    xcrun --sdk "$sdk" swiftc "${flags[@]}" -target "$target" -sdk "$root" -emit-sil "$dir/$name.swift" -o /dev/null
  done
  targets=$(jq -cn --argjson old "$targets" --arg t "$target" '$old+[$t]')
done
jq --argjson targets "$targets" --argjson count "$(printf %s "${selection%.}" | jq '."проверено"')" '{
  "целиSIL":$targets,
  "ключей":(."ключи"|length),"несколькоОбъявлений":([."ключи"[]|select(length>1)]|length),
  "выборSIL":$count,
  "кандидатов":([."ключи"[]|length]|add),"поВиду":."поВиду","графы":."графы",
  "условийБиблиотеки":(."сУсловием"|length),"раннихУсловий":(."ранниеУсловия"|length),
  "безУсловияВПереводе":(."безУсловия"|length)}' "$dir/сопоставление.json"
