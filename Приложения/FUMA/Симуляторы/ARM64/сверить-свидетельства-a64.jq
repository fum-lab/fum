# Формы поступают на stdin, каталог регистров и свидетельства — через --slurpfile.
def one: length == 1;
def coverage($total; $observed):
    {"всего": $total, "соСвидетельством": $observed, "безСвидетельства": ($total - $observed)};
. as $forms
| $registers[0] as $registerCatalog
| $evidence[0] as $snapshot
| if ($snapshot."источник" == $forms."источник"
   and $snapshot."источник" == $registerCatalog."источник"
   and ([$snapshot."проверки"[] | select(."регистр" == "CurrentEL"
      and ."уровень" == 1 and ."проверкаУровня0" == "синхронное-исключение")] | one)
   and all($snapshot."проверки"[];
       . as $entry
       | [$forms."формы"[] | select(."тип" == $entry."тип" and ."путь" == $entry."путь")] as $matches
       | ($matches | one)
         and (if $entry | has("регистр") then
             [ $registerCatalog."регистры"[] | select(."имя" == $entry."регистр")
               | ."доступ"[] | select(."операция" == ("A64." + $matches[0]."операция"))
             ] | one
         else true end)))
then
    ($snapshot."проверки" | unique_by([."тип", ."путь"]) | length) as $observedForms
    | ($snapshot."проверки" | map(select(has("регистр")))
       | unique_by([."тип", ."путь", ."регистр"]) | length) as $observedAccesses
    | {
        "источник": $snapshot."источник",
        "формы": coverage(($forms."формы" | length); $observedForms),
        "системныеДоступы": coverage(
            ([$registerCatalog."регистры"[]."доступ"[]] | length);
            $observedAccesses)
      }
else error("Свидетельства не соответствуют каталогам ARM64")
end
