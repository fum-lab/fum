#!/bin/bash
# Из корня FUM на Apple Silicon. В каталоге сборки остаются только продукты компилятора.
set -euo pipefail
export LC_ALL=C
[[ $(uname -m) == arm64 ]] || exit 2
catalog=
if (( $# != 0 )); then
  [[ $# == 2 && $1 == --формы && -r $2 ]] || exit 2
  catalog=$2
fi
wordsByGraph='[]'
a64=Приложения/FUMA/Симуляторы/ARM64
p=fuma/packages/три-исполнителя
d=$p/ARM64
proj=Прототипы/память-структурирующих-операторов
build=.fum-sdk/граф-три-исполнителя
if [[ -n ${FUMA_A64_OUTPUT:-} ]]; then
  [[ "$FUMA_A64_OUTPUT" == /* ]] || exit 2
  build="$FUMA_A64_OUTPUT/четыре-исполнителя"
  mkdir -p "$build"
fi
if [[ -n ${FUMA_A64_GRAPH_PROBE:-} ]]; then
  run=$FUMA_A64_GRAPH_PROBE
  [[ "$run" == /* && -x "$run" ]] || exit 2
else
  run=$build/debug/FUMStructuringOperatorMemoryProbe
  swift build --package-path "$proj" --scratch-path "$build" --jobs 3 --product FUMStructuringOperatorMemoryProbe >&2
fi
flags=(-O -swift-version 6 -strict-concurrency=complete -warnings-as-errors -parse-as-library)
sha() { shasum -a 256 | cut -d' ' -f1; }
# /usr/bin/time пишет три строки после успешного выхода. Прочую диагностику не принимаем за время.
seconds() {
  awk 'NR==1 && $1=="real" && $2~/^[0-9]+[.][0-9]+$/ {t=$2;ok=1}
       END {if (!ok || NR!=3) exit 1; print t}'
}
textSize() {
  xcrun size -m "$1" | awk '/Section \(__TEXT, __text\):/ {n+=$NF} END {if (!n) exit 1; print n}'
}
graph() {
  local answer status
  if answer=$(printf '%s' "$2" | "$run" исполнить --определение "$1" --вход текст 2>&1); then
    jq -er '."результат"."значение" | strings' <<< "$answer"
  else
    status=$?
    if [[ $status != 1 ]] || ! jq -e '."код" == "диапазон-JSON" or ."код" == "деление-JSON" or ."код" == "переполнение-JSON"' <<< "$answer" >/dev/null; then
      printf '%s\n' "$answer" >&2
      return 1
    fi
    echo отказ
  fi
}
os=$(sw_vers -productVersion)
cpu=$(/usr/sbin/sysctl -n machdep.cpu.brand_string)
compiler=$(xcrun swiftc --version 2>&1)
nodeVersion=$(node --version)
translator=$(sha < "$p/переводчик.json")
[[ -n $os && -n $cpu && -n $compiler && -n $nodeVersion && -n $translator ]] || exit 1
# В текущем ABI сравнение материализуется в явно заданные 1 и 0.
jq '."шаги"[0]."аргументы"."граф"."результат"[2] = 2' "$d/меньше.json" |
  "$run" исполнить --определение "$p/переводчик.json" --вход текст |
  jq -e '."результат"."значение" | fromjson | ."статус" == "неподдерживаемая-программа"' >/dev/null
# Неподдерживаемая форма цепочки отклоняется до выпуска.
for mutation in '.["переменные"][4]."значение"=4' \
                '.["переменные"][4]."значение"[2]=7' \
                '.["переменные"][4]."значение"[0]=8' \
                '.["переменные"][3]."значение"[1][1]="следующий"'; do
  jq '."шаги"[0]."аргументы"."граф" |= ('"$mutation"')' "$d/цепочка.json" |
    "$run" исполнить --определение "$p/переводчик.json" --вход текст |
    jq -e '."результат"."значение" | fromjson | ."статус" == "неподдерживаемая-программа"' >/dev/null
done
jq '."шаги"[0]."аргументы"."граф"."переменные"[4]."значение"[2]=["переменная","узел"]' "$d/цепочка-двух-умножений.json" |
  "$run" исполнить --определение "$p/переводчик.json" --вход текст |
  jq -e '."результат"."значение" | fromjson | ."статус" == "неподдерживаемая-программа"' >/dev/null
# Каждый префикс исходной цепочки имеет независимый ожидаемый результат.
expected_prefix=(15 105 108 111 5)
for nodes in 1 2 3 4 5; do
  prefix=$(jq -c --argjson count "$nodes" '."шаги"[0]."аргументы"."граф" |= (
    if $count < 5 then ."результат" = ."переменные"[$count+2]."значение"
      | ."переменные" = ."переменные"[:($count+2)]
    else . end)' "$d/цепочка-пяти.json")
  bytes=$("$run" исполнить --определение "$p/переводчик.json" --вход текст <<< "$prefix" |
    jq -ce '."результат"."значение" | fromjson | .wasm | arrays')
  node -e '
    const bytes = JSON.parse(require("fs").readFileSync(0, "utf8"));
    const run = new WebAssembly.Instance(new WebAssembly.Module(Uint8Array.from(bytes))).exports.run;
    if (run(3n, 5n, 7n) !== BigInt(process.argv[1])) process.exit(1);
  ' "${expected_prefix[nodes-1]}" <<< "$bytes"
done
for mutation in '.["переменные"][3]."значение"[1][1]="второй"' \
                '.["переменные"][6]."имя"="вход" | ."результат"=["побитовое-и",["переменная","а"],["переменная","б"]]' \
                '.["переменные"][0]."значение"[2]=-2000000' \
                '.["переменные"] += [{"имя":"лишний","значение":."результат"}] | ."результат"=["сложить",["переменная","лишний"],["переменная","а"]]'; do
  jq '."шаги"[0]."аргументы"."граф" |= ('"$mutation"')' "$d/цепочка-пяти.json" |
    "$run" исполнить --определение "$p/переводчик.json" --вход текст |
    jq -e '."результат"."значение" | fromjson | . == {"статус":"неподдерживаемая-программа"}' >/dev/null
done
results=[]

names=$(jq -er '
  if type == "array" and length > 0
     and all(.[]; (."граф" | strings | test("^[a-zа-яё][a-zа-яё0-9-]*$")) == true and
         (has("быстрыйОтвет") or has("режим")) and
         (if has("режим") then ."режим" == ("--" + ."граф") or
             (."граф" == "программа" and ."режим" == "--границы") else true end))
     and length == (unique_by(."граф") | length)
     and ([.[]."режим" | strings] | length == (unique | length))
  then .[]."граф"
  else error("Неверный перечень эталонов ARM64")
  end' "$d/эталоны.json")
while IFS= read -r name; do
  file=$d/$name.json
  case $name in
    программа)
      file=$p/программа.json
      cases=$(jq -ce 'map({"вход":(."вход"|map(tostring)),"ответ":(."ответ" // "отказ"|tostring)})' "$p/входы.json")
      [[ $(jq length <<< "$cases") == 9 ]] || exit 1 ;;
    произведение)
      cases='[{"вход":["1000000","1000000","1000000"],"ответ":"1000000000000000000"},
              {"вход":["-999999","999999","999999"],"ответ":"-999997000002999999"},
              {"вход":["-9223372036854775808","0","0"],"ответ":"отказ"},
              {"вход":["0","9223372036854775807","0"],"ответ":"отказ"}]' ;;
    перестановка)
      cases='[{"вход":["2","3","4"],"ответ":"11"},{"вход":["-8","5","3"],"ответ":"-19"},
              {"вход":["0","0","-1000001"],"ответ":"отказ"}]' ;;
    *)
      cases=$(jq -ce 'map({"вход":(."вход"|map(tostring)),"ответ":(."ответ" // "отказ"|tostring)})' "$d/$name-входы.json") ;;
  esac
  # Сохраняем оба потока в памяти, включая время общего перевода.
  timed=$({ /usr/bin/time -p "$run" исполнить --определение "$p/переводчик.json" --вход текст < "$file"; } 2>&1)
  translate=$(tail -3 <<< "$timed" | seconds)
  code=$(sed '$d' <<< "$timed" | sed '$d' | sed '$d' | jq -ce '."результат"."значение"|fromjson|select(.arm64 and .swift and .wasm)')
  asm() { jq -ej .arm64 <<< "$code"; }
  native() { jq -ej .swift <<< "$code"; }
  source=$d/$name.swift
  if [[ $name == программа ]]; then
    source=$p/Вычисление.swift
    asm | cmp "$p/Вычисление.s" -
    jq -e .wasm <<< "$code" | cmp "$p/модуль.json" -
  else
    asm | cmp "$d/$name.s" -
    jq -e .wasm <<< "$code" | cmp "$d/$name.wasm.json" -
  fi
  native | cmp "$source" -
  arm=$build/$name-arm.o
  sw=$build/$name-swift.o
  armTime=$(asm | /usr/bin/time -p xcrun clang -arch arm64 -x assembler -c - -o "$arm" 2>&1 | seconds)
  if [[ -n $catalog ]]; then
    map="$build/$name-swift-выходы.json"
    jq -n --arg harness "$d/Сравнение.swift" --arg source "$source" \
      --arg harnessObject "$build/$name-compare.o" --arg swiftObject "$sw" \
      '{($harness):{object:$harnessObject},($source):{object:$swiftObject}}' > "$map"
    swiftTime=$(/usr/bin/time -p xcrun swiftc "${flags[@]}" -module-name Arithmetic \
      -output-file-map "$map" -save-temps -import-objc-header "$d/Вызов.h" \
      "$d/Сравнение.swift" "$source" "$arm" -o "$build/$name-run" 2>&1 | seconds)
    swiftMetric=сборкаСтендаSwift
  else
    swiftTime=$(native | /usr/bin/time -p xcrun swiftc "${flags[@]}" -module-name Arithmetic -emit-object - -o "$sw" 2>&1 | seconds)
    xcrun swiftc "${flags[@]}" -import-objc-header "$d/Вызов.h" "$d/Сравнение.swift" "$source" "$arm" -o "$build/$name-run"
    swiftMetric=сборкаSwift
  fi
  if [[ $name == программа ]]; then
    measured=$("$build/$name-run" --измерить <<< "$cases")
  else
    measured=$("$build/$name-run" <<< "$cases")
  fi
  expected=$(jq -ce 'map(."ответ")' <<< "$cases")
  rows=$(jq -er '.[] | "[" + (."вход"|join(",")) + "]"' <<< "$cases")
  interpreted=$(while IFS= read -r row; do graph "$file" "$row" || exit 1; done <<< "$rows" | jq -Rsc 'split("\n")[:-1]')
  wasm=$(jq -c .wasm <<< "$code" | node -e '
    const bytes = JSON.parse(require("fs").readFileSync(0,"utf8"));
    const run = new WebAssembly.Instance(new WebAssembly.Module(Uint8Array.from(bytes))).exports.run;
    console.log(JSON.stringify(JSON.parse(process.argv[1]).map(row => {
      try { return String(run(...row.вход.map(BigInt))); }
      catch (e) {
        if (e instanceof WebAssembly.RuntimeError && /unreachable/i.test(e.message)) return "отказ";
        throw e;
      }
    })));' "$cases")
  armBytes=$(textSize "$arm")
  swiftBytes=$(textSize "$sw")
  graphHash=$(sha < "$file")
  armHash=$(asm | sha)
  swiftHash=$(native | sha)
  wasmHash=$(jq -c .wasm <<< "$code" | sha)
  results=$(jq -cen --argjson previous "$results" --arg name "$name" --argjson cases "$cases" \
    --argjson expected "$expected" --argjson graph "$interpreted" --argjson wasm "$wasm" --argjson native "$measured" \
    --argjson translate "$translate" --argjson armTime "$armTime" --argjson swiftTime "$swiftTime" --arg swiftMetric "$swiftMetric" \
    --argjson armSize "$armBytes" --argjson swiftSize "$swiftBytes" \
    --arg sha "$graphHash" --arg arm "$armHash" --arg swift "$swiftHash" \
    --arg wasmHash "$wasmHash" '
    if $expected != $graph or $expected != $wasm or $expected != $native."совпалиSwiftИARM64"
       or $armSize <= 0 or $swiftSize <= 0 then error("расхождение " + $name)
    else $previous + [{"граф":$name,"примеры":$cases,"интерпретатор":$graph,"wasm":$wasm,"исполнение":$native,
      "sha256":{"граф":$sha,"arm64":$arm,"swift":$swift,"wasmJSON":$wasmHash},
      "секунды":{"общийПеревод":$translate,"сборкаARM64":$armTime,($swiftMetric):$swiftTime},
      "байтыКода":{"arm64":$armSize,"swift":$swiftSize}}] end')
  if [[ -n $catalog ]]; then
    words=$("${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}/llvm-objdump" -d "$arm" \
      | awk '$1 ~ /^[0-9a-fA-F]+:$/ && length($2) == 8 && $2 ~ /^[0-9a-fA-F]+$/ {print $2}' \
      | jq -eRsc 'split("\n") | map(select(length > 0)) | select(length > 0)')
    wordsByGraph=$(jq -c --arg name "$name" --argjson words "$words" \
      '. + [{"граф": $name, "слова": $words}]' <<< "$wordsByGraph")
  fi
  echo "$name — совпали четыре исполнителя" >&2
done <<< "$names"
[[ $(sha < "$p/переводчик.json") == "$translator" ]] || exit 1
machine=null
if [[ -n $catalog ]]; then
  words=$(jq -c '[.[]."слова"[]] | unique' <<< "$wordsByGraph")
  matches=$(jq -ce -L "$a64" --slurpfile words <(printf '%s\n' "$words") \
    -f "$a64/сверить-кодировку-a64.jq" "$catalog")
  machine=$(jq -cn --argjson graphs "$wordsByGraph" --argjson matches "$matches" \
    '{"графы": $graphs, "формыПоСловам": $matches}')
fi
jq -n --argjson machine "$machine" --argjson runs "$results" --arg os "$os" --arg cpu "$cpu" \
  --arg swift "$compiler" --arg node "$nodeVersion" --arg sha "$translator" \
  '{"схема":"fuma.arm64.1","macOS":$os,"процессор":$cpu,"swift":$swift,"node":$node,"переводчикSHA256":$sha,"прогоны":$runs} + if $machine == null then {} else {"машинныйКод":$machine} end'
