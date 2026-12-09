include "кодировка-a64";

# Входы X0–X2. Каждая форма заменяет X0 и сохраняет X1–X2.
def substituteX0($value):
    walk(if . == ["путь",["переменная","вход"],0] then $value else . end);
def sequences($forms; $length):
    if $length == 1 then
        $forms[] | {forms:[.], result:."результат"}
    else
        sequences($forms; $length - 1) as $prefix | $forms[] as $last
        | {forms:($prefix.forms + [$last]), result:($last."результат" | substituteX0($prefix.result))}
    end;
# Семантика описывается каноническим выражением графа FUMA.
if ($graph | length) != 1 or ($semantics | length) != 1 then
    error("Нужны один граф и одно описание семантики")
else . end
| $graph[0] as $program
| if $program."схема" != "fuma.граф-JSON.2" or
     $program."числа" != "целые64-без-дробей" or $program."переменные" != [] or
     ($program | keys) != ["переменные","результат","схема","числа"]
  then error("Граф за границей скалярного профиля") else . end
| $semantics[0] as $forms
| if ($forms|type) != "array" or ($forms|length) > 32 then
    error("Недопустимый объём семантических форм ARM64")
  else . end
| (first(range(1; 4) as $length |
      [limit(2; sequences($forms; $length)
                   | select(.result == $program."результат") | .forms)]
      | select(length > 0)) // []) as $matches
| if ($matches | length) != 1 then
    error("Нет единственной семантической формы ARM64")
  else . as $catalog
  | [$matches[0][] as $match | $catalog | encodeA64Word($match."путь"; $match."поля")] as $encoded
  | $encoded[0] + {"слова": [$encoded[]."слово"], "кодировки":$encoded}
  end
