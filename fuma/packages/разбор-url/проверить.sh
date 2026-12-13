#!/bin/bash
set -euo pipefail
runner=${1:?Нужен путь к ПроверкаТранслитерации, fum-text-window или fum}
work=${2:?Нужен новый каталог проверки}
dir=$(cd "$(dirname "$0")" && pwd -P)
mkdir -m 700 "$work"
work=$(cd "$work" && pwd -P)
case ${3:-поле} in
  адрес|гости|пакет|журнал)
    node "$dir/адрес.mjs" > "$work/адрес.json"
    graph="$work/адрес.json"
    jq -e 'map({"вход":{"байты":(.["байты"] // (.["адрес"] | if test("^[ -~]*$") then explode else error("Нужны байты") end))}, "ожидание":.["ожидание"]})' "$dir/адреса.json" > "$work/случаи.json"
    ;;
  поле)
    graph="$dir/поле.json"
jq -cn '
  def test($field;$bytes;$error):
    {"вход":{"поле":$field,"байты":$bytes},"ожидание":(if $error==null then {"начало":0,"конец":($bytes|length)} else {"отказ":$error[0],"смещение":$error[1]} end)};
  ["пользователь","пароль","путь","запрос","фрагмент"] as $fields |
  [($fields[] as $f |
    ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~!$&\u0027()*+,;=:" +
      (if $f=="путь" then "/@" elif $f=="запрос" or $f=="фрагмент" then "/@?" else "" end)|explode) as $ok |
    (range(256) as $b | test($f;[$b];if $b==37 then ["кодировка",0] elif $ok|index($b)!=null then null else ["символ",0] end)),
    ("0123456789ABCDEF"|explode) as $hex |
    ($hex[] as $hi | $hex[] as $lo | test($f;[37,$hi,$lo];null)),
    test($f;([range(63)|65]+[37,52,49]);null),
    test($f;([range(128)|65]+[37,52]);["кодировка",128]),
    test($f;[];null),test($f;[65,-1];["не-байт",1]),test($f;[256];["не-байт",0]),
    (["%00","%D0%81","a%2fb%3F","%ff","x%25%20"][]|test($f;explode;null)),
    (["%","%A","%GG","%0g","%g1","%%0"][]|test($f;("ab"+.|explode);["кодировка",2])),
    test($f;("%20X%g1#"|explode);["кодировка",4]),test($f;[35,37];["символ",0])),
    test("хост";[];["поле",0])] ' > "$work/случаи.json"
    ;;
  *) exit 2 ;;
esac
if [[ ${3:-} == гости ]]; then
    jq -e 'if length > 0 and .[0]."ожидание"."путь" == [19,25]
        then .[0]."ожидание"."путь"[1] += 1 else error("Проверьте контрольный адрес") end' \
        "$work/случаи.json" > "$work/контроль.json"
    inputs=("$work/адрес.json" "$work/случаи.json" "$work/контроль.json")
    bash "$dir/../три-исполнителя/RISC-V/проверить-выбор-кадра-ucd.sh" --граф "${inputs[@]}"
    bash "$dir/../../../Приложения/FUMA/Симуляторы/ARM64/проверить.sh" --vz-граф "${inputs[@]}"
    exit 0
fi
jq -c 'map(.["вход"]|tojson)' "$work/случаи.json" > "$work/входы.json"
verify(){
  jq -se --slurpfile cases "$work/случаи.json" '
    .[0] as $a | $cases[0] as $c |
    if length!=1 or ($c|length)==0 or ($a|length)!=($c|length) then error("Число ответов")
    else [range($c|length) as $i | select($c[$i]["ожидание"]!=$a[$i]) | [$c[$i],$a[$i]]] |
    if length==0 then ($a|length) else error(.[0]|tojson) end end'
}
if [[ ${3:-} == журнал ]]; then
    journal="$work/журнал"
    mkdir -m 700 "$journal"
    index=0
    while IFS= read -r input; do
        printf '%s' "$input" > "$work/вход.json"
        "$runner" --выполнить-оператор --определение "$graph" --вход "$work/вход.json" \
            --тип-входа текст --журнал "$journal" > "$work/квитанция-$index.json"
        index=$((index + 1))
    done < <(jq -cr '.[]."вход"' "$work/случаи.json")
    mv "$graph" "$work/исходное-определение.json"
    mv "$work/вход.json" "$work/последний-вход.json"
    cp "$journal/сегмент.fumobs" "$work/до-повтора.fumobs"
    for ((i=0; i<index; i++)); do
        receipt="$work/квитанция-$i.json"
        id=$(jq -er '."квитанция"."описание"."идентификатор"' "$receipt")
        replay="$work/повтор-$i.json"
        "$runner" --повторить-оператор "$id" --журнал "$journal" > "$replay"
        jq -e --slurpfile original "$receipt" '
            ."наблюдение" == $original[0]."наблюдение" and
            ."квитанция"."хэш" == $original[0]."квитанция"."хэш" and
            ."квитанция"."описание"."идентификатор" != $original[0]."квитанция"."описание"."идентификатор"
        ' "$replay" >/dev/null
        jq -ce '."наблюдение"."результат"."значение" | fromjson' "$replay"
    done | jq -s '.' | verify
    size=$(wc -c < "$work/до-повтора.fumobs")
    cmp "$work/до-повтора.fumobs" <(head -c "$size" "$journal/сегмент.fumobs")
    [[ $(wc -c < "$journal/сегмент.fumobs") -gt $size ]]
    exit 0
