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

# Эти два метода с проверками делителя могут вернуть ошибку API.
# Чтение полей уже полученной пары остаётся в проверке.
. as $report |
[successful($scalar; $scalarExpected),
 successful($overflow; $overflowExpected),
 (successful($wide; $wideExpected) |
  select(test("^Swift[.]U?Int(8|16|32|64|128)?[.](quotientAndRemainder|dividingFullWidth)[(]") | not))]
| unique as $examples |
$report."операции" as $names |
if ($names | type) != "array" or ($names | length) == 0 or $names != ($names | unique)
then error("нет упорядоченного списка уникальных ключей")
elif $names != $examples then
  error(({"безПримера": ($names - $examples), "безПравила": ($examples - $names)} | tojson))
elif ([$report."группы"[] | select(."основание" == "целое-фиксированной-разрядности")] !=
      [{"основание":"целое-фиксированной-разрядности", "чистота":"чистая", "вводВывод":"нет",
        "состояние":"нет", "количество":($names | length)}]) then error("не совпали признаки или число ключей")
else $report | del(."операции") + {"покрытоЧистыхЦелых": ($names | length)} end
