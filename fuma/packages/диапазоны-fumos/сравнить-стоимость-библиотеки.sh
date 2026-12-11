#!/bin/bash
set -euo pipefail
umask 077

[[ $# == 1 && $1 == /* && -x $1 ]]
runner=$1
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
scratch=$(cd "$(mktemp -d)" && pwd -P)
printf 'Измерения и входы: %s\n' "$scratch" >&2
definition=fuma/packages/диапазоны-fumos/определение.json
git -C "$root" show "e9f05b297f3df199cf60263abfed5f2cbd128f49:$definition" > "$scratch/old.json"
git -C "$root" show "4a0b79a5c4f8ab7295b0887d3d24dcb9bac65205:$definition" > "$scratch/new.json"
jq -cnS --rawfile plan "$root/fuma/packages/история-версий/переход.json" \
    --rawfile before "$scratch/old.json" --rawfile after "$scratch/new.json" '
    def json: walk(if type=="object" then to_entries|sort_by(.key)|from_entries else . end)|tojson;
    {"начало":[1,4294967294],"aarch64":[0,4],"rv64":[0,2],"данные":[0,1]} as $base |
    {"статус":"отказ","диапазоны":null} as $rejected |
    {"статус":"принят","диапазоны":{
      "aarch64":{"начало":[1,4294967294],"конец":[2,2]},
      "rv64":{"начало":[2,2],"конец":[2,4]},
      "данные":{"начало":[2,4],"конец":[2,5]}}} as $accepted |
    {"план":($plan|@base64), "исходники":([$before,$after]|map(@base64)),
     "пробы":[
       {"вход":($base+{"верхняя-граница":[2,4]}|json),"ожидание":($rejected|json)},
       {"вход":($base+{"верхняя-граница":[2,5]}|json),"ожидание":($accepted|json)},
       {"вход":($base+{"верхняя-граница":[1,4294967295]}|json),"ожидание":($rejected|json)}
     ]}
' > "$scratch/запрос.json"

for run in {1..5}; do
    mkdir "$scratch/$run"
    first=false
    if ((run % 2)); then first=true; fi
    jq -ce --argjson first "$first" '. + {"архивПервым":$first}' "$scratch/запрос.json" |
        "$runner" "$scratch/$run" --сравнить-библиотеку > "$scratch/$run.json"
    jq -ce --argjson run "$run" '.[] | . + {"серия":$run}' "$scratch/$run.json"
done
