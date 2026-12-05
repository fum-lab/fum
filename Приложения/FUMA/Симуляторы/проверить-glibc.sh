#!/bin/bash
# Запуск из корня FUM на хосте с работающей машиной fuma-kernel.
set -euo pipefail
b=Приложения/FUMA/Симуляторы
s=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
generator=${1:?Укажите путь к собранному фум-привязки}
swiftc=${2:?Укажите абсолютный путь к swiftc внутри Linux}
runtime=${3:-}
[[ $# == 2 || ( $# == 3 && "$runtime" == /* ) ]]
mkdir -p .fum-sdk
out=$(mktemp -d "$PWD/.fum-sdk/проверка-glibc.XXXXXX")
guest(){ limactl shell fuma-kernel "$@"; }
scratch=${FUMA_GLIBC_SCRATCH:-/dev/shm}
[[ "$scratch" == /* ]]
dir=$(guest mktemp -d "${scratch%/}/fum-glibc.XXXXXX")

if [[ -z "$runtime" ]]; then
  guest env TMPDIR="$dir" bash -s -- "$swiftc" / "$dir/граф" < "$b/граф-glibc.sh"
  guest cat "$dir/граф/Glibc.symbols.json" > "$out/Glibc.symbols.json"
  "$generator" --точка-подключения подключитьLinux "$b/Glibc.md" "$out/Glibc.symbols.json" > "$out/ЯдроAPI.swift"
  cmp "$out/ЯдроAPI.swift" "$b/ЯдроAPI.swift"
fi

jq -cn '["getpid","getppid","getuid","geteuid","getgid","getegid","getpagesize"][] | {id:., "операция":("Glibc."+.+"()"), "аргументы":{}}' > "$out/вход"
cat >> "$out/вход" <<'JSONL'
{"id":"родитель","операция":"Glibc.getppid()","аргументы":{"сохранить":"родитель"}}
{"id":"из-родителя","операция":"Swift.min<Int>(Int,Int)","аргументы":{"1":"@родитель","2":"0"}}
{"id":"пользователь","операция":"Glibc.getuid()","аргументы":{"сохранить":"пользователь"}}
{"id":"из-пользователя","операция":"Swift.min<Int>(Int,Int)","аргументы":{"1":"@пользователь","2":"0"}}
JSONL
encoding=Приложения/FUMA/Привязки/Foundation/Encoding
cases='["utf8","save","base64","restore","read","truncated","badByte","badType","min"]'
selected(){ jq -c --argjson ids "$cases" 'select(.id as $id | $ids | index($id))' "$1"; }
selected "$encoding/проверка.jsonl" >> "$out/вход"
selected "$encoding/ожидание.jsonl" > "$out/эталон"
cat >> "$out/вход" <<'JSONL'
{"id":"release","операция":"освободить-значение","аргументы":{"имя":"encoded"}}
{"id":"released","операция":"Foundation.Data.base64EncodedString(Data)","аргументы":{"1":"@!encoded"}}
JSONL
cat >> "$out/эталон" <<'JSONL'
{"id":"release","результат":"true"}
{"id":"released","ошибка":"неизвестная-ссылка"}
JSONL
printf '%s\n' '{"id":"unknown","операция":"FUMA.probe.missing()","аргументы":{}}' > "$out/неизвестная.jsonl"
if [[ -z "$runtime" ]]; then
  portable=$(bash "$b/проверить.sh" --подготовить-foundation)
  COPYFILE_DISABLE=1 tar cf - \
    -C "$PWD/$portable" ПереносимыеТипы.swift \
    -C "$PWD/$b" main.swift ПривязкиAPI.swift Минимум.swift \
    -C "$PWD/$s" КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift \
    ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ФайлыAPI.swift \
    ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift \
    -C "$out" ЯдроAPI.swift | guest tar xf - -C "$dir"
fi

COPYFILE_DISABLE=1 tar cf - -C "$out" вход неизвестная.jsonl | guest tar xf - -C "$dir"
guest bash -s -- "$dir" "$swiftc" "$runtime" <<'GUEST'
set -eu
cd "$1"
export TMPDIR=$PWD
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -module-cache-path "$PWD/cache")
runtime=$3
if [[ -z "$runtime" ]]; then
  "$2" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE ./*.swift -o fum
  runtime=./fum
fi
"$runtime" --перевести-вызовы-в-swift < вход > трансляция.swift
"$2" "${flags[@]}" трансляция.swift -o трансляция
bash -c 'echo "$$" > рантайм.pid; exec "$1" --поток-нативных-вызовов' _ "$runtime" < вход > рантайм.jsonl
bash -c 'echo "$$" > программа.pid; exec ./трансляция' < вход > программа.jsonl
"$runtime" --поток-нативных-вызовов < неизвестная.jsonl > неизвестная-рантайм.jsonl
code=0
"$runtime" --перевести-вызовы-в-swift < неизвестная.jsonl > неизвестная.swift 2> неизвестная.log || code=$?
test "$code" = 2
test ! -s неизвестная.swift
grep -Fx 'FUMA: отказ потока нативных вызовов: имя' неизвестная.log
GUEST
for file in рантайм.pid рантайм.jsonl программа.pid программа.jsonl трансляция.swift неизвестная-рантайм.jsonl неизвестная.log; do
    guest cat "$dir/$file" > "$out/$file"
done
for mode in рантайм программа; do
    pid=$(cat "$out/$mode.pid")
    jq -es --arg pid "$pid" --slurpfile input "$out/вход" --slurpfile expected "$out/эталон" '
      (($input | length) - ($expected | length)) as $prefix |
      if map(.id) != ($input | map(.id)) or
         (map(del(.["процесс"])) | .[$prefix:]) != $expected or
         any(.[]; .["процесс"] != ($pid | tonumber)) or
         any(.[:$prefix][];
                  (.["результат"] | type != "string") or
                  (if .id == "родитель" or .id == "пользователь" then
                     .["результат"] != ("@" + .id | tojson)
                   elif .id == "из-родителя" or .id == "из-пользователя" then
                     .["результат"] != "0"
                   else
                     (.["результат"] | test("^[0-9]+$") | not)
                   end)) or
         any(.[]; .id == "getpid" and .["результат"] != $pid)
      then error("Ответы Linux не соответствуют входам, эталону или процессу")
      else map(del(.["процесс"]) | if .id == "getpid" then .["результат"] = "PID" else . end)
      end
    ' "$out/$mode.jsonl" > "$out/$mode.сравнение.json"
done
jq -es 'length == 1 and (.[0] | .id == "unknown" and .["ошибка"] == "неизвестная-операция")' \
  "$out/неизвестная-рантайм.jsonl" >/dev/null
cmp "$out/рантайм.сравнение.json" "$out/программа.сравнение.json"
printf '%s\n' "$out"
