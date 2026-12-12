#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
swiftc=${1:-"$HOME/.local/bin/swiftc"}
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -static-executable)
# Явное имя объектного файла сохраняет одинаковый хеш модуля Swift между каталогами сборки.
собратьПрограмму(){
    local exe=$1 object=$2
    shift 2
    "$swiftc" "${flags[@]}" -whole-module-optimization -emit-object "$@" -o "$object"
    "$swiftc" -static-executable "$object" -o "$exe"
}
sources=(-module-name fum -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION main.swift ПривязкиAPI.swift Минимум.swift КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ЯдроAPI.swift ФайлыAPI.swift ДанныеBase64.swift КодировкиСтрок.swift СловариFoundation.swift МножестваFoundation.swift -D FUMA_PORTABLE)
if [[ ${2:-} == --перегрузки ]]; then
    test "$#" = 2
    export LC_ALL=C
    source Swift/Overloads/сверить-linux.sh
    собратьПрограмму fum fum.o -module-name fum main.swift ПривязкиAPI.swift КаталогAPI.swift ПотокНативныхВызовов.swift Перегрузки.swift
    проверитьПерегрузкиLinux
    exit
fi
if [[ ${2:-} == --значения ]]; then
    test "$#" = 2
    values(){ bash значения.sh "$1" . linux "${@:2}"; }
    values сверить - регистрации < Значения.swift
    собратьПрограмму fum fum.o -module-name fum main.swift ПривязкиAPI.swift КаталогAPI.swift ПотокНативныхВызовов.swift Значения.swift
    modules=$(values модули)
    for m in $modules; do
        values поток "$m" ожидание > /dev/null
        values поток "$m" проверка | ./fum --поток-нативных-вызовов |
            jq -cS 'del(."процесс")' | values сверить "$m" ожидание
        values поток "$m" проверка | ./fum --перевести-вызовы-в-swift > "перевод-$m.swift"
        values сверить "$m" перевод < "перевод-$m.swift"
        собратьПрограмму "перевод-$m" "$m.o" -module-name translated "перевод-$m.swift"
        values поток "$m" проверка | "./перевод-$m" |
            jq -cS 'del(."процесс")' | values сверить "$m" ожидание
        echo "Linux $m OK"
    done
    exit
