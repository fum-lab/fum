#!/bin/bash
# Из корня FUM. Второй аргумент — полное приложение или --выборка.
set -euo pipefail
export LC_ALL=C
[[ $# == 2 || ( $# == 3 && $3 == --добавить ) ]] || exit 2
gen=$1
fum=$2
b=Приложения/FUMA/Привязки
d=$b/Коды
s=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
out=.fum-sdk/arm64-apple-macos27.3/коды-со-строками
input=$d/проверка.jsonl
expected=$d/ожидание.jsonl
add=${3:-}
mkdir -p "$out"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization
       -num-threads 3 -module-cache-path "$out/cache")
sdk=(-target arm64-apple-macos27.3)
file(){
  [[ ! -L $1 ]] || exit 2
  if [[ -f $1 ]]; then cmp "$1" -
  elif [[ $add == --добавить ]]; then (set -C; cat > "$1")
  else echo "Нет файла $1" >&2; exit 1; fi
}
# Каждый набор сверяем целиком. В каталоге приложения выбираем только Коды*.swift.
sources(){
  local dir=$1 prefix=$2 mode=$3 name body n=0
  [[ ! -L $dir ]] || exit 2
  if [[ $mode == сборка || $add == --добавить ]]; then mkdir -p "$dir"; fi
  jq -er 'to_entries[] | [.key,(.value|@base64)] | @tsv' | (
    while IFS=$'\t' read -r name body; do
      [[ $name == "$prefix"* && $name =~ ^(Коды[A-Za-z_][A-Za-z0-9_]*|[A-Za-z_][A-Za-z0-9_]*|часть-[0-9]+|Основа)\.swift$ ]] || exit 2
      [[ ! -L "$dir/$name" ]] || exit 2
      if [[ $mode == сборка ]]; then
        printf '%s' "$body" | base64 -D > "$dir/$name"
      else
        printf '%s' "$body" | base64 -D | file "$dir/$name"
      fi
      n=$((n+1))
    done
    shopt -s nullglob
    local files=("$dir"/"$prefix"*.swift)
    [[ $n -gt 0 && ${#files[@]} == "$n" ]] || { echo "Состав $dir" >&2; exit 1; }
  )
}
"$gen" --файлы-кодов-sdk "$b/Библиотеки" | sources "$s" Коды исходник
"$gen" --образец-кодов-sdk "$b/Библиотеки" | sources "$d/Образец" '' исходник
xcrun --sdk macosx swiftc "${flags[@]}" "${sdk[@]}" -module-name direct "$d/Образец/"*.swift -o "$out/direct"
valuesSDK=$("$out/direct")
printf '%s\n' "$valuesSDK" | jq -e 'length>0 and all(.[];type=="string")' >/dev/null
printf '%s\n' "$valuesSDK" | file "$d/значения.json"
"$gen" --проверка-кодов-sdk "$b/Библиотеки" вход "$d/значения.json" | file "$input"
"$gen" --проверка-кодов-sdk "$b/Библиотеки" ожидание "$d/значения.json" | file "$expected"
translate(){ "$fum" --перевести-вызовы-в-swift --файлы; }
if [[ $fum == --выборка ]]; then
  c=$out/выборка
  "$gen" --регистрации-потока-sdk "$b/Библиотеки" --с-кодами --файлы < "$input" | sources "$c/регистрации" '' сборка
  fum=$c/fum
  xcrun --sdk macosx swiftc "${flags[@]}" "${sdk[@]}" -module-name fum "$s"/{КаталогAPI,ПотокНативныхВызовов}.swift \
    "$sim"/{main,ПривязкиAPI}.swift "$c/регистрации/"*.swift -o "$fum"
  src=$c/перевод
  translate < "$input" | sources "$src" '' сборка
  (cd "$c" && shasum -a 256 регистрации/*.swift перевод/*.swift) | file "$d/выборка-SHA256SUMS"
  program=$c/program
else
  src=$d/Перевод
  translate < "$input" | sources "$src" '' исходник
  sdk=(-target arm64-apple-macos14.0)
  program=$out/program
fi
# Без числового аргумента даже прежняя регистрация не вызовет аварийный конструктор.
bad='Accelerate.vImage.BufferType.init(rawValue:Int)'
request=$(jq -cn --arg k "$bad" '{id:"x","операция":$k,"аргументы":{}}')
reject(){
  local code=$1 message=$2 result status=0
  shift 2
  result=$(printf '%s\n' "$request" | "$@" 2>&1) || status=$?
  [[ $status == "$code" && $result == "$message" ]] || { echo "Неверный отказ $bad, код $status" >&2; exit 1; }
}
reject 1 "$bad — SDK требует BufferType.init(bufferTypeCode:model:)" "$gen" --регистрации-потока-sdk "$b/Библиотеки" --с-кодами --файлы
reject 2 "FUMA: отказ потока нативных вызовов: имя" "$fum" --перевести-вызовы-в-swift
printf '%s\n' "$request" | "$fum" --поток-нативных-вызовов |
  jq -es 'length==1 and .[0].id=="x" and .[0]."ошибка"=="неизвестная-операция"' >/dev/null
xcrun --sdk macosx swiftc "${flags[@]}" "${sdk[@]}" -module-name translated "$src/"*.swift -o "$program"
# Меняем только аргументы. Во всех режимах исходники перевода должны совпадать.
variant(){
  jq -cS -n --arg mode "$1" --arg field "$2" --slurpfile q "$input" --slurpfile a "$expected" --slurpfile valuesSDK "$d/значения.json" '
    def ctor: ."операция"|contains(".init(rawValue:");
    def pixel: ."операция"=="Metal.MTLPixelFormat.init(rawValue:UInt)";
    def tag: ."операция"=="Foundation.NSLinguisticTag.init(rawValue:String)";
    def textCtor: ctor and (."операция"|endswith("(rawValue:String)"));
    ("@a/е\u0308🙂\n\"\\"|tojson) as $text |
    if ([$q[]|select(tag and ."аргументы"."1"!=$text)]|length)!=1 or
       ($q|map(select(ctor))|length)!=($valuesSDK[0]|length) or ($q|length)!=($a|length) or
       ([$q[]|select(pixel and ."аргументы"."1"!="80")]|length)!=1 then error("состав") else . end |
    range(0;$q|length) as $i | $q[$i] as $r |
    (if $i==0 then {"операция":""} else $q[$i-1] end) as $p |
    if $a[$i].id != $r.id then error("порядок")
    elif $mode=="строка" and ($r|tag) and $field=="вход" then $r|."аргументы"."1"=$text
    elif $mode=="строка" and ($p|tag) and $field=="ответы" then $a[$i]|."результат"=$text
    elif $mode=="тип" and ($r|textCtor) then
      if $field=="вход" then $r|."аргументы"."1"="42"
      else {id:$r.id,"ошибка":"неверные-аргументы"} end
    elif $mode=="тип" and $field=="ответы" and
         (($p|textCtor) or ($i>=2 and ($q[$i-2]|textCtor))) then
      {id:$r.id,"ошибка":"неизвестная-ссылка"}
    elif $mode=="отказ" and ($p|ctor) then
      if ($r."операция"|contains(".rawValue(")|not) then error("чтение")
      elif $field=="вход" then $r|."аргументы"={}
      else {id:$r.id,"ошибка":"неверные-аргументы"} end
    elif $field=="вход" then (if $mode=="цвет" and ($r|pixel) then $r|."аргументы"."1"="80" else $r end)
    elif $mode=="цвет" and ($p|pixel) then $a[$i]|."результат"="80"
    else $a[$i] end'
}
check(){
  local mode=$1; shift
  if [[ $mode == исходный ]]; then
    "$@" < "$input" | jq -cS 'del(."процесс")' | cmp "$expected" -
  else
    local answers
    answers=$(variant "$mode" ответы)
    variant "$mode" вход | "$@" | jq -cS 'del(."процесс")' | cmp <(printf '%s\n' "$answers") -
  fi
}
for mode in исходный цвет строка тип отказ; do
  if [[ $mode != исходный ]]; then variant "$mode" вход | translate | sources "$src" '' сверка; fi
  check "$mode" "$fum" --поток-нативных-вызовов
  check "$mode" "$program"
  echo "$mode $(wc -l < "$input") OK"
done
