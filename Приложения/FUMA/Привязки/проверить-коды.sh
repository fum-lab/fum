#!/bin/bash
# Запускайте из корня FUM. Передайте путь к генератору и путь к полному fum либо --выборка.
set -euo pipefail
test "$#" = 2 || exit 2
gen=$1
mode=$2
b=Приложения/FUMA/Привязки
s=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
for m in Metal CoreGraphics CoreText ImageIO QuartzCore ModelIO SpriteKit; do
  d="$b/$m/RawValue"
  out=".fum-sdk/arm64-apple-macos27.3/проверка-$m-RawValue"
  mkdir -p "$out"
  input="$d/проверка.jsonl"
  expected="$d/ожидание.jsonl"
  codes(){ "$gen" --коды-sdk "$b/Библиотеки" "$1" "$m" "$d/числа.json"; }
  codes код | cmp "$s/Коды$m.swift" -
  codes вход | cmp "$input" -
  codes ожидание | cmp "$expected" -
  codes охват | cmp "$d/охват.json" -
  jq -e 'length > 0 and all(.[]; ."значений" > 0 or has("входКонструктора"))' "$d/охват.json" >/dev/null
  flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -module-cache-path "$out/cache")
  if [[ $mode == --выборка ]]; then
    "$gen" --регистрации-потока-sdk "$b/Библиотеки" --с-кодами < "$input" > "$out/Выборка.swift"
    xcrun swiftc "${flags[@]}" -module-name fum "$s"/{КаталогAPI,ПотокНативныхВызовов}.swift \
      "$sim"/{main,ПривязкиAPI}.swift "$out/Выборка.swift" -o "$out/fum"
    fum="$out/fum"
    src="$out/Выборка-перевод.swift"
    "$fum" --перевести-вызовы-в-swift < "$input" > "$src"
  else
    fum=$mode
    src="$d/перевод.swift"
    "$fum" --перевести-вызовы-в-swift < "$input" | cmp "$src" -
    flags+=(-target arm64-apple-macos14.0)
  fi
  xcrun swiftc "${flags[@]}" -module-name translated "$src" -o "$out/коды"
  verify(){
    "$@" < "$input" | jq -cS 'del(."процесс")' | cmp "$expected" -
  }
  verify "$fum" --поток-нативных-вызовов
  verify "$out/коды"

  # Заменяем один аргумент конструктора числом другого свойства того же типа.
  # Операции и перевод сохраняются. Единственное изменённое сравнение должно дать true.
  pair=$(jq -nce --slurpfile a "$input" --slurpfile v "$d/числа.json" '
    [$a | to_entries[] | . as $e | .value."операция" as $k |
      select(($k|endswith("()")) and ($v[0]|has($k))) |
      {i:$e.key, t:($k|split(".")|.[:-1]), n:$v[0][$k]}] as $p |
    first($p[] as $x | $p[] | select(.t==$x.t and .n!=$x.n) |
      {i:($x.i+3), n:.n}) | select(.i != null)')
  changed(){
    jq -cS --argjson p "$pair" '
      if input_line_number == $p.i+1 then
        if (."операция"|contains(".init(rawValue:")) and ."аргументы"."1"=="@n"
        then ."аргументы"."1"=$p.n else error("ожидался конструктор") end
      else . end' "$input"
  }
  changed | "$fum" --перевести-вызовы-в-swift | cmp "$src" -
  different(){
    changed | "$@" | jq -cS --argjson p "$pair" '
      del(."процесс") |
      if input_line_number == $p.i+2 then
        if ."результат"=="true" then ."результат"="false" else error("ожидалось различие") end
      else . end' | cmp "$expected" -
  }
  different "$fum" --поток-нативных-вызовов
  different "$out/коды"
  echo "$m $(wc -l < "$input") OK"
done
