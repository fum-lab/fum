#!/bin/bash
set -euo pipefail
if [[ ${2:-} == --сверить-отказы ]]; then
    [[ $# == 2 ]] || exit 2
    sha=(shasum -a 256)
    if command -v sha256sum >/dev/null; then sha=(sha256sum); fi
    if [[ ! -f $1 || $("${sha[@]}" < "$1" | cut -d' ' -f1) != 3e45917051a7e8607615ffef7c1680d28820d4d0888612a1168295728381f34d ]]; then
        echo "Не совпали описания отказов: $1" >&2
        exit 65
    fi
    exit 0
fi
fum=${1:?Нужен исполняемый файл FUMA}
shift
family=${1:?Нужно семейство Foundation}
shift
exact=false
dir=$(dirname "$0")
if [[ $family == --границы-url ]]; then
    translated=${1:?Нужен перевод типов}
    shift
    inputs="$dir/проверка.jsonl"
    fields='{"104":"ok%GG","106":"ok%","108":"/ok%A","110":"q=%0g","112":"part#1"}'
    if [[ $translated == --пары ]]; then
        jq -cse --argjson fields "$fields" '[.[] | select(.id=="86" or .id=="92" or ($fields[.id] != null)) |
          [."операция", ("FUMA.URLComponents." + (if .id=="86" then "1" elif .id=="92" then "2" else "3" end))]] |
          select(length==7)' "$inputs"
        exit
    fi
    проверить_url(){
        jq -c '
          if .id=="86" then ."аргументы"."2"="\"1bad\""
          elif .id=="92" then ."аргументы"."2"="-1" else . end' "$inputs" |
          "$@" | jq -cS 'del(."процесс")' |
          cmp - <(jq -cS '
            if .id=="86" or .id=="92" then {id,"ошибка":"ошибка-api","сбой":{"домен":"FUMA.URLComponents","код":(if .id=="86" then 1 else 2 end)}}
            elif .id=="87" or .id=="93" then ."результат"="null"
            elif .id=="114" or .id=="116" then ."результат"=("//reader@example.org/%D0%81%D0%B6?q=one%20two#part%201"|tojson)
            else . end' "$dir/ожидание.jsonl")
    }
    проверить_url "$@" "$fum" --поток-нативных-вызовов
    проверить_url "$@" "$translated"
    проверить_кодировку(){
        jq -c --argjson fields "$fields" '
          if .id=="96" then ."аргументы"."2"=("secret"|tojson)
          elif ($fields[.id] != null) then ."аргументы"."2"=($fields[.id]|tojson) else . end' "$inputs" |
          "$@" | jq -cS 'del(."процесс")' |
          cmp - <(jq -cS --argjson fields "$fields" '
            if ($fields[.id] != null) then {id,"ошибка":"ошибка-api","сбой":{"домен":"FUMA.URLComponents","код":3}}
            elif .id=="97" or .id=="107" then ."результат"=("secret"|tojson)
            elif .id=="114" or .id=="116" then ."результат" |= sub("reader@";"reader:secret@")
            else . end' "$dir/ожидание.jsonl")
    }
    проверить_кодировку "$@" "$fum" --поток-нативных-вызовов
    проверить_кодировку "$@" "$translated"
    echo "URLComponents 2 × 412/412 OK"
    exit
fi
if [[ $family == --интервалы ]]; then
    translated=${1:?Нужен перевод времени}
    shift
    inputs="$dir/Время/проверка.jsonl"
    expected="$dir/Время/ожидание.jsonl"
    for ids in '["42","43"]' '["63","66"]'; do
        if [[ $translated == --пары ]]; then
            jq -cse --argjson ids "$ids" '
              map(select(.id as $i | $ids|index($i))) |
              if map(.id)==$ids then map([."операция","FUMA.DateInterval.1"]) else error("Нет проб интервала") end' "$inputs"
            continue
        fi
        rows=$(jq -cS --argjson ids "$ids" '
          if .id as $i | $ids|index($i) then {id,"ошибка":"ошибка-api","сбой":{"домен":"FUMA.DateInterval","код":1}}
          elif $ids[0]=="42" then
            if (.id|test("^(4[4-9]|5[0-9]|6[0-9]|72|free(1[6-9]|2[0-3]))$")) then {id,"ошибка":"неизвестная-ссылка"} else . end
          elif .id=="65" then ."результат"="0"
          elif .id=="67" then ."результат"="10"
          elif .id=="68" then ."результат"="true"
          elif .id=="69" then ."результат"=({"duration":0,"start":10}|tojson)
          else . end' "$expected")
        verify_interval(){
            jq -c --argjson ids "$ids" '
              if .id as $i | $ids|index($i) then ."аргументы"."2"="-1" else . end' "$inputs" |
              "$@" | jq -cS 'del(."процесс")' | cmp <(printf '%s\n' "$rows") -
        }
        verify_interval "$@" "$fum" --поток-нативных-вызовов
        verify_interval "$@" "$translated"
        echo "DateInterval $ids OK"
    done
    exit
fi
if [[ $family == --чужие-курсоры ]]; then
    translated=${1:?Нужен перевод индексов}
    shift
    inputs="$dir/Индексы/проверка.jsonl"
    expected="$dir/Индексы/ожидание.jsonl"
    # Int64 передаётся текстом без округления в jq. После входа 59 последний элемент равен 4.
    changes='{
      "14":{"1":"9223372036854775806"},
      "43":{"2":"9223372036854775805"},
      "44":{"2":"-1"},
      "45":{"2":"9223372036854775805"},
      "49":{"2":"9223372036854775806"},
      "63":{"2":"9223372036854775806"},
      "65":{"3":"9223372036854775802"},
      "78":{"2":"-1"},
      "79":{"2":"2"},
      "107":{"2":"@lastCursor"},
      "116":{"2":"@emptyCursor"},
      "117":{"2":"@emptyCursor"},
      "120":{"2":"@emptyCursor"}
    }'
    ids=$(jq -ces --argjson changes "$changes" '
      map(select(.id as $i | $changes|has($i))) |
      if (map(.id)|sort)==($changes|keys) then map(.id)-["43","45"]
      else error("Нет граничных входов IndexSet") end' "$inputs")
    if [[ $translated == --пары ]]; then
        jq -cse --argjson ids "$ids" '
          map(select(.id as $i | $ids|index($i))) |
          if map(.id)==$ids then map([."операция","FUMA.IndexSet.1"]) else error("Нет проб IndexSet") end' "$inputs"
        exit
    fi
    rows=$(jq -cS --argjson ids "$ids" '
      if .id as $i | $ids|index($i) then {id,"ошибка":"ошибка-api","сбой":{"домен":"FUMA.IndexSet","код":1}}
      elif .id=="45" then ."результат"="9223372036854775805" else . end' "$expected")
    verify(){
      jq -c --argjson changes "$changes" '
        .id as $i | if $changes|has($i) then ."аргументы" += $changes[$i] else . end' "$inputs" |
        "$@" | jq -cSe -s -f "$dir/сверить-хеши.jq" | cmp <(printf '%s\n' "$rows") -
    }
    verify "$@" "$fum" --поток-нативных-вызовов
    verify "$@" "$translated"
    echo "IndexSet 138/138, чужие курсоры OK"
    exit
fi
if [[ $family == --все || $family == --отказы ]]; then
    output=
    if [[ ${1:-} == --сохранить-отказы ]]; then
        output=${2:?Нужен путь для отказов}
        shift 2
    fi
    launcher=("$@")
    if [[ ${1:-} == --по-сигнатурам ]]; then launcher=("${@:2}"); fi
    keys=$(jq -ces --slurpfile m "$dir/ключи.json" '
      map(."операция") | unique | map(select(.!="освободить-значение")) |
      select(length==1122 and (map(select(startswith("Foundation.")))==($m[0]."ключи"|sort)))' "$dir"/{,*/}проверка.jsonl)
    failures=$(
      for input in "$dir"/{,*/}проверка.jsonl; do
        jq -cse --slurpfile expected "${input%/*}/ожидание.jsonl" '
          if length > 0 and map(.id) == ($expected|map(.id)) and (map(.id)|unique|length)==length
          then [range(length) as $i | $expected[$i]."сбой" as $e | select($e != null) |
                [.[$i]."операция", ($e."домен" + "." + ($e."код"|tostring))]]
          else error("Расхождение идентификаторов в " + input_filename) end' "$input" || exit 1
      done | jq -cse 'if length==10 and (add|length)==33 then add else error("Изменился набор отказов Portable") end'
    )
    extra=$({ bash "$0" "$fum" --чужие-курсоры --пары && bash "$0" "$fum" --интервалы --пары && bash "$0" "$fum" --границы-url --пары; } | jq -cs add)
    failures=$(jq -c --argjson extra "$extra" '. + $extra' <<< "$failures")
    jq -cn --argjson keys "$keys" '
      $keys[] |
      {id: .,"операция":"каталог-функций","аргументы":{"префикс":.,"отказы":"да","начало":"0"}}' |
      ${launcher[@]+"${launcher[@]}"} "$fum" --поток-нативных-вызовов |
      jq -cSe -s --arg output "$output" --argjson keys "$keys" --argjson failures "$failures" '
        if map(.id) != $keys then error("Расхождение ответов каталога") else . end |
        map(.id as $op | ."результат"|fromjson|[."функции"[]|select(."операция"==$op)] |
          if length==1 and (.[0]|has("эффекты")|not) then .[0] else error($op) end) |
        INDEX(."операция") as $catalog |
        [ .[] | ."операция" as $op | ."отказы" | del(."состояние") | keys[] | [$op,.] ] as $declared |
        ($declared - $failures) as $missing |
        if ($missing|length)>0 then error("Нет отрицательных примеров " + ($missing|tostring)) else . end |
        [$failures[] | . as [$op,$key] | $catalog[$op]."отказы" as $rule |
          select(($rule[$key] | type!="string" or length==0) or
            ($key=="FUMA.Dictionary.1" and $rule[$key]!="разные-длины-массивов") or
            ($key=="FUMA.Dictionary.2" and $rule[$key]!="повтор-ключа"))] |
        if length>0 then error("Не подтверждены отказы " + (unique|tostring))
        elif $output!="" then $keys[] as $k | [$k,$catalog[$k]."отказы"]
        else {"ответов":($failures|length),"операций":($failures|map(.[0])|unique|length),"пар":($failures|unique|length)} end' | { if [[ -n $output ]]; then cat > "$output"; else cat >&2; fi; }
    if [[ $family == --отказы ]]; then exit 0; fi
fi
if [[ $family == --все ]]; then
    groups=(URL URLResourceKey URLResourceValues UUID URLQueryItem URLComponents DateFormats DateStyle Date DateInterval
            DateSymbols ISO8601 CharacterSet IndexSet DateComponents IndexPath Decimal URLError)
    for group in "${groups[@]}"; do
        bash "$0" "$fum" "$group" --ключи "$@" || exit 1
        echo "Foundation/$group эффекты OK" >&2
    done | jq -es --slurpfile manifest "$dir/ключи.json" --argjson count "${#groups[@]}" '
        (flatten | unique) as $all | "FUMA.URLError.Code.fromKnownRawValue(Int) throws" as $helper |
        ($all - [$helper]) as $seen | ($manifest[0]["ключи"] | sort) as $expected |
        if ($all | index($helper)) != null and length == $count and ($manifest | length) == 1 and ($expected | length) == 1119 and $seen == $expected
        then {"групп":length,"ключей":($seen|length)}
        else error("Расхождение охвата: " + ({"пропущены":($expected-$seen),"лишние":($seen-$expected)}|tostring)) end'
    exit
fi
emit=false
if [[ ${1:-} == --ключи ]]; then emit=true; shift; fi
if [[ ${1:-} == --по-сигнатурам ]]; then exact=true; shift; fi
case "$family" in
    URL|URLResourceKey|URLResourceValues|UUID|URLQueryItem|URLComponents) fixture="$dir"; exact=true; value=явные-компоненты-URL; mutation=изменение-компонентов-URL ;;
    IndexSet) fixture="$dir/Индексы"; value=значение-множества-индексов; mutation=изменение-множества-индексов ;;
    CharacterSet) fixture="$dir/Наборы-символов"; value=значение-набора-символов; mutation=изменение-набора-символов ;;
    Decimal) fixture="$dir/Десятичные"; value=десятичное-значение; mutation=изменение-десятичного ;;
    IndexPath) fixture="$dir/Пути-индексов"; value=значение-пути-индексов; mutation=изменение-пути-индексов ;;
    DateFormats|DateStyle|DateSymbols|ISO8601) fixture="$dir/Время"; exact=true; value=символ-формата-Date; mutation= ;;
    Date) fixture="$dir/Время"; exact=true; value=явный-интервал-Date; mutation=изменение-Date ;;
    DateInterval) fixture="$dir/Время"; exact=true; value=явный-интервал-Date; mutation=изменение-интервала-Date ;;
    DateComponents) fixture="$dir/Компоненты-даты"; exact=true; value=; mutation= ;;
    URLError) fixture="$dir/Ошибки-URL"; exact=true; value=значение-кода-ошибки-URL; mutation= ;;
    *) exit 2 ;;
