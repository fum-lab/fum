# Числовые коды относятся к проверяемому набору macOS.
def outcome:
  if has("результат") and (has("ошибка") | not) then "успех"
  elif has("результат") or ."ошибка" != "ошибка-api" or ."сбой"."домен" != "NSPOSIXErrorDomain"
    then error("неожиданный ответ")
  elif ."сбой"."код" == 33 then "EDOM"
  elif ."сбой"."код" == 34 then "ERANGE"
  else error("неизвестный код отказа") end;

if ($requests | length) == 0 or ($requests | length) != ($answers | length)
then error("неполные примеры") else . end |
[range(0; $requests | length) as $i |
  $requests[$i] as $q | $answers[$i] as $a |
  select($q."операция" | test($ARGS.named.methods // ".")) |
  if $q.id == null or $a.id != $q.id then error("расхождение id") else
    {name: $q."операция", outcome: ($a | outcome)}
  end] as $cases |
($cases | group_by(.name) | map({key: .[0].name, value: map(.outcome)}) | from_entries) as $expected |
[inputs] as $pages |
reduce $pages[] as $line ({};
  $line.id as $key |
  if has($key) or ($expected | has($key) | not) then error("повтор или неизвестная сигнатура " + $key) else . end |
  (($line."результат" // error("каталог не вернул сведения об отказах для " + $key)) | fromjson) as $page |
  $page."функции"[0] as $entry |
  if $page."всего" != 1 or ($page."функции" | length) != 1 or $page."далее" != null
     or $entry."операция" != $key or $entry."эффекты"."чистота" != "чистая"
  then error("ожидалась одна чистая операция " + $key) else . end |
  $expected[$key] as $results |
  if ($results | index("успех")) == null or ($results | index("EDOM")) == null
  then error("нужны успех и деление на ноль для " + $key) else . end |
  ({"состояние":"проверки-деления","EDOM":"нулевой-делитель"} +
    (if ($results | index("ERANGE")) != null then {"ERANGE":"частное-вне-диапазона"} else {} end)) as $declared |
  if $entry."отказы" != $declared then error("отказы расходятся для " + $key)
  else .[$key] = true end)
| if length == 0 or keys != ($expected | keys) then error("неполный ответ каталога") else
    {"сигнатуры": length, "успех": ([$cases[] | select(.outcome == "успех")] | length),
     "EDOM": ([$cases[] | select(.outcome == "EDOM")] | length),
     "ERANGE": ([$cases[] | select(.outcome == "ERANGE")] | length)}
  end
