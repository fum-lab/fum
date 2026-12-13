#!/bin/bash
set -euo pipefail
probe=$1
empty='{}'
graph=${2:-"$(dirname "$0")/навигация.json"}
state='{
  "читатель":"a","область":"doc","ревизия":12,
  "корни":{"холст":"c","исполнение":"f"},
  "узлы":{
    "c":{"связи":{"рисунок":"p","звук":"m"},"значение":"текст"},
    "p":{"связи":{},"значение":{"вид":"контур","версия":7}},
    "f":{"связи":{"результат":"p"},"значение":42},
    "m":{"связи":{},"пробел":"не-подключено"},
    "z":{"связи":{},"значение":"не из корней"}
  }
}'
check() {
    local actual
    actual=$(jq -cn --argjson state "$state" --arg cursor "$1" --arg op "$2" --arg edge "$3" --argjson patch "${5:-$empty}" '
      {"снимок":$state,"позиция":$cursor,"допуск":({"читатель":"a","область":"doc","ревизия":12}+$patch),
       "запрос":{"операция":$op,"имя":$edge}}' |
      "$probe" исполнить --определение "$graph" --вход текст |
      jq -ceS '."результат"."значение"|fromjson')
    [[ "$actual" == "$(jq -cS . <<< "$4")" ]] || { echo "$1 $2 $3 $actual" >&2; exit 1; }
}
check '' связи '' '{"ревизия":12,"связи":{"холст":"c","исполнение":"f"}}'
check '' перейти холст '{"ревизия":12,"позиция":"c"}'
check c связи '' '{"ревизия":12,"связи":{"рисунок":"p","звук":"m"}}'
check c перейти рисунок '{"ревизия":12,"позиция":"p"}'
check p читать '' '{"ревизия":12,"значение":{"вид":"контур","версия":7}}'
check f читать '' '{"ревизия":12,"значение":42}'
check f перейти результат '{"ревизия":12,"позиция":"p"}'
check m читать '' '{"ревизия":12,"пробел":"не-подключено"}'
check c перейти z '{"пробел":"нет-связи"}'
check '' перейти p '{"пробел":"нет-связи"}'
check '' читать '' '{"пробел":"нет-позиции"}'
check x связи '' '{"пробел":"нет-позиции"}'
check c удалить '' '{"пробел":"нет-операции"}'
check c читать '' '{"пробел":"нет-доступа"}' '{"читатель":"b"}'
check c читать '' '{"пробел":"нет-доступа"}' '{"область":"x"}'
check c читать '' '{"пробел":"другая-ревизия"}' '{"ревизия":11}'
echo 'FUMA: 16 проверок навигации'

# Каждая порция содержит один раздел реестра и ссылку на продолжение.
# Только адрес следующего узла доступен до перехода. Значения не подменяют описания источников.
registry="$(dirname "$0")/источники.json"
revision=$(shasum -a 256 "$registry" | cut -d' ' -f1)
request() {
    jq -cn --argjson state "$state" --arg cursor "$cursor" --arg op "$1" --arg name "${2:-}" \
        --arg revision "$revision" '
        {"снимок":$state,"позиция":$cursor,"допуск":{"читатель":"проверка","область":"реестр","ревизия":$revision},
         "запрос":{"операция":$op,"имя":$name}}' |
        "$probe" исполнить --определение "$graph" --вход текст |
        jq -ce --arg revision "$revision" '."результат"."значение"|fromjson|select(."ревизия"==$revision)'
}
walk() {
    local cursor='' name=начало state links result step=0
    local max
    max=$(jq '."источники"|length' "$registry")
    while ((step <= max)); do
        state=$(jq -ce --arg revision "$revision" --arg cursor "$cursor" '
          ."источники" as $list |
          (if $cursor=="" then -1 else ($cursor|tonumber) end) as $i |
          (($i+1)|tostring) as $next |
          {"читатель":"проверка","область":"реестр","ревизия":$revision,
           "корни":{"начало":"0"},"узлы":(
              (if $i+1<($list|length) then {($next):{}} else {} end) +
              (if $i<0 then {} else {($cursor):{
                  "связи":(if $i+1<($list|length) then {"дальше":$next} else {} end),
                  "значение":$list[$i]}} end))}' "$registry")
        links=$(request связи)
        if [[ -n $cursor ]]; then
            result=$(request читать)
            jq -ce '."значение"' <<<"$result"
        fi
        if jq -e '."связи"=={}' <<<"$links" >/dev/null; then return 0; fi
        cursor=$(request перейти "$name" | jq -er '."позиция"')
        name=дальше
        step=$((step+1))
    done
    return 1
}
expected=$(jq -cS '."источники"' "$registry")
actual=$(walk | jq -csS .)
[[ "$expected" == "$actual" && $(shasum -a 256 "$registry" | cut -d' ' -f1) == "$revision" ]]
jq -r '"FUMA: разделов \(length), полей \(map(."члены"|length)|add), явных пробелов \(map(select(has("пробел")))|length)"' <<<"$actual"

# Проверяем обе стороны перехода из снимка контекста к исходной сцене.
context="$(dirname "$graph")/../переход-сцены/контекст-агента.json"
scene='{"команды":"FUMA1 [[[0,1,1],[1,8,1],[1,8,3],[3]]]","ширина":720,"высота":480,"осьY":"вниз","запрос":9,"png":"образец"}'
for value in "$scene" null; do
    state=$(jq -cn --argjson scene "$value" '
        {"редакцияЗапроса":12,"редакцияХолста":1,"форматХолста":"image/png","байты":1,"текст":"x","инструкция":"i"}
        + if $scene==null then {} else {"сцена":$scene} end' |
        "$probe" исполнить --определение "$context" --вход текст |
        jq -ce '."результат"."значение"|fromjson|select(.messages|tostring|contains("FUMA1 [[[")|not)|."снимок"')
    grant=$(jq -c '{ "читатель":."читатель","область":."область"}' <<<"$state")
    check '' перейти холст '{"ревизия":12,"позиция":"c"}' "$grant"
    check c перейти сцена '{"ревизия":12,"позиция":"v"}' "$grant"
    if [[ $value == null ]]; then
        check v читать '' '{"ревизия":12,"пробел":"нет-команд-сцены"}' "$grant"
    else
        check v читать '' "$(jq -cn --argjson scene "$scene" '{"ревизия":12,"значение":$scene}')" "$grant"
    fi
done
echo 'FUMA: сцена и прежний растр'

state=$(jq -cn --argjson scene "$scene" '
    {"редакцияЗапроса":12,"редакцияХолста":2,"форматХолста":"text/plain","байты":1,"текст":"x","инструкция":"i",
     "последнийРисунок":{"редакция":1,"сцена":$scene}}' |
    "$probe" исполнить --определение "$context" --вход текст |
    jq -ce '."результат"."значение"|fromjson|select(.messages|tostring|contains("FUMA1 [[[")|not)|."снимок"')
check v читать '' '{"ревизия":12,"пробел":"нет-команд-сцены"}' "$grant"
check '' перейти история '{"ревизия":12,"позиция":"h"}' "$grant"
check h перейти рисунок '{"ревизия":12,"позиция":"last"}' "$grant"
check last читать '' "$(jq -cn --argjson scene "$scene" '{"ревизия":12,"значение":{"редакция":1,"сцена":$scene}}')" "$grant"
echo 'FUMA: рисунок после текстовой редакции'
