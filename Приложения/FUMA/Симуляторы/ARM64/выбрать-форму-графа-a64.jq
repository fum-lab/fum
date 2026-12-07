include "кодировка-a64";

# Профиль одной команды: входы X0 и X1, результат X0.
# Семантика описывается каноническим выражением графа FUMA.
if ($graph | length) != 1 or ($semantics | length) != 1 then
    error("Нужны один граф и одно описание семантики")
else . end
| $graph[0] as $program
| if $program."схема" != "fuma.граф-JSON.2" or
     $program."числа" != "целые64-без-дробей" or $program."переменные" != [] or
     ($program | keys) != ["переменные","результат","схема","числа"]
  then error("Граф за границей профиля одной команды") else . end
| [$semantics[0][] | select(."результат" == $program."результат")] as $matches
| if ($matches | length) != 1 then
    error("Нет единственной семантической формы ARM64")
  else $matches[0] as $match
  | encodeA64Word($match."путь"; $match."поля")
  end
