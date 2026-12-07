include "эффекты-sail";

if ($sail | type) != "string" then error("Нужен один исходник instrs64.sail") else . end
| {"RBIT_int":2,"REV16_int":2,"REV32_int":1,"REV":2,"CLZ_int":2,"CLS_int":2,"CTZ":2,"CNT":2,"ABS":2} as $counts
| [."деталиФорм"[] | . as $form | select(."тип" == "Instruction.Instruction" and
    ."путь"[0:3] == ["A64","dpreg","dp_1src"] and ($counts | has($form."операция")))] as $forms
| $forms
| group_by(."операция")
| if (map(.[0]."операция") | sort) != ($counts | keys) then error("Неполный набор операций A64") else . end
| map(.[0]."операция" as $operation
    | unaryEffects($sail; $operation) as $effects
    | if length != $counts[$operation] or (map(."путь") | unique | length) != length or
          any(.[]; (."ресурсыИнструкции" | del(."источники")) != ($effects | del(."требуетCSSC")))
      then error("Декларация A64 расходится с Sail: " + $operation)
      else {"операция":$operation,"форм":length,"требуетCSSC":$effects."требуетCSSC"} end)
