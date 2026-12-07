include "эффекты-sail";

if ($sail | type) != "string" or ($forms | length) != 1 or $forms[0]."источник" != ."источник"
then error("Нужны исходник Sail и каталог того же выпуска AARCHMRS") else . end
| [$forms[0]."формы"[] | select(logicalForm)] as $catalog
| [."деталиФорм"[] | select(logicalForm)] as $reported
| if ($catalog | length) != 16 or ($reported | map(."путь") | sort) != ($catalog | map(."путь") | sort)
  then error("Не совпадает набор основных форм log_shift") else . end
| INDEX($reported[]; ."путь" | @json) as $byPath
| $catalog | map(
    (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
    | $byPath[."путь" | @json] as $entry
    | logicalEffects($sail; ."операция"; $pattern) as $effects
    | if $entry."операция" != ."операция" or ($entry."ресурсыИнструкции" | del(."источники")) != $effects
      then error("Декларация A64 расходится с Sail: " + ."путь"[-1])
      else {"форма":."путь"[-1],"состояниеЗаписи":$effects."состояниеЗаписи"} end)
