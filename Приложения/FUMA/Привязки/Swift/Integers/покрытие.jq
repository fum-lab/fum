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

# Пустое значение допустимо, но для каждой пары нужен и числовой ответ.
. as $report |
[successful($exact; $exactExpected)] as $converted |
[range(0; $exact | length) as $i |
  $exactExpected[$i]."результат" as $v |
  if $v == "null" then empty
  elif ($v | type) == "string" and ($v | test("^(0|-?[1-9][0-9]*)$")) then $exact[$i]."операция"
  else error("некорректное точное преобразование") end] as $numbers |
if ($numbers | unique) != ($converted | unique) then error("нет числового примера преобразования") else . end |
[successful($scalar; $scalarExpected),
 successful($overflow; $overflowExpected),
 successful($wide; $wideExpected), $converted[]]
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
  "точные":{"сигнатуры":($converted | unique | length), "числа":($numbers | length),
    "пустые":(($exact | length) - ($numbers | length))}} end
