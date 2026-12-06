# Формы поступают на stdin, каталог регистров и свидетельства — через --slurpfile.
def one: length == 1;
def accessor:
    {"MRS": "A64.MRS", "MSR_reg": "A64.MSRregister", "MSR_imm": "A64.MSRimmediate"}[."операция"];
def accesses($catalog; $entry; $form):
    $catalog."регистры"[]
    | select(."имя" == $entry."регистр")
    | ."доступ"[]
    | select(."операция" == ($form | accessor))
    | select(($entry | has("имяКодировки") | not)
        or any(."кодировка"[]; .asmvalue == $entry."имяКодировки"));
def coverage($total; $observed):
    {"всего": $total, "соСвидетельством": $observed, "безСвидетельства": ($total - $observed)};
. as $forms
| $registers[0] as $registerCatalog
| $evidence[0] as $snapshot
| ($snapshot."проверки" | map(select(."сценарий" == "--vz-процессор") | ."регистр")) as $profileRegisters
| ($ARGS.named.live // []) as $live
| if ($snapshot."источник" == $forms."источник"
   and $snapshot."источник" == $registerCatalog."источник"
   and ([$snapshot."проверки"[] | select(."регистр" == "CurrentEL"
      and ."уровень" == 1 and ."проверкаУровня0" == "синхронное-исключение")] | one)
   and all($snapshot."проверки"[];
       . as $entry
       | [$forms."формы"[] | select(."тип" == $entry."тип" and ."путь" == $entry."путь")] as $matches
       | ($matches | one)
         and (if $entry | has("регистр") then
             [accesses($registerCatalog; $entry; $matches[0])] | one
         else true end)))
then
    ($snapshot."проверки" | unique_by([."тип", ."путь"]) | length) as $observedForms
    | ($snapshot."проверки" | map(select(has("регистр")))
       | map(. as $entry
           | ($forms."формы"[] | select(."тип" == $entry."тип" and ."путь" == $entry."путь")) as $form
           | [$entry."регистр", accesses($registerCatalog; $entry; $form)])
       | unique | length) as $observedAccesses
    | {
        "источник": $snapshot."источник",
        "формы": coverage(($forms."формы" | length); $observedForms),
        "системныеДоступы": coverage(
            ([$registerCatalog."регистры"[]."доступ"[]] | length);
            $observedAccesses)
      }
    | if ($ARGS.named | has("live") | not) then .
      elif ($live | one) and
           ($live[0] | type == "object" and keys == (["CurrentEL"] + $profileRegisters | unique)
            and .CurrentEL == "0000000000000004"
            and all(.[]; type == "string" and test("^[0-9a-f]{16}$")))
      then . + {"наблюдаемыеРегистры": $live[0]}
      else error("Свежий снимок VZ не соответствует составу регистров или уровню EL1")
      end
else error("Свидетельства не соответствуют каталогам ARM64")
end
