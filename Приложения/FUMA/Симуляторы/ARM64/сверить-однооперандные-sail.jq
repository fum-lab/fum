def functionBody($name):
    [scan("(?m)^function " + $name + " \\([^\\n]*\\) = \\{\\n(?<body>[\\s\\S]*?)\\n\\}")
      | .[0]]
    | if length == 1 then .[0] else error("Ожидалось одно определение Sail: " + $name) end;

def unaryEffects($source; $operation):
    ($source | functionBody("decode_" + ($operation | ascii_downcase) +
                            "_aarch64_instrs_integer_arithmetic_[a-z0-9_]+")) as $decode
    | [$decode | scan("(execute_aarch64_instrs_integer_arithmetic_[a-z0-9_]+)\\(") | .[0]] as $calls
    | if ($calls | length) != 1
        or ($decode | contains("let 'n = UInt(Rn);") and contains("let 'd = UInt(Rd);") | not)
      then error("Неподдерживаемое декодирование Sail: " + $operation) else . end
    | ($source | functionBody($calls[0])) as $execute
    | if ([$execute | scan("X_read\\(n, datasize\\)")] | length) != 1
        or ([$execute | scan("X_set\\(d, datasize\\) =")] | length) != 1
        or ($execute | contains("PSTATE"))
      then error("Не совпадают прямые обращения Sail: " + $operation)
      else {"поляЧтения":["Rn"],"поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[],
            "требуетCSSC":($decode | contains("if not_bool(HaveCSSC()) then {\n        throw(Error_Undefined())"))}
      end;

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
