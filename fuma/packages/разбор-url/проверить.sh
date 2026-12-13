#!/bin/bash
set -euo pipefail
runner=${1:?Нужен путь к ПроверкаТранслитерации}
work=${2:?Нужен новый каталог проверки}
dir=$(cd "$(dirname "$0")" && pwd -P)
mkdir "$work"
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
jq -c 'map(.["вход"]|tojson)' "$work/случаи.json" > "$work/входы.json"
verify(){
  jq -se --slurpfile cases "$work/случаи.json" '
    .[0] as $a | $cases[0] as $c |
    if ($a|length)!=($c|length) then error("Число ответов")
    else [range($c|length) as $i | select($c[$i]["ожидание"]!=$a[$i]) | [$c[$i],$a[$i]]] |
    if length==0 then ($a|length) else error(.[0]|tojson) end end'
}
"$runner" FUMA "$dir/поле.json" "$work/входы.json" 1 |
  jq -ce '[.["результаты"][] | .["наблюдение"]["результат"]["значение"]|fromjson]' | verify
bash "$dir/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" "$(dirname "$runner")" "$work/swift" "$dir/поле.json"
"$work/swift/граф" < "$work/входы.json" | jq -ce 'map(fromjson)' | verify
