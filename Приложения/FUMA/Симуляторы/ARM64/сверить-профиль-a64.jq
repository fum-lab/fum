# null означает неизвестное условие. Доступность исполнения проверяется отдельно.
include "кодировка-a64" {search:"./"};

def conjunction($a; $b):
  if $a == false or $b == false then false
  elif $a == true and $b == true then true
  else null end;

def disjunction($a; $b):
  if $a == true or $b == true then true
  elif $a == false and $b == false then false
  else null end;

def numeric:
  if ._type == "AST.Integer" and (.value|type) == "number"
     and .value >= -4294967296 and .value <= 4294967296 then .value
  elif ._type == "AST.Function" and (.name == "UInt" or .name == "SInt")
       and .parameters == [] and (.arguments|length) == 1
       and .arguments[0]._type == "Types.Field" then
    .name as $interpretation |
    .arguments[0].value as $field |
    if $field.state != "AArch64" or $field.instance != null or $field.slices != null then null
    else
      [$profile[0]."регистры"[$field.name]."поля"[]? | select(."имя" == $field.field)] as $fields |
      if ($fields|length) != 1 or $fields[0]."допустимоеЗначение" != true
         or ($fields[0]."части"|length) != 1 then null
      else
        $fields[0]."части"[0]."биты" as $bits |
        if ($bits | test("^[01]{1,32}$") | not) then null
        else
          reduce ($bits | explode[]) as $digit
            (if $interpretation == "SInt" and $bits[0:1] == "1" then -1 else 0 end;
             . * 2 + ($digit - 48))
        end
      end
    end
  else null end;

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
        | reduce range($expected | length) as $i (true;
            conjunction(.; if $expected[$i] == "x" then true
                           elif $actual[$i] == "x" then null
                           else $actual[$i] == $expected[$i] end))
      end
  end;

def evaluate($features; $operands):

  if ._type == "AST.Bool" and (.value | type) == "boolean" then .value
  elif ._type == "AST.Function" and .name == "IsFeatureImplemented" and .parameters == []
       and (.arguments | length) == 1 and .arguments[0]._type == "AST.Identifier" then
    $features[.arguments[0].value]
  elif ._type == "AST.UnaryOp" and .op == "!" then
    (.expr | evaluate($features; $operands)) as $value |
    if $value == null then null else $value | not end
  elif ._type == "AST.BinaryOp" and (.op == "&&" or .op == "||") then
    (.left | evaluate($features; $operands)) as $left |
    (.right | evaluate($features; $operands)) as $right |
    if .op == "&&" then conjunction($left; $right)
    else disjunction($left; $right) end
  elif ._type == "AST.BinaryOp" and .left._type == "AST.Identifier"
       and (.op == "==" or .op == "!=" or .op == "IN") then
    $operands[.left.value] as $bits
    | if $bits == null then null
      elif .op == "IN" then
        if .right._type != "AST.Set" then null
        else reduce .right.values[] as $candidate
          (false; disjunction(.; ($candidate | matchesBits($bits)))) end
      else (.right | matchesBits($bits)) as $match
        | if $match == null or .op == "==" then $match else ($match | not) end
      end
  elif ._type == "AST.BinaryOp" and (.op == "==" or .op == "<" or .op == ">" or .op == ">=") then
    (.left | numeric) as $left |
    (.right | numeric) as $right |
    if $left == null or $right == null then null
    elif .op == "==" then $left == $right
    elif .op == "<" then $left < $right
    elif .op == ">" then $left > $right
    else $left >= $right end
  else null end;

