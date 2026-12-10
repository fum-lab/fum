def indexedForms:
    group_by(."путь" | @json) | INDEX(.[]; .[0]."путь" | @json);

def constants:
    if ._type == "AST.BinaryOp" and .op == "&&" then
        (.left | constants), (.right | constants)
    elif ._type == "AST.BinaryOp" and .op == "==" then
        (if .left._type == "AST.Identifier" then [.left,.right] else [.right,.left] end) as [$field,$value]
        | select($field._type == "AST.Identifier" and $value._type == "Values.Value"
                 and ($value.value | type == "string" and test("^\u0027[01]+\u0027$")))
        | {key:$field.value, value:($value.value | .[1:-1])}
    else empty end;

def fixedFields($alias; $encoding; $path):
    ($encoding."поляКодировки" | map(select(."имя" != null)) | INDEX(.[]; ."имя")) as $fields
    | [$alias."условия"[] | select(."тип" == "Instruction.InstructionAlias") | ."условие" | constants
       | $fields[.key] as $field | select($field != null)
       | if (.value | length) != $field."ширина"
         then error("Ширина фиксированного поля не совпала: " + ($path | @json) + " " + .key)
         else . end]
    | group_by(.key) | map(
        if (map(.value) | unique | length) != 1
        then error("Противоречивое фиксированное поле: " + ($path | @json))
        else .[0] end)
    | from_entries;

def discardedWrite($path; $resources; $fixed):
    ($path[-1] |
        if IN("CMP","CMN","TST") then "Rd"
        elif test("^ST(ADD|CLR|EOR|SET|SMAX|SMIN|UMAX|UMIN)L?[BH]?$") then "Rt"
        else null end) as $destination
    | if $destination == null then {}
      elif $fixed[$destination] != "11111"
           or (($resources."поляСтековогоУказателя" // []) | index($destination)) != null
           or ($resources."поляЗаписи" | index($destination)) == null
      then error("Неверное поле нулевого результата: " + ($path | @json))
      elif $destination == "Rd" and ($resources."состояниеЗаписи" | index("NZCV")) == null
      then error("Потерян эффект записи NZCV псевдонима")
      elif $destination == "Rt" and $resources."эффектПамяти"."направление" != "чтение-и-запись"
      then error("Потерян эффект чтения и записи атомарного псевдонима")
      else {"игнорируемыеПоляЗаписи":[$destination]} end;

def zeroReads($path; $resources; $fixed):
    if ($path[1] | IN("dpimm","dpreg") | not) then {}
    else [$resources."поляЧтения"[] | . as $field
          | select($fixed[$field] == "11111"
                   and (($resources."поляСтековогоУказателя" // []) | index($field)) == null)] as $zero
      | if $zero == [] then {} else {"поляЧтенияНулевогоРегистра":$zero} end
    end;

if ($forms | length) != 1 or ($forms[0]."источник" | type) != "string"
   or $forms[0]."источник" != ."источник"
then error("Каталог псевдонимов относится к другому выпуску AARCHMRS")
else
    ($forms[0]."формы" | indexedForms) as $catalogue
    | (."деталиФорм" | indexedForms) as $details
    | ."деталиФорм" |= map(
        if has("ресурсыБазовойКодировки") | not then .
        else
            ."путь" as $path
            | ."ресурсыБазовойКодировки"."путь" as $base
            | ($catalogue[$path | @json] // []) as $aliases
            | ($catalogue[$base | @json] // []) as $encodings
            | ($details[$base | @json] // []) as $baseRows
            | if ($aliases | length) != 1 or ($encodings | length) != 1 or ($baseRows | length) != 1
                 or ($baseRows[0] | has("ресурсыИнструкции") | not)
              then error("Неоднозначная базовая кодировка: " + ($path | @json))
              else
                  fixedFields($aliases[0]; $encodings[0]; $path) as $fixed
                  | $baseRows[0]."ресурсыИнструкции" as $resources
                  | ."ресурсыБазовойКодировки" += ({"фиксированныеПоля":$fixed}
                      + discardedWrite($path; $resources; $fixed) + zeroReads($path; $resources; $fixed))
              end
        end)
end