esac
prefix="Foundation.$family."
keys=$(jq -ces 'map(.["операция"]) | unique' "$fixture/проверка.jsonl")
if [[ $fixture == "$dir" ]]; then
    case "$family" in
        URL|URLResourceKey|URLResourceValues)
            case "$family" in URL) count=76 ;; URLResourceKey) count=97 ;; URLResourceValues) count=93 ;; esac
            keys=$(jq -ces 'map(.["операция"]) | unique' "$dir"/{,Запись/,Ресурс/}проверка.jsonl) ;;
        UUID) count=12; value=явное-значение-UUID ;;
        URLQueryItem) count=8 ;;
        URLComponents) count=44 ;;
    esac
    keys=$(jq -ce --arg prefix "$prefix" --argjson count "$count" 'map(select(startswith($prefix))) | select(length == $count)' <<< "$keys")
elif [[ $family == DateSymbols ]]; then
    keys=$(jq -ce --rawfile types "$fixture/константы.txt" '
      ($types | split("\n") | map(select(length > 0)) | INDEX(.)) as $owners |
      select(($owners | length) == 27) |
      map(select(startswith("Foundation.") and $owners[split("(")[0] | split(".")[1:-1] | join(".")])) |
      select(length == 198 and (map(select(contains(".hashValue("))) | length) == 27)' <<< "$keys")
elif [[ $family == DateFormats ]]; then
    keys=$(jq -ce 'map(select(test("^Foundation[.]Date[.](AnchoredRelativeFormatStyle|ComponentsFormatStyle|FormatString([.]StringInterpolation)?|IntervalFormatStyle|ParseStrategy|RelativeFormatStyle|VerbatimFormatStyle([.]Attributed)?)[.][^.(]+[(]"))) | select(length == 109)' <<< "$keys")
elif [[ $family == DateStyle ]]; then
    keys=$(jq -ce 'map(select(test("^Foundation[.]Date[.]FormatStyle[.]((Attributed|DateStyle|TimeStyle|Symbol[.]VerbatimHour)[.])?[^.(]+[(]"))) | select(length == 73)' <<< "$keys")
elif [[ $family == ISO8601 ]]; then
    keys=$(jq -ce 'map(select(startswith("Foundation.Date.ISO8601FormatStyle."))) | select(length == 54)' <<< "$keys")
elif [[ $family == Date ]]; then
    keys=$(jq -ce 'map(select(test("^Foundation[.]Date[.][^.(]+[(]"))) | select(length == 35)' <<< "$keys")
elif [[ $family == DateInterval ]]; then
    keys=$(jq -ce 'map(select(startswith("Foundation.DateInterval."))) | select(length == 21)' <<< "$keys")
fi
jq -cn --arg prefix "$prefix" --argjson keys "$keys" --argjson exact "$exact" '
  (if $exact then $keys[] else range(0; $keys | length; 32) | tostring end) |
  {"id": ., "операция":"каталог-функций",
   "аргументы":{"префикс":(if $exact then . else $prefix end),"начало":(if $exact then "0" else . end),"эффекты":"да","отказы":"да"}}' |
  "$@" "$fum" --поток-нативных-вызовов |
  jq -es --arg family "$family" --argjson keys "$keys" --argjson exact "$exact" --arg value "$value" --arg mutation "$mutation" '
    def process_read($reason):
      {"чистота":"нечистая","вводВывод":"чтение-состояния-процесса","состояние":"нет","основание":$reason};
    def pure($reason):
      {"чистота":"чистая","вводВывод":"нет","состояние":"нет","основание":$reason};
    def index_failure:
      ltrimstr("Foundation.IndexSet.") |
      (if test("^(init[(]integer:|update[(]|remove[(])") then "индекс-вне-0..<Int.max-1"
       elif startswith("shift(") then "недопустимый-индекс-или-сдвиг"
       elif startswith("RangeView.index(IndexSet.RangeView,after:") then "вне-startIndex..<endIndex"
       elif startswith("RangeView.index(IndexSet.RangeView,before:") then "вне-startIndex<…<=endIndex"
       elif startswith("Index.") and endswith("(IndexSet.Index,IndexSet.Index)") then "разные-снимки"
       elif startswith("index(IndexSet,before:") then "чужой-снимок-или-startIndex"
       elif startswith("index(IndexSet,after:") or startswith("subscript(") then "чужой-снимок-или-endIndex"
       else null end) |
      if . == null then {"состояние":"неизвестно"}
      else {"состояние":"проверка-IndexSet","FUMA.IndexSet.1":.} end;
    def url_failure:
      if . == "Foundation.URL.init(fileReferenceLiteralResourceName:String)" then
        {"состояние":"проверка-ресурса-URL","FUMA.Bundle.1":"пустое-имя-нуль-или-ресурс-не-найден"}
      elif . == "FUMA.URLError.Code.fromKnownRawValue(Int) throws" then
        {"состояние":"проверка-кода-ошибки-URL","FUMA.URLError.Code.1":"код-вне-известного-набора"}
      else {"состояние":"неизвестно"} end;
    def calendar_effect:
      if test("^Foundation[.]Calendar[.](Component|Identifier)[.][a-zA-Z0-9]+[(][)]$") or
         test("^Foundation[.]Calendar[.](Component|Identifier)[.](!=|==)[(]") then
        pure("значение-перечисления-Calendar")
      elif . == "Foundation.Calendar.timeZone(Calendar,TimeZone) set" then
        process_read("настройки-календаря-процесса") + {"состояние":"изменение-первого-аргумента"}
      elif . == "Foundation.DateComponents.setValue(DateComponents,Int?,Calendar.Component) mutating" or
           (startswith("Foundation.DateComponents.") and endswith(" set")) then
        {"чистота":"нечистая","вводВывод":"нет","состояние":"изменение-первого-аргумента","основание":"запись-поля-DateComponents"}
      elif test("^Foundation[.]DateComponents[.](era|year|month|day|hour|minute|second|nanosecond|weekday|weekdayOrdinal|quarter|weekOfMonth|weekOfYear|yearForWeekOfYear|dayOfYear|isLeapMonth)[(]DateComponents[)]$") then
        pure("чтение-поля-DateComponents")
      elif . == "Foundation.DateComponents.value(DateComponents,Calendar.Component)" then
        pure("чтение-поля-DateComponents")
      elif . == "Foundation.Date.==(Date,Date)" then pure("явный-интервал-Date")
      elif startswith("Foundation.DateComponents.init(calendar:") or
           IN("Foundation.Calendar.identifier(Calendar)", "Foundation.Calendar.timeZone(Calendar)",
              "Foundation.DateComponents.calendar(DateComponents)", "Foundation.DateComponents.timeZone(DateComponents)",
              "Foundation.DateComponents.==(DateComponents,DateComponents)",
              "Foundation.DateComponents.!=(DateComponents,DateComponents)") then
        process_read("настройки-календаря-процесса")
      elif . == "Foundation.Date.init(timeIntervalSince1970:TimeInterval)" or . == "Foundation.Date.timeIntervalSince(Date,Date)" then
        pure("явный-интервал-Date")
      elif . == "Foundation.Calendar.init(identifier:Calendar.Identifier)" then
        process_read("настройки-календаря-процесса")
      elif IN("Foundation.DateComponents.date(DateComponents)",
              "Foundation.DateComponents.isValidDate(DateComponents)",
              "Foundation.DateComponents.isValidDate(DateComponents,Calendar)",
              "Foundation.TimeZone.init(secondsFromGMT:Int)", "Foundation.TimeZone.identifier(TimeZone)",
              "Foundation.TimeZone.==(TimeZone,TimeZone)",
              "Foundation.Calendar.component(Calendar,Calendar.Component,Date)",
              "Foundation.Calendar.date(Calendar,Calendar.Component,Int,Date,Bool)",
              "Foundation.Calendar.isDate(Calendar,Date,Date)",
              "Foundation.TimeZone.init(identifier:String)",
              "Foundation.TimeZone.isDaylightSavingTime(TimeZone,Date)",
              "Foundation.TimeZone.secondsFromGMT(TimeZone,Date)") then
        process_read("версия-данных-часовых-поясов")
      else
        error("Нет ожидания для " + .)
      end;
    map(.id) as $ids |
    map(.id as $key | .["результат"] | fromjson |
      if $family == "DateFormats" and $key == "Foundation.Date.AnchoredRelativeFormatStyle.locale(Date.AnchoredRelativeFormatStyle,Locale)" then
        if .["всего"] == 2 and ([.["функции"][]["операция"]] | sort) == [$key, ($key + " set")] then
          .["функции"] |= map(select(.["операция"] == $key)) | .["всего"] = 1
        else error("Нарушена пара метода и сеттера locale") end
      else . end) as $pages |

    (if $exact then
      $ids == $keys and
      all($pages[]; .["всего"] == 1 and (.["функции"] | length) == 1) and
      ($pages | map(.["функции"][0]["операция"])) == $keys
    else
      $ids == [range(0; $keys | length; 32) | tostring] and
      all($pages[]; .["всего"] == ($keys | length))
    end) and
    ($pages | map(.["функции"][]) | (map(.["операция"]) | sort) == $keys and
      all(.[]; .["эффекты"] as $effect |
        (($family != "URL" and $family != "URLError") or .["отказы"] == (.["операция"] | url_failure)) and
        ($family != "IndexSet" or .["отказы"] == (.["операция"] | index_failure)) and
        if $family == "URLResourceKey" then
          $effect == (.["операция"] | ltrimstr("Foundation.URLResourceKey.") |
            if . == "hashValue(URLResourceKey)" then process_read("хеш-ключа-ресурса-URL")
            elif endswith("Key()") then pure("постоянный-ключ-ресурса-URL")
            elif IN("!=(URLResourceKey,URLResourceKey)", "init(String)", "init(rawValue:String)") then pure("значение-ключа-ресурса-URL")
            else error("Неизвестный ключ ресурса " + .) end)
        elif $family == "URLResourceValues" then
          $effect == (if .["операция"] | endswith(" set") then
            {"чистота":"нечистая","вводВывод":"нет","состояние":"изменение-первого-аргумента","основание":"изменение-свойств-ресурса-URL"}
            else pure("сохранённые-свойства-ресурса-URL") end)
        elif $family == "URL" then
          $effect == (.["операция"] | ltrimstr("Foundation.URL.") |
            def io($kind;$why):
              {"чистота":"нечистая","вводВывод":$kind,"состояние":(if contains(" mutating") then "изменение-первого-аргумента" else "нет" end),"основание":$why};
            if contains("hashValue(") then process_read("хеш-URL")
            elif startswith("init(fileReference") then io("чтение-файловой-системы";"поиск-ресурса-в-комплекте")
            elif startswith("init(filePath") then io("условное-чтение-файловой-системы";"путь-и-база-файлового-URL")
            elif startswith("init(") then io("условное-чтение-файловой-системы";"разрешение-файловой-ссылки-URL")
            elif startswith("currentDirectory(") then process_read("рабочий-каталог-URL")
            elif test("^(temporaryDirectory|homeDirectory)[(]") then io("условное-чтение-файловой-системы";"системный-каталог-URL")
            elif test("^(resolveSymlinksInPath|resolvingSymlinksInPath|standardizedFileURL)[(]") then io("условное-чтение-файловой-системы";"файловый-путь-URL")
            elif test("^(resourceValues|checkResourceIsReachable)[(]") then io("чтение-файловой-системы";"чтение-ресурса-URL")
            elif startswith("setResourceValues(") then io("запись-файловой-системы";"запись-ресурса-URL")
            elif startswith("remove") then io("нет";"сброс-кэша-URL")
            elif endswith(" mutating") then io("нет";$mutation)
            else pure($value) end)
        elif ($family | IN("UUID","URLQueryItem","URLComponents")) then
          $effect == (.["операция"] |
            if . == "Foundation.UUID.init()" then
              {"чистота":"нечистая","вводВывод":"чтение-системной-случайности","состояние":"внешнее","основание":"генерация-UUID"}
            elif contains(".hashValue(") then process_read("хеш-" + $family)
            elif endswith(" set") then
              {"чистота":"нечистая","вводВывод":"нет","состояние":"изменение-первого-аргумента","основание":$mutation}
            else pure($value) end)
        elif $family == "DateFormats" then
          $effect == (.["операция"] | ltrimstr("Foundation.Date.") |
            if contains(".hashValue(") then process_read("хеш-символа-формата-Date")
            elif startswith("RelativeFormatStyle.format(") then
              {"чистота":"нечистая","вводВывод":"чтение-часов","состояние":"внешнее","основание":"текущее-время-Date"}
            elif endswith(" mutating") then
              {"чистота":"нечистая","вводВывод":"нет","состояние":"изменение-первого-аргумента","основание":"изменение-строки-формата-Date"}
            elif endswith(" set") then process_read("форматирование-Date") + {"состояние":"изменение-первого-аргумента"}
            elif startswith("FormatString.") then pure($value)
            else process_read("форматирование-Date") end)
        elif $family == "DateStyle" then
          $effect == (.["операция"] | ltrimstr("Foundation.Date.FormatStyle.") |
            if contains("hashValue(") then process_read("хеш-символа-формата-Date")
            elif test("^(DateStyle|TimeStyle|Symbol[.]VerbatimHour)[.]") then pure($value)
            else process_read("форматирование-Date") end)
        elif $family == "Date" then
          $effect == (.["операция"] | ltrimstr("Foundation.Date.") |
            if IN("init()", "init(timeIntervalSinceNow:TimeInterval)", "timeIntervalSinceNow(Date)", "timeIntervalSinceReferenceDate()") then
              {"чистота":"нечистая","вводВывод":"чтение-часов","состояние":"внешнее","основание":"текущее-время-Date"}
            elif endswith(" mutating") then
              {"чистота":"нечистая","вводВывод":"нет","состояние":"изменение-первого-аргумента","основание":$mutation}
            elif . == "hashValue(Date)" then process_read("хеш-Date")
            elif startswith("ISO8601Format(") then process_read("версия-данных-часовых-поясов")
            elif test("^(description|debugDescription|formatted)[(]") then process_read("форматирование-Date")
            else pure($value) end)
        elif $family == "ISO8601" then
          $effect == (.["операция"] | ltrimstr("Foundation.Date.ISO8601FormatStyle.") |
            if contains("hashValue(") then process_read("хеш-символа-формата-Date")
            elif test("^(Date|DateTime|Time|TimeZone)Separator[.]") then pure($value)
            elif test("^(dateSeparator|dateTimeSeparator|timeSeparator|timeZoneSeparator|includingFractionalSeconds)[(]Date.ISO8601FormatStyle[)]$") then pure($value)
            elif startswith("format(") or startswith("parse(") then process_read("версия-данных-часовых-поясов")
            elif endswith(" set") then process_read("настройки-ISO8601") + {"состояние":"изменение-первого-аргумента"}
            else process_read("настройки-ISO8601") end)
        elif $family == "DateSymbols" then
          $effect == (if .["операция"] | contains(".hashValue(") then process_read("хеш-символа-формата-Date")
                      else pure($value) end)
        elif $family == "DateInterval" then
          .["отказы"] == (if .["операция"] | contains(".init(start:") or endswith(" set")
            then {"состояние":"проверка-интервала-Date","FUMA.DateInterval.1":"недопустимый-интервал-Date"}
            else {"состояние":"неизвестно"} end) and
          ($effect == (.["операция"] | ltrimstr("Foundation.DateInterval.") |
            if . == "init()" then
              {"чистота":"нечистая","вводВывод":"чтение-часов","состояние":"внешнее","основание":"текущее-время-Date"}
            elif . == "hashValue(DateInterval)" then process_read("хеш-интервала-Date")
            elif IN("description(DateInterval)", "debugDescription(DateInterval)") then process_read("описание-интервала-Date")
            elif endswith(" set") then
              {"чистота":"нечистая","вводВывод":"нет","состояние":"изменение-первого-аргумента","основание":$mutation}
            else pure($value) end))
        elif $family == "DateComponents" then $effect == (.["операция"] | calendar_effect)
        elif .["операция"] == "Foundation.URLError.Code.hashValue(URLError.Code)" then
          $effect == process_read("хеш-кода-ошибки-URL")
        elif .["операция"] == "Foundation.IndexSet.hashValue(IndexSet)" then
          $effect == process_read("хеш-множества-индексов")
        elif .["операция"] == "Foundation.IndexPath.hashValue(IndexPath)" then
          $effect == process_read("хеш-пути-индексов")
        elif .["операция"] == "Foundation.IndexPath.shuffle(IndexPath) mutating" then
          $effect == {"чистота":"нечистая","вводВывод":"чтение-системной-случайности",
            "состояние":"изменение-первого-аргумента","основание":"перемешивание-пути-индексов"}
        elif .["операция"] | endswith(" mutating") then
          $effect == {"чистота":"нечистая","вводВывод":"нет",
            "состояние":"изменение-первого-аргумента","основание":$mutation}
        else
          $effect == pure($value)
        end))' > /dev/null

if $emit; then printf "%s\n" "$keys"; fi
