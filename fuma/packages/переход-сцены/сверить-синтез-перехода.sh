#!/bin/bash
set -euo pipefail
umask 077

[[ $# -ge 3 && $1 == /* && $2 == /* && -x $1 && -x $2 ]]
probe=$1
runner=$2
shift 2
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
scratch=$(cd "$(mktemp -d)" && pwd -P)
printf 'Материалы сцены: %s\n' "$scratch" >&2

jq -cn '
    [-1,0,9,10][] as $scene | [-1,0,8,9,10][] as $event |
    ["кнопка","другая"][] as $target | [-1,0,1,2][] as $available |
    {"вход":{"адресЭлемента":"кнопка","адресНажатия":$target,
      "редакцияСцены":$scene,"редакцияНажатия":$event,"поверхностьДоступна":$available},
     "ожидание":(if $scene>=0 and $event==$scene and $target=="кнопка" and $available==1
                  then $scene+1 else -1 end)}
' > "$scratch/пробы.jsonl"

input() {
    printf '{"адресЭлемента":"кнопка","адресНажатия":"кнопка","редакцияСцены":%s,"редакцияНажатия":%s,"поверхностьДоступна":1}\n' "$1" "$2"
}

check() {
    local json=$1 expected=$2 actual
    actual=$(printf '%s\n' "$json" | "$probe" исполнить --определение "$graph" --вход текст |
        jq -er '."результат"."значение"')
    if [[ $actual != "$expected" ]]; then
        printf 'Расхождение на %s: ожидалось %s, получено %s\n' "$json" "$expected" "$actual" >&2
        return 1
    fi
    printf '%s\n' "$actual"
}

serial=0
for response in "$@"; do
    serial=$((serial + 1))
    [[ $(wc -c < "$response") -le 16384 ]]
    work="$scratch/$serial"
    mkdir "$work"
    graph="$work/определение.json"
    # Маркер максимума заменяется после JSON-кодирования, без округления числа.
    jq -ce '
      def field:
        type=="array" and length==3 and .[0]=="путь" and .[1]==["переменная","вход"]
        and (.[2] as $k | ["адресЭлемента","адресНажатия","редакцияСцены",
                            "редакцияНажатия","поверхностьДоступна"]|index($k)!=null);
      def expression:
        if type=="array" then
          if field then true
          elif .[0]=="если" and length==4 then .[1:4]|all(.[];expression)
          elif (.[0]=="меньше" or .[0]=="равно" or .[0]=="сложить") and length==3
            then .[1:3]|all(.[];expression)
          else false end
        else .==-1 or .==0 or .==1 or .=="INT64_MAX" end;
      ."выражение"|fromjson |
      if (expression and ([..|arrays]|length)<=100) then . else error("выражение вне профиля") end |
      {"схема":"fum.определение-оператора.2","идентификатор":"синтез-сцены",
       "версия":1,"правила":[],"определения":[],
       "шаги":[{"идентификатор":"редакция","оператор":"вычислить-JSON","аргументы":{"граф":{
         "схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":.
       }}}]}
    ' "$response" | sed 's/"INT64_MAX"/9223372036854775807/g' > "$graph"

    count=0
    while IFS= read -r row; do
        check "$(jq -ce '."вход"' <<< "$row")" "$(jq -ce '."ожидание"' <<< "$row")" > /dev/null
        count=$((count + 1))
    done < "$scratch/пробы.jsonl"
    [[ $count == 160 ]]
    check "$(input 9223372036854775807 9223372036854775807)" -1 > /dev/null
    check "$(input 9223372036854775806 9223372036854775806)" 9223372036854775807 > /dev/null
    next=$(check "$(input 41 41)" 42)
    check "$(input "$next" 41)" -1 > /dev/null
    printf '%s: 164 проверки\n' "$(basename "$response")" >&2

    jq -ce '."шаги"[0]."аргументы"."граф"."результат"=-1' "$graph" > "$work/неверное.json"
    first=false
    if ((serial % 2)); then first=true; fi
    jq -cnS --argjson first "$first" \
      --rawfile plan "$root/fuma/packages/история-версий/переход.json" \
      --rawfile wrong "$work/неверное.json" --rawfile proposed "$graph" '
        def case($address; $scene; $event; $answer):
          {"вход":({"адресЭлемента":"кнопка","адресНажатия":$address,"редакцияСцены":$scene,
                     "редакцияНажатия":$event,"поверхностьДоступна":1}|tojson),
           "ожидание":($answer|tojson)};
        {"план":($plan|@base64), "исходники":([$wrong,$proposed]|map(@base64)),
         "разрешённоеИмя":"синтез-сцены","архивПервым":$first,
         "пробы":[case("кнопка";33;33;34),case("кнопка";34;33;-1),case("другая";33;33;-1)]}
    ' > "$work/запрос.json"
    "$runner" "$work" --сравнить-библиотеку < "$work/запрос.json" > "$work/замер.json"
    jq -ce --arg model "$(basename "$response" .json)" '.[] | . + {"ответ":$model}' "$work/замер.json"
done
