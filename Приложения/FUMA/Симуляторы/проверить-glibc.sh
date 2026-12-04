#!/bin/bash
# Запуск из корня FUM на хосте с работающей машиной fuma-kernel.
set -euo pipefail
b=Приложения/FUMA/Симуляторы
s=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
generator=${1:?Укажите путь к собранному фум-привязки}
swiftc=${2:?Укажите абсолютный путь к swiftc внутри Linux}
mkdir -p .fum-sdk
out=$(mktemp -d "$PWD/.fum-sdk/проверка-glibc.XXXXXX")
guest(){ limactl shell fuma-kernel "$@"; }
dir=$(guest mktemp -d)

guest bash -s -- "$swiftc" / "$dir/граф" < "$b/граф-glibc.sh"
guest cat "$dir/граф/Glibc.symbols.json" > "$out/Glibc.symbols.json"
"$generator" --точка-подключения подключитьLinux "$b/Glibc.md" "$out/Glibc.symbols.json" > "$out/ЯдроAPI.swift"
cmp "$out/ЯдроAPI.swift" "$b/ЯдроAPI.swift"
jq -cn '["getpid","getppid","getuid","geteuid","getgid","getegid","getpagesize"][] | {id:., "операция":("Glibc."+.+"()"), "аргументы":{}}' > "$out/вход"
cat >> "$out/вход" <<'JSONL'
{"id":"родитель","операция":"Glibc.getppid()","аргументы":{"сохранить":"родитель"}}
{"id":"из-родителя","операция":"Swift.min<Int>(Int,Int)","аргументы":{"1":"@родитель","2":"0"}}
{"id":"пользователь","операция":"Glibc.getuid()","аргументы":{"сохранить":"пользователь"}}
{"id":"из-пользователя","операция":"Swift.min<Int>(Int,Int)","аргументы":{"1":"@пользователь","2":"0"}}
JSONL
portable=$(bash "$b/проверить.sh" --подготовить-foundation)
COPYFILE_DISABLE=1 tar cf - \
  -C "$PWD/$portable" ПереносимыеТипы.swift \
  -C "$PWD/$b" main.swift ПривязкиAPI.swift Минимум.swift \
  -C "$PWD/$s" КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift \
  ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ФайлыAPI.swift \
  ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift \
  -C "$out" ЯдроAPI.swift вход | guest tar xf - -C "$dir"
guest bash -s -- "$dir" "$swiftc" <<'GUEST'
set -eu
cd "$1"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors)
"$2" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE ./*.swift -o fum
./fum --перевести-вызовы-в-swift < вход > трансляция.swift
"$2" "${flags[@]}" трансляция.swift -o трансляция
bash -c 'echo "$$" > рантайм.pid; exec ./fum --поток-нативных-вызовов' < вход > рантайм.jsonl
bash -c 'echo "$$" > программа.pid; exec ./трансляция' < вход > программа.jsonl
GUEST
for file in рантайм.pid рантайм.jsonl программа.pid программа.jsonl трансляция.swift; do
    guest cat "$dir/$file" > "$out/$file"
done
for mode in рантайм программа; do
    pid=$(cat "$out/$mode.pid")
    jq -es --arg pid "$pid" --slurpfile input "$out/вход" '
      if map(.id) != ($input | map(.id)) or
         any(.[]; .["процесс"] != ($pid | tonumber) or
                  (.["результат"] | type != "string") or
                  (if .id == "родитель" or .id == "пользователь" then
                     .["результат"] != ("@" + .id | tojson)
                   elif .id == "из-родителя" or .id == "из-пользователя" then
                     .["результат"] != "0"
                   else
                     (.["результат"] | test("^[0-9]+$") | not)
                   end)) or
         any(.[]; .id == "getpid" and .["результат"] != $pid)
      then error("Ответы Glibc не соответствуют входам или процессу")
      else map(del(.["процесс"]) | if .id == "getpid" then .["результат"] = "PID" else . end)
      end
    ' "$out/$mode.jsonl" > "$out/$mode.сравнение.json"
done
cmp "$out/рантайм.сравнение.json" "$out/программа.сравнение.json"
printf '%s\n' "$out"