fi
if [[ ${3:-} == пакет ]]; then
    node --input-type=module - "$runner" "$work/случаи.json" <<'JS' | verify
import {execFileSync} from 'node:child_process';
import {readFileSync} from 'node:fs';

const [runner, cases] = process.argv.slice(2);
const run = (args, input) => JSON.parse(execFileSync(runner, args, {
  encoding: 'utf8',
  timeout: 5000,
  input,
}));
const results = JSON.parse(readFileSync(cases)).map(({вход}) => {
  const bytes = Buffer.from(вход.байты);
  return run(['--разобрать-url-байты'], bytes);
});
const textProbe = 'https://h/p%2Fq';
const text = run(['--разобрать-url', textProbe]);
const raw = run(['--разобрать-url-байты'], Buffer.from(textProbe));
if (JSON.stringify(text) !== JSON.stringify(raw)) throw Error('Разошлись текстовый и побайтовый входы');
console.log(JSON.stringify(results));
JS
    exit 0
fi
"$runner" FUMA "$graph" "$work/входы.json" 1 |
  jq -ce '[.["результаты"][] | .["наблюдение"]["результат"]["значение"]|fromjson]' | verify
bash "$dir/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" "$(dirname "$runner")" "$work/swift" "$graph"
"$work/swift/граф" < "$work/входы.json" | jq -ce 'map(fromjson)' | verify
if [[ ${3:-поле} == адрес ]]; then
    jq 'map(select(.["ожидание"]["отказ"]==null))' "$dir/адреса.json" |
      xcrun swift -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$dir/сверка.swift"
fi
if [[ ${3:-поле} == поле ]]; then
    catalog="$dir/../../../Приложения/FUMA/macOS/Sources/ИсполнениеОператора/КаталогAPI.swift"
    node "$dir/защита-swift.mjs" > "$work/защита.inc"
    sed -n '/Начало выпуска защиты URL/,/Конец выпуска защиты URL/p; /Начало регистраций полей URL/,/Конец регистраций полей URL/p' "$catalog" |
        cmp - "$work/защита.inc"
    {
        echo 'enum Проверка {'
        sed -n '/private static func допускаетURL/,/^    }$/p' "$work/защита.inc"
        cat <<'SWIFT'
    static func проверить() {
        var count = 0
        while let line = readLine() {
            let parts = line.split(separator: " ", omittingEmptySubsequences: false)
            let bytes = parts[2].split(separator: ",").map { UInt8($0)! }
            let value = String(decoding: bytes, as: UTF8.self)
            precondition(допускаетURL(value, UInt8(parts[0])!) == (parts[1] == "true"), line)
            count += 1
        }
        precondition(count > 0)
        print(count)
    }
}
Проверка.проверить()
SWIFT
    } > "$work/допуск.swift"
    jq -r '.[] | ."вход" as $i |
        select($i."поле"!="хост" and all($i."байты"[]; .>=0 and .<=255)) |
        [({"пользователь":2,"пароль":2,"путь":3,"запрос":4,"фрагмент":4}[$i."поле"]),
        (."ожидание"."отказ"==null), ($i."байты"|join(","))] | join(" ")' "$work/случаи.json" |
        xcrun swift -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$work/допуск.swift"
fi
