# На входе сводка страниц. Для каждого набора проверяем соответствие по позиции и id.
def successful($requests; $answers):
  if ($requests | length) == 0 or ($requests | length) != ($answers | length)
  then error("разная длина или пустой поток") else
    range(0; $requests | length) as $i |
    $requests[$i] as $q | $answers[$i] as $a |
    if $q.id == null or $q.id != $a.id then error("расхождение id")
    elif ($a | has("результат")) and ($a | has("ошибка") | not) then $q."операция"
    elif ($a | has("ошибка")) and ($a | has("результат") | not) then empty
    else error("неоднозначный ответ") end
  end;

def decimal: type == "string" and test("^(0|-?[1-9][0-9]*)$");

# Сопоставляем три режима по типам и полному аргументу, включая исходную строку.
def conversions:
  [successful($triples; $tripleExpected)] as $keys |
  if ($keys|length) != ($triples|length) or ($keys|length) % 3 != 0
  then error("неполные тройки") else . end |
  [range(0; $keys|length; 3) as $i |
    $triples[$i] as $first |
    $first."операция" as $name |
    $first."аргументы" as $args |
    ($tripleExpected[$i:$i+3] | map(."результат")) as $values |
    if ($name | test("^Swift[.]U?Int(8|16|32|64|128)?[.]init[(]exactly:U?Int(8|16|32|64|128)?[)]$") | not)
       or $keys[$i+1] != ($name | sub("exactly";"clamping"))
       or $keys[$i+2] != ($name | sub("exactly";"truncatingIfNeeded"))
       or ($args."1" | decimal | not)
       or $triples[$i+1]."аргументы" != $args or $triples[$i+2]."аргументы" != $args
       or ($values[1:] | all(.[]; decimal) | not)
       or ($values[0] != "null" and any($values[]; . != $args."1"))
    then error("расхождение тройки " + ($i|tostring)) else
      {name:$name, input:$args."1", outside:($values[0]=="null")} end
  ] as $rows |
  if ($rows|unique_by(.name,.input)|length) != ($rows|length)
     or ($rows|map(.name)|unique) != ($exact|map(."операция")|unique)
  then error("повтор входа или неполные пары типов") else
    {keys:($keys|unique), count:($rows|length), outside:([$rows[]|select(.outside)]|length)}
  end;

# Для каждого типа различаем число, отсутствие представления и отказ до вызова Swift.
def parsing:
  if ($radix|length) == 0 or ($radix|length) != ($radixExpected|length)
  then error("неполный набор разбора") else . end |
  [range(0; $radix|length) as $i |
    $radix[$i] as $q | $radixExpected[$i] as $a |
    ($q."аргументы"."2" | tonumber) as $base |
    (if $q.id == null or $q.id != $a.id or
        ($q."операция" | test("^Swift[.]U?Int(8|16|32|64|128)?[.]init[(]String,radix:Int[)]$") | not)
     then error("неверный запрос разбора")
     elif $base < 2 or $base > 36 then
       if $a == {id:$q.id,"ошибка":"ошибка-api","сбой":{"домен":"NSPOSIXErrorDomain","код":22}}
       then "EINVAL" else error("ожидался отказ разбора основания") end
     elif ($a|keys) != ["id","результат"] then error("лишние или отсутствующие поля разбора")
     elif $a."результат" == "null" then "nil"
     elif ($a."результат"|decimal) then "number"
     else error("неверный результат разбора") end) as $out |
    {name:$q."операция",out:$out}
  ] as $rows |
  if any($rows|group_by(.name)[]; (map(.out)|unique) != ["EINVAL","nil","number"])
  then error("не все исходы разбора проверены") else
    {keys:($rows|map(.name)|unique), counts:($rows|group_by(.out)|map({key:.[0].out,value:length})|from_entries)}
  end;

# Пустое значение допустимо, но для каждой пары нужен и числовой ответ.
. as $report |
[successful($exact; $exactExpected)] as $converted |
[range(0; $exact | length) as $i |
  $exactExpected[$i]."результат" as $v |
  if $v == "null" then empty
  elif ($v | decimal) then $exact[$i]."операция"
  else error("некорректное точное преобразование") end] as $numbers |
if ($numbers | unique) != ($converted | unique) then error("нет числового примера преобразования") else . end |
conversions as $all | parsing as $parsed |
[successful($scalar; $scalarExpected),
 successful($overflow; $overflowExpected),
 successful($wide; $wideExpected), $converted[], $all.keys[], $parsed.keys[]]
| unique as $examples |
$report."операции" as $names |
if ($names | type) != "array" or ($names | length) == 0 or $names != ($names | unique)
then error("нет упорядоченного списка уникальных ключей")
elif $names != $examples then
  error(({"безПримера": ($names - $examples), "безПравила": ($examples - $names)} | tojson))
elif ([$report."группы"[] | select(."основание" == "целое-фиксированной-разрядности")] !=
      [{"основание":"целое-фиксированной-разрядности", "чистота":"чистая", "вводВывод":"нет",
        "состояние":"нет", "количество":($names | length)}]) then error("не совпали признаки или число ключей")
else $report | del(."операции") + {"покрытоЧистыхЦелых": ($names | length),
  "разбор":{"сигнатуры":($parsed.keys|length),"числа":$parsed.counts.number,"пустые":$parsed.counts.nil,"EINVAL":$parsed.counts.EINVAL},
  "преобразования":{"сигнатуры":($all.keys|length),"тройки":$all.count,"внеДиапазона":$all.outside},
  "точные":{"сигнатуры":($converted | unique | length), "числа":($numbers | length),
    "пустые":(($exact | length) - ($numbers | length))}} end
