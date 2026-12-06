# Формы поступают на stdin, каталог регистров и свидетельства — через --slurpfile.
def one: length == 1;
. as $forms
| $registers[0] as $registerCatalog
| $evidence[0] as $snapshot
| ($snapshot."источник" == $forms."источник"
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
