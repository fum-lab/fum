def nibbleBits:
    ["0000","0001","0010","0011","0100","0101","0110","0111",
     "1000","1001","1010","1011","1100","1101","1110","1111"];
def wordBits($word):
    nibbleBits as $nibbles
    | [$word | ascii_downcase | split("")[] | . as $digit | $nibbles["0123456789abcdef" | index($digit)]] | join("");
def bitsWord($bits):
    nibbleBits as $nibbles
    | [range(0; 32; 4) as $offset
        | $bits[$offset:($offset + 4)] as $nibble
        | ($nibbles | index($nibble)) as $i
        | "0123456789abcdef"[$i:($i + 1)]] | join("");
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
def mainForm($path):
    [."формы"[] | select(."путь" == $path and ."тип" == "Instruction.Instruction")] as $matches
    | if ($matches | length) != 1 then error("Нужен единственный путь основной формы") else $matches[0] end
    | if supportedForm | not then error("Нужен непротиворечивый шаблон на 32 бита") else . end;
def decodeA64Word($path; $word):
    if validWord($word) | not then error("Нужны каталог форм A64 и 32-битное слово") else . end
    | ."источник" as $source
    | mainForm($path)
    | wordBits($word) as $bits
    | if matchesForm($bits) | not then error("Слово не соответствует фиксированным битам формы") else . end
    | decodedForm($bits) + {"источник": $source, "слово": ($word | ascii_downcase)};
def resolvedFields($fields):
    ([."поляКодировки"[]."имя" | strings]) as $names
    | if ($fields | type != "object" or (keys - $names) != [])
      then error("Поля не соответствуют форме A64") else . end
    | [."поляКодировки" | sort_by(-."смещение")[] |
        ."имя" as $name | ."ширина" as $width | ."шаблон" as $template
        | (if $name != null and ($fields | has($name)) then $fields[$name] else $template end) as $bits
        | if ($bits | type != "string" or length != $width or (test("^[01]+$") | not))
          then error("Нужно двоичное значение полной ширины поля A64 " + ($name // "<без имени>"))
          elif $bits | test("^" + ($template | gsub("x"; "[01]")) + "$") | not
          then error("Подмена фиксированных битов поля A64 " + ($name // "<без имени>"))
          else {name: $name, offset: ."смещение", width: $width, bits: $bits} end];
def encodedForm($fields):
    (resolvedFields($fields) | map(.bits) | join("")) as $bits
    | decodedForm($bits) + {"слово": bitsWord($bits)};
def fieldRecipe($fields; $relocation; $operands):
    {Rd:0, Rn:1, Rm:2, Ra:3} as $registerFields
    | resolvedFields($fields)
    | map(if $relocation != null and .name == $relocation.name then
            [.offset, (.width + 2684354560), $relocation.target]
          elif .name != null and .width == 5 and $registerFields[.name] != null
               and $registerFields[.name] < ($operands | length) then
            [.offset, (.width + 1073741824), $registerFields[.name]]
          else
            [.offset, .width, (reduce (.bits | explode[]) as $bit (0; . * 2 + $bit - 48))]
          end)
    | if ($operands | length) == 0 then . else {fields:., registers:$operands} end;
def encodeA64Word($path; $fields):
    if ."схема" != "fum.a64-form-inventory.1" then error("Нужен каталог форм A64") else . end
    | ."источник" as $source
    | mainForm($path)
    | encodedForm($fields) + {"источник": $source};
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
def matchNamedA64Words($words; $names):
    if ($words | length) == 0 or any($words[] as $word | validWord($word); not)
        then error("Нужны каталог форм A64 и 32-битные слова")
    else . end
    | ."источник" as $source
    | INDEX($names[]; .) as $requested
    | [."формы"[]
        | select(."тип" == "Instruction.Instruction" and
            ($requested[."путь"[-1]] != null) and supportedForm)]
    | group_by(."путь"[-1])
    | INDEX(.[]; .[0]."путь"[-1]) as $candidates
    | [range($words | length) as $i
        | $names[$i] as $name
        | ($words[$i] | ascii_downcase) as $word
        | wordBits($word) as $bits
        | [($candidates[$name] // [])[] | select(matchesForm($bits))]
        | if length != 1 then error("Неоднозначная форма " + $name)
          else .[0] | decodedForm($bits) + {"слово":$word,"источник":$source} end];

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
