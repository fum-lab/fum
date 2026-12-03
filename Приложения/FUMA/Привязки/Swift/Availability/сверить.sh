#!/bin/bash
# Из корня FUM. Обычный перевод сверяется отдельно от проверки с подготовленной памятью.
set -euo pipefail
base=Приложения/FUMA/Привязки
dir="$base/Swift/Availability"
testFile=Приложения/FUMA/macOS/Tests/ИсполнениеОператораTests/НативныеВызовыTests.swift
checkGuards() {
  local wanted found
  wanted=$(jq -r '
    ."операция" as $k |
    (if ($k|test("^Swift\\.(DecodingError|EncodingError)\\.debugDescription\\(")) then "26.4"
     elif ($k|startswith("Swift.Unicode.UTF8.ValidationError.")) or $k=="Swift.Duration.nanoseconds(Double)" then "26.0"
     elif $k=="Swift.Duration.microseconds(Double)" or $k=="Swift.Duration.==(Duration,Duration)" then null
     else error("другая операция") end) as $v |
    $k+"\tif #available(macOS 27.3, "+
    (if $v then "iOS \($v), tvOS \($v), watchOS \($v), visionOS \($v), " else "" end)+"*) {"' "$dir/проверка.jsonl")
  found=$(awk -F '"' '
    /try выполнить\(&память, "Swift\./ { print $2 "\t" prev }
    { prev=$0; sub(/^ +/, "", prev) }')
  [[ "$wanted" == "$found" ]] || { echo 'Различаются условия или порядок вызовов свойств и ошибок' >&2; exit 1; }
}
if [[ $# == 1 && $1 == --условия ]]; then checkGuards; exit 0; fi
[[ ( $# == 1 || ( $# == 2 && $2 == --только-подготовка ) ) && -x $1 ]] || exit 2
fum=$1
if [[ $# == 1 ]]; then
  checkGuards < "$dir/перевод.swift"
  bash "$base/проверить-перевод.sh" "$fum" Swift Availability
fi
# В отдельной сборке подготовить реальные ошибки перед первыми двумя вызовами.
input=$(head -n 2 "$dir/проверка.jsonl")
source=$(printf '%s\n' "$input" | "$fum" --перевести-вызовы-в-swift)
work=.fum-sdk/arm64-apple-macos27.3/проверка-Swift-Availability
mkdir -p "$work"
{
  awk '/^\/\/ Начало подготовки двух ошибок / { active=1; n++; next }
       /^\/\/ Конец подготовки двух ошибок\./ { active=0; m++; next }
       active { print }
       END { if (active || n!=1 || m!=1) exit 1 }' "$testFile"
  awk '{ print }
       /^    var память = ПамятьAPI\(\)$/ {
         n++
         print "    guard #available(macOS 27.3, *) else { exit(2) }"
         print "    let direct = try подготовитьОшибки(&память)"
         print "    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(direct) + Data([10]))"
       }
       END { if (n!=1) exit 1 }' <<<"$source"
} | xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -target arm64-apple-macos14.0 -module-cache-path "$work/cache" - -o "$work/с-ошибками"
printf '%s\n' "$input" | "$work/с-ошибками" |
  jq -es 'length==3 and (.[0]|length)==2 and all(.[0][];type=="string") and
    (.[1]."процесс"|type)=="number" and .[1]."процесс"==.[2]."процесс" and
    (.[1]|del(."процесс"))=={"id":"0","результат":.[0][0]} and
    (.[2]|del(."процесс"))=={"id":"1","результат":.[0][1]}' >/dev/null
echo 'Оба описания в сборке с подготовленной памятью совпали с прямым Swift.'