# Возвращает только листья, которые влияют на ещё неизвестный результат.
def unresolved($features; $operands):
  if evaluate($features; $operands) != null then empty
  elif ._type == "AST.Function" and .name == "IsFeatureImplemented" and .parameters == []
       and (.arguments | length) == 1 and .arguments[0]._type == "AST.Identifier" then
    {"вид": "признак", "имя": .arguments[0].value}
  elif ._type == "AST.UnaryOp" and .op == "!" then .expr | unresolved($features; $operands)
  elif ._type == "AST.BinaryOp" and (.op == "&&" or .op == "||") then
    (.left, .right) | unresolved($features; $operands)
  elif ._type == "AST.BinaryOp" and .left._type == "AST.Identifier"
       and (.right._type == "Values.Value" or .right._type == "AST.Set") then
    {"вид": "полеОперанда", "имя": .left.value}
  else {"вид": "конструкция", "тип": ._type, "имя": (.op // .name // null)}
  end;

def instructionCandidates:
  ."слово" as $word
  | (."совпадения"[] | . + {"тип":"Instruction.Instruction", "слово":$word}),
    (."алиасы"[] | . + {"тип":"Instruction.InstructionAlias", "слово":$word});

def encodingOperands:
  if supportedForm then
    [."поляКодировки"[] | select(."имя" != null) | {key: ."имя", value: ."шаблон"}] | from_entries
  else {} end;

def formVerdict($features; $instruction; $patterns):
  ($instruction."поля" // $patterns) as $operands
  | (reduce ."условия"[]."условие" as $condition
           (true; conjunction(.; ($condition | evaluate($features; $operands))))) as $verdict
      | {"путь": ."путь", "тип": ."тип", "условие": $verdict}
        + (if $instruction != null then {"словоПроверки": $instruction."слово"} else {} end)
        + (if $instruction != null and ."тип" == "Instruction.InstructionAlias"
           then {"основнаяФорма": $instruction."основнаяФорма",
                 "предпочтениеАлиаса": (."предпочтение" | evaluate($features; $operands))}
           else {} end)
        + (if $verdict == null then
             {"неизвестныеУсловия": [."условия"[]."условие" | unresolved($features; $operands)] | unique}
           else {} end);

def inferredFeature($feature; $value):
  if .[$feature] == null then .[$feature] = $value
  elif .[$feature] != $value then error("Противоречивое следствие для признака: " + $feature)
  else . end;

def closeFeatureImplications($edges):
  . as $previous
  | reduce $edges[] as $edge (.;
      if .[$edge."признак"] == true then inferredFeature($edge."требует"; true)
      elif .[$edge."требует"] == false then inferredFeature($edge."признак"; false)
      else . end)
  | if . == $previous then . else closeFeatureImplications($edges) end;

if ."схема" != "fum.a64-form-inventory.1" or ($profile | length) != 1
   or $profile[0]."схема" != "fum.arm64-register-profile.1"
   or ($profile[0]."источник" != ."источник") or ($rules|length) != 1
   or $rules[0]."схема" != "fum.a64-el1-feature-rules.1" or $rules[0]."источник" != ."источник" then
  error("Неизвестный каталог форм или профиль регистров")
else
  (if ($ARGS.named | has("instruction") and has("instructionWord")) then
     error("Выберите либо конкретную форму, либо поиск форм по слову")
   elif ($ARGS.named | has("instructionWord")) then
     matchA64Word($ARGS.named.instructionWord)
     | [instructionCandidates]
   elif ($ARGS.named | has("instruction")) then
     $ARGS.named.instruction as $records
     | if ($records | length) != 1 or $records[0]."источник" != ."источник"
       then error("Неверное свидетельство слова ARM64 для каталога") else . end
     | (decodeA64Word($records[0]."путь"; $records[0]."слово")) as $decoded
     | if $records[0]."поля" != $decoded."поля"
       then error("Поля ARM64 не соответствуют проверенному слову") else [$decoded + {"тип":"Instruction.Instruction"}] end
   else [] end) as $instructions |
  INDEX($instructions[]; [."тип", ."путь"] | tojson) as $instructionByPath |
  ($profile[0]."регистры".CurrentEL."слово" == "0000000000000004") as $el1 |
  ($rules[0]."правила" | group_by(."признак") | map(
    .[0]."признак" as $feature |
    (if $el1 then map(."условие" | evaluate({}; {})) | map(select(. != null)) | unique else [] end) as $values |
    if ($values|length) > 1 then error("Противоречивые условия признака: " + $feature)
    else {key:$feature,value:$values[0]} end
  ) | from_entries | closeFeatureImplications($rules[0]."следствия" // [])) as $features |
  if ($ARGS.named | has("instructionWords")) then
    $ARGS.named.instructionWords as $batch
    | if ($batch | length) != 1 or ($ARGS.named | has("instruction") or has("instructionWord"))
      then error("Нужен один массив слов без одиночной формы или слова") else . end
    | INDEX(."формы"[]; [."тип", ."путь"] | tojson) as $forms
    | {
        "схема": "fum.a64-word-conditions.1",
        "источник": ."источник",
        "признаки": $features,
        "слова": [matchA64Words($batch[0])[]
          | . + {"формы": [instructionCandidates as $candidate
              | $forms[[$candidate."тип", $candidate."путь"] | tojson]
              | formVerdict($features; $candidate; {})]}]
      }
  else
  INDEX(."формы"[] | select(."тип" == "Instruction.Instruction"); ."путь" | tojson) as $mainForms |
  {
    "схема": "fum.a64-form-conditions.1",
    "источник": ."источник",
    "признаки": $features,
    "формы": [."формы"[]
      | $instructionByPath[[."тип", ."путь"] | tojson] as $instruction
      | (if $instruction != null then {}
         elif ."тип" == "Instruction.InstructionAlias" and ."битКодировки" == null and (."поляКодировки" | length) == 0
         then $mainForms[."путь"[:-1] | tojson] | encodingOperands
         else encodingOperands end) as $patterns
      | formVerdict($features; $instruction; $patterns)]
  }
  end
end
