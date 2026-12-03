#!/bin/bash
# Из корня FUM. Сборки переводов всех ключей служат только проверке компоновки.
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к собранному fum}
build=${2:?Укажите новый абсолютный каталог компилятора}
[[ $# == 2 && "$build" == /* && -x "$fum" ]] || exit 2
b=Приложения/FUMA/Привязки
target=arm64-apple-macos27.3
modules=$(jq -er --arg t "$target" '.[$t] | if length>0 and all(.[];test("\\A[A-Za-z_][A-Za-z0-9_]*\\z")) then .[] else error("профиль") end' "$b/дополнения-sdk.json")
sdk=$(xcrun --sdk macosx --show-sdk-path)
mkdir "$build"
flags=(-module-name FUMAProbe -swift-version 6 -strict-concurrency=complete -warnings-as-errors
       -whole-module-optimization -sdk "$sdk" -target arm64-apple-macos14.0 -module-cache-path "$build/cache"
       -Xlinker -fatal_warnings)
total=0
linked='{}'
matched='{}'
hash(){ shasum -a 256 "$1" | awk '{print $1}'; }
while IFS= read -r module; do
  release="$b/$module/$target"
  (cd "$release" && shasum -a 256 -c SHA256SUMS >/dev/null)
  expected=$(awk -F '\t' -v m="$module" 'NR==2 && $1==m {n=$2} END{if(NR!=2 || n+0<=0)exit 1; print n}' "$release/охват.tsv")
  # Пустые аргументы задают только порядок перевода. Эту программу не запускаем.
  awk -F '"' -v n="$expected" '/^        добавить/ {if(NF<3 || seen[$2]++)exit 1; print $2; ++k} END{if(k!=n)exit 1}' "$release"/модуль-*.swift |
    jq -Rc '{id:(input_line_number|tostring),"операция":.,"аргументы":{}}' |
    "$fum" --перевести-вызовы-в-swift |
    xcrun --sdk macosx swiftc "${flags[@]}" - -o "$build/$module"
  total=$((total+expected))
  digest=$(hash "$release/SHA256SUMS")
  linked=$(jq -n --arg m "$module" --argjson n "$expected" --arg sha "$digest" --argjson prev "$linked" \
    '$prev + {($m):{"скомпоновано":$n,"sha256Манифеста":$sha}}')
done <<< "$modules"
test "$total" -gt 0

# Исполняем только заданные сценарии с независимыми ожиданиями.
for module in CoreAIAsset ShaderGraph; do
  d="$b/$module/Проверка"
  count=$(jq -s 'length' "$d/вход.jsonl")
  test "$count" -gt 0
  test "$count" -eq "$(jq -s 'length' "$d/ожидание.jsonl")"
  "$fum" --поток-нативных-вызовов < "$d/вход.jsonl" |
    jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
  "$fum" --перевести-вызовы-в-swift < "$d/вход.jsonl" |
    xcrun --sdk macosx swiftc "${flags[@]}" - -o "$build/$module-test"
  "$build/$module-test" < "$d/вход.jsonl" |
    jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
  input=$(hash "$d/вход.jsonl")
  expected=$(hash "$d/ожидание.jsonl")
  matched=$(jq -n --arg m "$module" --argjson n "$count" --arg a "$input" --arg b "$expected" --argjson prev "$matched" \
    '$prev + {($m):{"совпалоВОбоихРежимах":$n,"sha256Входа":$a,"sha256Ожидания":$b}}')
done
os=$(sw_vers -productVersion)
version=$(xcrun --sdk macosx --show-sdk-version)
swift=$(xcrun swiftc --version | head -1)
jq -nS --arg os "$os" --arg sdk "$version" --arg swift "$swift" --arg target "$target" \
  --argjson n "$total" --argjson linked "$linked" --argjson matched "$matched" \
  '{"схема":1,"система":$os,"sdk":$sdk,"компилятор":$swift,"цельВыпуска":$target,
    "цельПеревода":"arm64-apple-macos14.0","скомпоновано":$n,"модули":$linked,
    "рантаймИПеревод":$matched}'
