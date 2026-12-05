#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите путь к swiftc}
fum=${2:?Укажите путь к рантайму Linux}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$swiftc" && -x "$fum" ]]
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
out=$(cd "$out" && pwd -P)
fum=$(cd "$(dirname "$fum")" && pwd -P)/$(basename "$fum")
fixture="$out/fixture"
mkdir -p "$fixture/target/step"
: > "$fixture/target/value"
ln -s target "$fixture/alias"
jq -cn --arg fixture "$fixture" -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -c 'del(."результат",."ошибка",."сбой")' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map(del(."операция",."аргументы"))' "$out/примеры.jsonl" > "$out/ожидание.json"
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  "$out/трансляция.swift" -o "$out/программа"
(cd "$fixture" && "$fum" --поток-нативных-вызовов) < "$out/вход.jsonl" > "$out/рантайм.jsonl"
(cd "$fixture" && "$out/программа") < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
  jq -csS 'map(del(."процесс"))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done

jq -cs 'map(."операция" | select(startswith("FoundationEssentials."))) | unique[]' "$out/вход.jsonl" |
  jq -c '{id:., "операция":"каталог-функций","аргументы":{"префикс":.,"эффекты":"да","отказы":"да"}}' > "$out/каталог-запросы.jsonl"
"$fum" --поток-нативных-вызовов < "$out/каталог-запросы.jsonl" |
  jq -se '
    def file_path: test("URL[.](resolveSymlinksInPath|resolvingSymlinksInPath|standardizedFileURL)[(]URL[)]");
    def path_list: test("URL[.]append(ing)?[(]URL,components:");
    length == 106 and all(.[]; . as $row |
      (."результат" | fromjson | ."функции") as $functions |
      ($functions|length)==1 and ($functions[0] |
              ."операция"==$row.id and
        (if ."операция"|path_list then
          ."эффекты"."вводВывод"=="условное-чтение-файловой-системы" and
          ."эффекты"."чистота"=="нечистая" and
          ."эффекты"."основание"=="список-компонентов-пути-URL" and
          ."эффекты"."состояние"==(if ."операция"|endswith(" mutating") then "изменение-первого-аргумента" else "нет" end) and
          ."отказы".EINVAL=="пустой-список-компонентов-URL"
         elif ."операция"|test("URL[.]append(ing)?[(]URL,(path|component):") then
           ."эффекты"."вводВывод"=="условное-чтение-файловой-системы" and
           ."эффекты"."состояние"==(if ."операция"|endswith(" mutating") then "изменение-первого-аргумента" else "нет" end)
         elif ."операция"=="FoundationEssentials.URL.currentDirectory()" then
           ."эффекты"."вводВывод"=="чтение-состояния-процесса" and
           ."эффекты"."состояние"=="нет" and
           ."эффекты"."основание"=="рабочий-каталог-URL"
         elif ."операция"|file_path then
           ."эффекты"."вводВывод"=="условное-чтение-файловой-системы" and
           ."эффекты"."чистота"=="нечистая" and
           ."эффекты"."состояние"==(if ."операция"|endswith(" mutating") then "изменение-первого-аргумента" else "нет" end) and
           ."эффекты"."основание"=="файловый-путь-URL"
         elif ."операция"|contains(".URL.init(") then
           ."эффекты"."вводВывод"=="условное-чтение-файловой-системы" and
           ."эффекты"."состояние"=="нет" and
           ."эффекты"."основание"==(if ."операция"|contains(".URL.init(filePath:") then
             "путь-и-база-файлового-URL"
           else "разрешение-файловой-ссылки-URL" end)
         else ."эффекты"."вводВывод"=="нет" end) and
      (if ."операция"|test(" (set|mutating)$") then
         ."эффекты"."состояние"=="изменение-первого-аргумента" and
         (if ."операция"|contains(".scheme(") then ."отказы".EINVAL == "неверная-схема-URL"
          elif ."операция"|contains(".port(") then ."отказы".ERANGE == "отрицательный-порт-URL"
          elif ."операция"| (contains(".percentEncoded") or contains(".encodedHost(")) then ."отказы".EINVAL == "неверная-кодировка-компонента-URL"
          else true end)
                elif ."операция"|test("URL[.]appending[(]URL,(path|component):") then
           ."эффекты"."чистота"=="нечистая" and ."эффекты"."основание"=="явная-подсказка-каталога-URL"
         elif ."операция"| (path_list or contains(".URL.init(") or file_path or .=="FoundationEssentials.URL.currentDirectory()") then ."эффекты"."чистота"=="нечистая"
         elif ."операция"|contains(".Value.associativeList(") then ."эффекты"."чистота"=="чистая" and
           ."эффекты"."основание"=="упорядоченные-пары-шаблона-URL" and
           ."отказы".EINVAL=="неверная-длина-пары" and ."отказы".EEXIST=="повтор-ключа-пары"
         else ."эффекты"."чистота"=="чистая" and ."эффекты"."основание"=="явные-компоненты-URL"
       end)))' >/dev/null
jq -nS --arg root "$fixture" \
  --slurpfile request "$out/вход.jsonl" \
  --slurpfile runtime "$out/рантайм.jsonl" \
  --slurpfile program "$out/программа.jsonl" '
    ($root | split("/") | map(@uri) | join("/")) as $encoded |
    def fixture_path:
      if type == "string" then
        split($encoded + "/") | join("<fixture>/") |
        split($root + "/") | join("<fixture>/")
      else . end;
    def answers: map(del(."процесс") | if has("результат") then ."результат" |= fixture_path else . end);
    {"вход": ($request | map(."аргументы" |= with_entries(.value |= fixture_path))),
     "рантайм": ($runtime | answers), "программа": ($program | answers)}
  ' > "$out/сверка.json"
wc -l < "$out/вход.jsonl"
