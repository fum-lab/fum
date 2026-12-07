include "кодировка-a64";

# Входы X0–X2. Каждая форма заменяет X0 и сохраняет X1–X2.
def substituteX0($value):
    walk(if . == ["путь",["переменная","вход"],0] then $value else . end);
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
| [$forms[] | select(."результат" == $program."результат") | [.]] as $direct
| (if ($direct|length) > 0 then $direct else
    [$forms[] as $first | $forms[] as $second
     | select(($second."результат" | substituteX0($first."результат")) == $program."результат")
     | [$first,$second]]
  end) as $matches
| if ($matches | length) != 1 then
    error("Нет единственной семантической формы ARM64")
  else . as $catalog
  | [$matches[0][] as $match | $catalog | encodeA64Word($match."путь"; $match."поля")] as $encoded
  | $encoded[0] + {"слова": [$encoded[]."слово"]}
  end
