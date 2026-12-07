include "тела-sail";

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

def sailPattern($source; $decoder; $class):
    [$source | scan("(?m)^function " + $decoder +
      " \\([^\\n]*\\) = \\{[\\s\\S]*?\\n\\}\\n\\nfunction clause __DecodeA64_" + $class + " \\(\\(pc, \\(\\[([^\\n]+)\\] as __opcode\\)\\)") | .[0]]
    | if length != 1 then error("Не найден шаблон декодирования Sail: " + $decoder) else .[0] end
    | split(", ")
    | map(if . == "bitzero" then "0" elif . == "bitone" then "1" elif . == "_" then "x"
          else error("Неизвестный бит декодера Sail") end) | join("");

def shiftedRegisterAccesses($decode; $execute):
    ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
        and contains("let 'm = UInt(Rm);"))
    and ($execute | contains("X_read(n, datasize)") and contains("ShiftReg(m, shift_type, shift_amount, datasize)")
        and contains("X_set(d, datasize) =") and contains("if setflags then {\n        (PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) ="));

def shiftedRegisterEffects($setflags):
    {"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],"состояниеЧтения":[],
     "состояниеЗаписи":(if $setflags then ["NZCV"] else [] end)};

def logicalEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_logical_shiftedreg") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_logical_shiftedreg")) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder; "DataProcReg") != ("x" + $pattern[1:])
         or (shiftedRegisterAccesses($decode; $execute) | not)
         or ($decode | contains("execute_aarch64_instrs_integer_logical_shiftedreg(d, datasize, invert, m, n, op, setflags,") | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | [$decode | scan("0b(" + $pattern[1:3] +
        ") => \\{\\n +op = LogicalOp_[A-Z]+;\\n +setflags = (true|false)\\n") | .[1]] as $flags
    | if ($flags | length) != 1 then error("Не определена запись NZCV: " + $operation) else . end
    | shiftedRegisterEffects($flags[0] == "true");

def addSubShiftEffects($source; $operation; $pattern):
    "execute_aarch64_instrs_integer_arithmetic_add_sub_shiftedreg" as $executor
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_arithmetic_add_sub_shiftedreg") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder; "DataProcReg") != ("x" + $pattern[1:])
         or (shiftedRegisterAccesses($decode; $execute) | not)
         or ($decode | contains("let setflags : bool = S == 0b1;") and
             contains($executor + "(d, datasize, m, n, setflags,") | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | shiftedRegisterEffects($pattern[2:3] == "1");

def addSubImmediateEffects($source; $operation; $pattern):
    "execute_aarch64_instrs_integer_arithmetic_add_sub_immediate" as $executor
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_arithmetic_add_sub_immediate") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder; "DataProcImm") != ("x" + $pattern[1:])
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("let setflags : bool = S == 0b1;")
             and contains($executor + "(d, datasize, imm, n, setflags,") | not)
         or ($execute | contains("if n == 31 then\n      SP_read()[datasize - 1 .. 0]\n    else\n      X_read(n, datasize)")
             and contains("if d == 31 & not_bool(setflags) then {\n        SP_set() = ZeroExtend(result, 64)\n    } else {\n        X_set(d, datasize) = result")
             and contains("if setflags then {\n        (PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) =") | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | ($pattern[2:3] == "1") as $flags
    | {"поляЧтения":["Rn"],"поляЗаписи":["Rd"],"состояниеЧтения":[],
       "состояниеЗаписи":(if $flags then ["NZCV"] else [] end),
       "поляСтековогоУказателя":(if $flags then ["Rn"] else ["Rn","Rd"] end)};

def logicalForm:
    ."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","dpreg","log_shift"];