fi
if [[ ${2:-} == --типизация-foundation ]]; then
    if [[ $# != 3 || ! ${3:-} =~ ^[0-9a-f]{64}$ ]]; then
        echo "Нужна SHA-256 регистраций из файла ключей" >&2
        exit 2
    fi
    if ! printf '%s  Проба.swift\n' "$3" | sha256sum --check --status; then
        echo "Проба.swift не совпадает с выбранными регистрациями" >&2
        exit 2
    fi
    exec "$swiftc" "${flags[@]}" -whole-module-optimization -typecheck -diagnostic-style llvm \
        -no-color-diagnostics "${sources[@]}" Проба.swift
fi
собратьПрограмму fum fum.o "${sources[@]}" ПереносимыеТипы.swift
# Оба исполнителя читают одинаковый поток вызовов.
проверитьПоток(){
    local dir=$1 count=$2 exe=$3 expected actual input
    local expected_rows=${4:-"$dir/ожидание.jsonl"}
    local diff
    diff=$(cat Swift/Linux.diff)
    if [[ $# == 5 ]]; then diff+=$'\n'$(tail -n +3 "$5"); fi
    input="$dir/проверка.jsonl"
    test "$(wc -l <"$input")" -eq "$count"
    test "$(wc -l <"$expected_rows")" -eq "$count"
    expected=$(patch --silent --fuzz=0 --output=- "$dir/перевод.swift" <<< "$diff" | sha256sum)
    actual=$(./fum --перевести-вызовы-в-swift <"$input" | sha256sum)
    test "$expected" = "$actual"
    patch --silent --fuzz=0 --output=- "$dir/перевод.swift" <<< "$diff" |
        "$swiftc" "${flags[@]}" - -o "$exe"
    ./fum --поток-нативных-вызовов <"$input" | jq -cS 'del(."процесс")' | cmp "$expected_rows" -
    "./$exe" <"$input" | jq -cS 'del(."процесс")' | cmp "$expected_rows" -
    echo "$dir $count/$count $actual"
}
проверитьСФайлом() {
    local dir="Foundation/Portable/$1" source="перевод-$2.swift" sha suffix="$$-$RANDOM"
    sha=$(jq -er '.Linux' "$dir/переводы.json")
    ./fum --перевести-вызовы-в-swift <"$dir/проверка.jsonl" > "$source"
    test "$(sha256sum < "$source" | cut -d' ' -f1)" = "$sha"
    собратьПрограмму "перевод-$2" "$3.o" "$source"
    bash "$dir/проверить.sh" ./fum "./перевод-$2" "проверка-$2-$suffix"
    if [[ $1 == Запись ]]; then
        bash "$dir/проверить-возврат.sh" ./fum "./перевод-$2" "проверка-возврата-$suffix"
    fi
}
проверитьПереводFoundation() {
    local dir=$1 exe=$2 object=$3 count=$4 sha input source
    local normalize_rows=(jq -cS 'del(.["процесс"])')
    if [[ $# == 5 ]]; then normalize_rows=(jq -cSe -s -f "$5"); fi
    source="$exe.swift"
    input="$dir/проверка.jsonl"
    test "$(wc -l <"$input")" -eq "$count"
    test "$(wc -l <"$dir/ожидание.jsonl")" -eq "$count"
    sha=$(jq -er '.Linux' "$dir/переводы.json")
    ./fum --перевести-вызовы-в-swift <"$input" > "$source"
    test "$(sha256sum < "$source" | cut -d' ' -f1)" = "$sha"
    собратьПрограмму "$exe" "$object" "$source"
    ./fum --поток-нативных-вызовов <"$input" | "${normalize_rows[@]}" | cmp "$dir/ожидание.jsonl" -
    "./$exe" <"$input" | "${normalize_rows[@]}" | cmp "$dir/ожидание.jsonl" -
    echo "$dir $count/$count $sha"
}
проверитьПереносимыеТипы() {
    local dir=Foundation/Portable
    bash "$dir/проверить-эффекты-множеств.sh" ./fum --все --сохранить-отказы отказы.jsonl
    bash "$dir/проверить-эффекты-множеств.sh" отказы.jsonl --сверить-отказы
    проверитьПереводFoundation "$dir" перевод-типов portable.o 412
    проверитьПереводFoundation "$dir/Время" перевод-времени время.o 707
    bash "$dir/проверить-эффекты-множеств.sh" ./fum --границы-url ./перевод-типов
    bash "$dir/проверить-эффекты-множеств.sh" ./fum --интервалы ./перевод-времени
    проверитьПереводFoundation "$dir/Индексы" перевод-индексов индексы.o 138 "$dir/сверить-хеши.jq"
    bash "$dir/проверить-эффекты-множеств.sh" ./fum --чужие-курсоры ./перевод-индексов
    проверитьПереводFoundation "$dir/Ошибки-URL" перевод-ошибок-URL ошибки-URL.o 202 "$dir/сверить-хеши.jq"
    проверитьПереводFoundation "$dir/Наборы-символов" перевод-наборов-символов наборы-символов.o 73
    проверитьПереводFoundation "$dir/Компоненты-даты" перевод-компонентов-даты компоненты-даты.o 271
    проверитьПереводFoundation "$dir/Пути-индексов" перевод-путей-индексов пути-индексов.o 47 "$dir/сверить-хеши.jq"
    проверитьПереводFoundation "$dir/Десятичные" перевод-десятичных десятичные.o 60
    bash "$dir/проверить-файл.sh" ./fum ./перевод-типов
    проверитьСФайлом Запись записи запись
    проверитьСФайлом Ресурс ресурса ресурс
}
if [[ ${2:-} == --переносимые-типы ]]; then
    проверитьПереносимыеТипы
    exit
fi
проверитьКодировки() {
    проверитьПоток Foundation/Encoding 48 перевод-кодировок Foundation/Encoding/ожидание.jsonl Foundation/Encoding/Доступность.diff
}
if [[ ${2:-} == --кодировки ]]; then
    проверитьКодировки
    exit
fi
input=данные/вход.jsonl
./fum --перевести-вызовы-в-swift <"$input" | cmp linux-перевод.swift -
"$swiftc" "${flags[@]}" linux-перевод.swift -o перевод
for exe in fum перевод; do
    if [[ $exe == fum ]]; then args=(--поток-нативных-вызовов); else args=(); fi
    "./$exe" "${args[@]}" <"$input" | jq -scS --arg parent "$$" --arg uid "$(id -u)" --arg gid "$(id -g)" '
      if (map(.["процесс"])|unique|length)!=1 or .[0]["процесс"]<=1 then error("PID") else .[] end |
      def check($value;$label):
          if .["результат"]==$value then .["результат"]=$label else error($label) end;
      if .id=="getpid" then check((.["процесс"]|tostring);"PID")
      elif .id=="getppid" then check($parent;"PPID")
      elif .id=="getuid" or .id=="geteuid" then check($uid;"UID")
      elif .id=="getgid" or .id=="getegid" then check($gid;"GID")
      else . end | del(.["процесс"])' | cmp ожидание.jsonl -
    echo "$exe OK"
done
file fum перевод
sha256sum linux-перевод.swift
проверитьПоток UniformTypeIdentifiers 14 перевод-mime UniformTypeIdentifiers/ожидание-linux.jsonl UniformTypeIdentifiers/Доступность.diff
проверитьПоток Foundation/Base64 44 перевод-base64 Foundation/Base64/ожидание.jsonl Foundation/Base64/Доступность.diff
проверитьКодировки
проверитьПереносимыеТипы
проверитьПоток Swift 362 перевод-кортежей
проверитьПоток Swift/FullWidth 324 перевод-полной-разрядности
проверитьПоток Swift/Text 58 перевод-текста
проверитьПоток Swift/UTF16 42 перевод-utf16
проверитьПоток Swift/Sequence 864 перевод-sequence
проверитьПоток Swift/Collection 354 перевод-collection
проверитьПоток Swift/Edits 192 перевод-edits
проверитьПоток Swift/Dictionary 260 перевод-dictionary
проверитьПоток Swift/Optional 447 перевод-optional
проверитьПоток Swift/Mutation 705 перевод-mutation
проверитьПоток Swift/Set 644 перевод-set
