def graph_shape:
    select(type == "object")
    | . as $program
    | select(."шаги" | type == "array" and length == 1)
    | ."шаги"[0]
    | select(type == "object" and ."оператор" == "вычислить-JSON")
    | select(."аргументы" | type == "object")
    | ."аргументы"."граф"
    | select(type == "object" and ."числа" == "целые64-без-дробей")
    | . as $graph
    | select(."переменные" | type == "array")
    | if $program."схема" == "fum.определение-оператора.1"
        and ."схема" == "fuma.граф-JSON.1" then
        {"граф": $graph, "вид": "граф-JSON.1"}
      elif $program."схема" == "fum.определение-оператора.2"
        and ."схема" == "fuma.граф-JSON.2" then
        {"граф": $graph, "вид": "граф-JSON.2"}
      else empty end;
