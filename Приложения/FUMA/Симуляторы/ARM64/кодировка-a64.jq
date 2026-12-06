def wordBits($word):
    ["0000","0001","0010","0011","0100","0101","0110","0111",
     "1000","1001","1010","1011","1100","1101","1110","1111"] as $nibbles
    | [$word | ascii_downcase | split("")[] | . as $digit | $nibbles["0123456789abcdef" | index($digit)]] | join("");
def validField:
    (."смещение" | type) == "number" and (."ширина" | type) == "number"
    and ."смещение" >= 0 and ."ширина" > 0 and ."смещение" + ."ширина" <= 32
    and (."шаблон" | type) == "string"
    and (."шаблон" | test("^[01x]+$")) and (."шаблон" | length) == ."ширина";
def decodeA64Word($path; $word):
    if ."схема" != "fum.a64-form-inventory.1" or ($word | test("^[0-9a-fA-F]{8}$") | not)
    then error("Нужны каталог форм A64 и 32-битное слово") else . end
    | ."источник" as $source
    | [."формы"[] | select(."путь" == $path and ."тип" == "Instruction.Instruction")] as $matches
    | if ($matches | length) != 1 then error("Нужен единственный путь основной формы") else $matches[0] end
    | if ."битКодировки" != 32 or (all(."поляКодировки"[]; validField) | not)
         or ([."поляКодировки"[] | range(."смещение"; ."смещение"+."ширина")] | sort) != [range(32)]
      then error("Кодировка формы не покрывает ровно 32 бита") else . end
    | wordBits($word) as $bits
    | [."поляКодировки"[] | . as $field
       | $bits[(32 - $field."смещение" - $field."ширина"):(32 - $field."смещение")] as $value
       | if ($value | test("^" + ($field."шаблон" | gsub("x"; "[01]")) + "$"))
         then select($field."имя" != null) | {key: $field."имя", value: $value}
         else error("Слово не соответствует фиксированным битам формы") end] as $fields
    | if ($fields | length) != ($fields | unique_by(.key) | length)
      then error("Повтор имени поля формы") else . end
    | {"источник": $source, "путь": $path, "слово": ($word | ascii_downcase), "поля": ($fields | from_entries)};
