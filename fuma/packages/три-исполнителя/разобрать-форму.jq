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

def needs_grapheme_profile:
    def profile_envelope:
        objects | ."схема" | strings | startswith("fum.программа-графемной-семантики.");
    def graph_expressions:
        objects
        | (
            (."шаги" | arrays | .[] | objects
                | select(."оператор" == "вычислить-JSON") | ."аргументы" | objects | ."граф"),
            (."определения" | arrays | .[] | objects | ."граф")
        )
        | objects | (."результат", (."переменные" | arrays | .[] | objects | ."значение"));
    any((., (objects | ."программа")) | profile_envelope; .)
    or any(graph_expressions | .. | arrays | .[0] | strings;
        . == "число-графем" or . == "найти-графемы"
        or . == "заменить-графемы" or . == "заменить-графемы-с-правкой");

def require_native_profile($target):
    if needs_grapheme_profile then
        {"код":"неподдерживаемая-форма-\($target)","причина":"графемный-профиль"}
        | tojson + "\n" | halt_error(1)
    else . end;
