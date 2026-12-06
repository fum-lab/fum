def wordBits($word):
    ["0000","0001","0010","0011","0100","0101","0110","0111",
     "1000","1001","1010","1011","1100","1101","1110","1111"] as $nibbles
    | [$word | ascii_downcase | split("")[] | . as $digit | $nibbles["0123456789abcdef" | index($digit)]] | join("");
def validField:
    (."смещение" | type) == "number" and (."ширина" | type) == "number"
    and ."смещение" >= 0 and ."ширина" > 0 and ."смещение" + ."ширина" <= 32
    and (."шаблон" | type) == "string"
    and (."шаблон" | test("^[01x]+$")) and (."шаблон" | length) == ."ширина";
def validWord($word):
    ."схема" == "fum.a64-form-inventory.1"
    and ($word | type == "string" and test("^[0-9a-fA-F]{8}$"));
def supportedForm:
    ."битКодировки" == 32 and (."поляКодировки" | type) == "array"
    and all(."поляКодировки"[]; validField)
    and ([."поляКодировки"[] | range(."смещение"; ."смещение"+."ширина")] | sort) == [range(32)]
    and ([."поляКодировки"[]."имя" | select(. != null)] | length == (unique | length));
def extractField($bits):
    $bits[(32 - ."смещение" - ."ширина"):(32 - ."смещение")];
def matchesForm($bits):
    all(."поляКодировки"[];
        ("^" + (."шаблон" | gsub("x"; "[01]")) + "$") as $pattern
        | extractField($bits) | test($pattern));
def decodedForm($bits):
    {"путь": ."путь", "поля": ([."поляКодировки"[]
      | select(."имя" != null) | {key: ."имя", value: extractField($bits)}] | from_entries)};
def decodeA64Word($path; $word):
    if validWord($word) | not then error("Нужны каталог форм A64 и 32-битное слово") else . end
    | ."источник" as $source
    | [."формы"[] | select(."путь" == $path and ."тип" == "Instruction.Instruction")] as $matches
    | if ($matches | length) != 1 then error("Нужен единственный путь основной формы") else $matches[0] end
    | if supportedForm | not then error("Нужен непротиворечивый шаблон на 32 бита") else . end
    | wordBits($word) as $bits
    | if matchesForm($bits) | not then error("Слово не соответствует фиксированным битам формы") else . end
    | decodedForm($bits) + {"источник": $source, "слово": ($word | ascii_downcase)};
def matchPreparedA64Word($word; $forms; $supported):
    wordBits($word) as $bits
    | [$supported[] | .pattern as $pattern
        | select($bits | test($pattern)) | .form | decodedForm($bits)] as $matches
    | INDEX($matches[]; ."путь" | tojson) as $byPath
    | {
        "источник": ."источник",
        "слово": ($word | ascii_downcase),
        "совпадения": $matches,
        "алиасы": [."формы"[] | select(."тип" == "Instruction.InstructionAlias"
            and ."битКодировки" == null and (."поляКодировки" | length) == 0)
          | ."путь"[:-1] as $base
          | $byPath[$base | tojson] as $match
          | select($match != null)
          | {"путь": ."путь", "основнаяФорма": $base, "поля": $match."поля"}],
        "провереноОсновныхФорм": ($supported | length),
        "пропущеноОсновныхФорм": (($forms | length) - ($supported | length))
      };
def matchA64Words($words):
    if ($words | type) != "array" then error("Нужен массив 32-битных слов")
    elif ($words | length) == 0 or any($words[] as $word | validWord($word); not)
        then error("Нужны каталог форм A64 и 32-битные слова")
    else . end
    | [."формы"[] | select(."тип" == "Instruction.Instruction")] as $forms
    | [$forms[] | select(supportedForm)
        | {form: ., pattern: ("^" + (."поляКодировки" | sort_by(-."смещение")
            | map(."шаблон") | join("") | gsub("x"; "[01]")) + "$")}] as $supported
    | [$words[] as $word | matchPreparedA64Word($word; $forms; $supported)];
def matchA64Word($word):
    matchA64Words([$word])[0];

def matchesBits($bits):
  if ._type != "Values.Value" or (.value | type) != "string"
     or (.value | test("^'[01x]+'$") | not) then null
  else .value[1:-1] as $pattern
    | if ($bits | length) != ($pattern | length) then null
      elif ($bits | contains("x") | not) then
        $bits | test("^" + ($pattern | gsub("x"; "[01]")) + "$")
      else
        ($bits | split("")) as $actual
        | ($pattern | split("")) as $expected
        | [range($expected | length) as $i
            | if $expected[$i] == "x" then true
              elif $actual[$i] == "x" then null
              else $actual[$i] == $expected[$i] end]
        | if any(.[]; . == false) then false
          elif all(.[]; . == true) then true else null end
      end
  end;

def compareBitOperand($bits):
    if $bits == null then null
    elif .op == "IN" then
        if .right._type != "AST.Set" then null
        else [.right.values[] | matchesBits($bits)]
          | if any(.[]; . == true) then true
            elif all(.[]; . == false) then false else null end
        end
    elif .op == "==" or .op == "!=" then
        .op as $op | .right | matchesBits($bits)
        | if . == null or $op == "==" then . else not end
    else null end;
