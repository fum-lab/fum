def expression($vars):
  . as $e
  | if type == "number" and . == floor and . >= 0 and . <= 255 then tostring
    elif type != "array" then error("Ожидалось выражение: \($e)")
    elif .[0] == "переменная" and length == 2 then
      $vars[.[1]] // error("Переменная до определения: \(.[1])")
    elif .[0] == "путь" and .[1] == ["переменная", "вход"] and length == 3 then
      {"текст":"visible", "число":"count", "выбранный":"selected",
       "действие":"action", "строка":"row"}[.[2]] // error("Не поддержан путь: \($e)")
    elif .[0] == "если" and length == 4 then
      "((\(.[1]|expression($vars))) ? (\(.[2]|expression($vars))) : (\(.[3]|expression($vars))))"
    elif (.[0]|IN("равно", "меньше", "сложить")) and length == 3 then
      ({"равно":"==", "меньше":"<", "сложить":"+"}[.[0]]) as $op
      | "((\(.[1]|expression($vars))) \($op) (\(.[2]|expression($vars))))"
    else error("Не поддержано выражение: \($e)") end;

."шаги"[0]."аргументы"."граф" as $g
| if $g."схема" == "fuma.граф-JSON.2" and $g."числа" == "целые64-без-дробей"
    and (."шаги"|length) == 1 and ."шаги"[0]."оператор" == "вычислить-JSON"
    and ."правила" == [] and ."определения" == []
  then . else error("Не поддержана схема") end
| reduce ($g."переменные" | to_entries[]) as $row (
    {vars:{}, body:[]};
    "v\($row.key)" as $name
    | .vars as $vars
    | ($row.value."значение" | expression($vars)) as $code
    | .body += ["    const long \($name) = \($code);"]
    | .vars[$row.value."имя"] = $name
  )
| .vars as $vars
| "long select_sheet(long visible, long count, long selected, long action, long row) {",
  .body[],
  "    return \($g."результат" | expression($vars));",
  "}"
