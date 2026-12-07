include "тела-sail";

def sailPattern($source; $decoder):
    [$source | scan("(?m)^function " + $decoder +
      " \\([^\\n]*\\) = \\{[\\s\\S]*?\\n\\}\\n\\nfunction clause __DecodeA64_DataProcReg \\(\\(pc, \\(\\[([^\\n]+)\\] as __opcode\\)\\)") | .[0]]
    | if length != 1 then error("Не найден шаблон декодирования Sail: " + $decoder) else .[0] end
    | split(", ")
    | map(if . == "bitzero" then "0" elif . == "bitone" then "1" elif . == "_" then "x"
          else error("Неизвестный бит декодера Sail") end) | join("");

def logicalEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_logical_shiftedreg") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_logical_shiftedreg")) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder) != ("x" + $pattern[1:])
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("let 'm = UInt(Rm);")
             and contains("execute_aarch64_instrs_integer_logical_shiftedreg(d, datasize, invert, m, n, op, setflags,") | not)
         or ($execute | contains("X_read(n, datasize)") and contains("ShiftReg(m, shift_type, shift_amount, datasize)")
             and contains("X_set(d, datasize) =") and contains("if setflags then {\n        (PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) =") | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | [$decode | scan("0b(" + $pattern[1:3] +
        ") => \\{\\n +op = LogicalOp_[A-Z]+;\\n +setflags = (true|false)\\n") | .[1]] as $flags
    | if ($flags | length) != 1 then error("Не определена запись NZCV: " + $operation) else . end
    | {"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],"состояниеЧтения":[],
       "состояниеЗаписи":(if $flags[0] == "true" then ["NZCV"] else [] end)};

def logicalForm:
    ."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","dpreg","log_shift"];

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
