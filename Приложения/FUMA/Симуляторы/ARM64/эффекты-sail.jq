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

def logicalWritesFlags($decode; $opc; $operation):
    [$decode | scan("0b(" + $opc +
        ") => \\{\\n +op = LogicalOp_[A-Z]+;\\n +setflags = (true|false)\\n") | .[1]] as $flags
    | if ($flags | length) != 1 then error("Не определена запись NZCV: " + $operation) else . end
    | $flags[0] == "true";

def logicalEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_logical_shiftedreg") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_logical_shiftedreg")) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder; "DataProcReg") != ("x" + $pattern[1:])
         or (shiftedRegisterAccesses($decode; $execute) | not)
         or ($decode | contains("execute_aarch64_instrs_integer_logical_shiftedreg(d, datasize, invert, m, n, op, setflags,") | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | shiftedRegisterEffects(logicalWritesFlags($decode; $pattern[1:3]; $operation));

def logicalImmediateEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_logical_immediate") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_logical_immediate")) as $execute
    | sailPattern($source; $decoder; "DataProcImm") as $rawPattern
    | (if $pattern[0:1] == "0" and $rawPattern[9:10] == "x"
          and ($decode | contains("if sf == 0b0 & N != 0b0 then {\n        throw(Error_Undefined())"))
       then "0" + $rawPattern[1:9] + "0" + $rawPattern[10:]
       else $pattern[0:1] + $rawPattern[1:] end) as $specialized
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not) or $rawPattern[0:1] != "x" or $specialized != $pattern
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("execute_aarch64_instrs_integer_logical_immediate(d, datasize, imm, n, op, setflags)") | not)
         or ($execute | contains("X_read(n, datasize)")
             and contains("if d == 31 & not_bool(setflags) then {\n        SP_set() = ZeroExtend(result, 64)\n    } else {\n        X_set(d, datasize) = result")
             and contains("if setflags then {\n        (PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) =") | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | logicalWritesFlags($decode; $pattern[1:3]; $operation) as $flags
    | {"поляЧтения":["Rn"],"поляЗаписи":["Rd"],"состояниеЧтения":[],
       "состояниеЗаписи":(if $flags then ["NZCV"] else [] end)}
    + (if $flags then {} else {"поляСтековогоУказателя":["Rd"]} end);

def moveWideEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_ins_ext_insert_movewide") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_ins_ext_insert_movewide")) as $execute
    | sailPattern($source; $decoder; "DataProcImm") as $rawPattern
    | (if $pattern[0:1] == "0" and $rawPattern[9:10] == "x"
          and ($decode | contains("if sf == 0b0 & [hw[1]] == 0b1 then {\n        throw(Error_Undefined())"))
       then "0" + $rawPattern[1:9] + "0" + $rawPattern[10:]
       else $pattern[0:1] + $rawPattern[1:] end) as $specialized
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not) or $rawPattern[0:1] != "x" or $specialized != $pattern
         or ($decode | contains("let 'd = UInt(Rd);")
             and contains("execute_aarch64_instrs_integer_ins_ext_insert_movewide(d, datasize, imm, opcode, pos)") | not)
         or ($execute | contains("if opcode == MoveWideOp_K then {\n        result = X_read(d, datasize)")
             and contains("X_set(d, datasize) =") and (contains("PSTATE") | not) | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | [$decode | scan("0b(" + $pattern[1:3] +
        ") => \\{\\n +opcode = MoveWideOp_([KNZ])\\n") | .[1]] as $opcode
    | if ($opcode | length) != 1 then error("Не определена операция широкой пересылки: " + $operation) else . end
    | {"поляЧтения":(if $opcode[0] == "K" then ["Rd"] else [] end),
       "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]};

def bitfieldEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_bitfield") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_bitfield")) as $execute
    | sailPattern($source; $decoder; "DataProcImm") as $rawPattern
    | $pattern[0:1] as $width
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or $rawPattern[0:1] != "x" or $rawPattern[9:10] != "x"
         or ($width + $rawPattern[1:9] + $width + $rawPattern[10:]) != $pattern
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("if sf == 0b1 & N != 0b1 then {\n        throw(Error_Undefined())")
             and contains("if sf == 0b0 & ((N != 0b0 | [immr[5]] != 0b0) | [imms[5]] != 0b0) then {\n        throw(Error_Undefined())")
             and contains("execute_aarch64_instrs_integer_bitfield(d, datasize, extend, inzero, n,") | not)
         or ($execute | contains("if inzero then Zeros(datasize) else\n      X_read(d, datasize);")
             and contains("X_read(n, datasize)") and contains("X_set(d, datasize) =")
             and (contains("PSTATE") | not) | not)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | [$decode | scan("0b(" + $pattern[1:3] +
        ") => \\{\\n +inzero = (true|false);") | .[1]] as $inzero
    | if ($inzero | length) != 1 then error("Не определено чтение Rd: " + $operation) else . end
    | {"поляЧтения":(if $inzero[0] == "true" then ["Rn"] else ["Rn","Rd"] end),
       "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]};

def addSubEffects($source; $operation; $pattern; $variant):
    {
        addsub_shift: {suffix:"shiftedreg", class:"DataProcReg", stack:false, second:"ShiftReg(m, shift_type, shift_amount, datasize)",
                      call:"(d, datasize, m, n, setflags,", carry:false},
        addsub_imm: {suffix:"immediate", class:"DataProcImm", stack:true, second:null,
                    call:"(d, datasize, imm, n, setflags,", carry:false},
        addsub_ext: {suffix:"extendedreg", class:"DataProcReg", stack:true, second:"ExtendReg(m, extend_type, shift, datasize)",
                    call:"(d, datasize, extend_type, m, n, setflags,", carry:false},
        addsub_carry: {suffix:"carry", class:"DataProcReg", stack:false, second:"X_read(m, datasize)",
                      call:"(d, datasize, m, n, setflags,", carry:true}
    }[$variant] as $semantics
    | ("execute_aarch64_instrs_integer_arithmetic_add_sub_" + $semantics.suffix) as $executor
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_arithmetic_add_sub_" + $semantics.suffix) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder; $semantics.class) != ("x" + $pattern[1:])
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("let setflags : bool = S == 0b1;")
             and contains($executor + $semantics.call) | not)
         or ($semantics.second != null and
             (($decode | contains("let 'm = UInt(Rm);") | not)
              or ($execute | contains($semantics.second) | not)))
         or ($execute | contains("X_read(n, datasize)") and contains("X_set(d, datasize) =")
             and contains("if setflags then {\n        (PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) =") | not)
         or ($semantics.stack and ($execute |
             contains("if n == 31 then\n      SP_read()[datasize - 1 .. 0]\n    else\n      X_read(n, datasize)")
             and contains("if d == 31 & not_bool(setflags) then {\n        SP_set() = ZeroExtend(result, 64)\n    } else {\n        X_set(d, datasize) = result") | not))
         or ($execute | contains("AddWithCarry(operand1, operand2, PSTATE.C)") != $semantics.carry)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | ($pattern[2:3] == "1") as $flags
    | {"поляЧтения":(if $semantics.second == null then ["Rn"] else ["Rn","Rm"] end),
       "поляЗаписи":["Rd"],"состояниеЧтения":(if $semantics.carry then ["NZCV"] else [] end),
       "состояниеЗаписи":(if $flags then ["NZCV"] else [] end)}
    + (if $semantics.stack then {"поляСтековогоУказателя":(if $flags then ["Rn"] else ["Rn","Rd"] end)}
       else {} end);

def conditionFlags($base):
    [$base | scan("(?m)^function ConditionHolds cond = \\{\\n([\\s\\S]*?)\\n\\}") | .[0]] as $body
    | if ($body | length) != 1 or
         ([$body[0] | scan("PSTATE\\.([A-Z]+)") | .[0]] | unique) != ["C","N","V","Z"]
      then error("Не подтверждено чтение NZCV в ConditionHolds") else ["NZCV"] end;

def conditionalEffects($source; $base; $operation; $pattern; $variant):
    {
        condsel: {suffix:"select", call:"(condition, d, datasize, else_inc, else_inv, m, n)", second:true, select:true},
        condcmp_reg: {suffix:"compare_register", call:"(condition, datasize, flags, m, n, sub_op)", second:true, select:false},
        condcmp_imm: {suffix:"compare_immediate", call:"(condition, datasize, flags, imm, n, sub_op)", second:false, select:false}
    }[$variant] as $semantics
    | ("execute_aarch64_instrs_integer_conditional_" + $semantics.suffix) as $executor
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_conditional_" + $semantics.suffix) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or sailPattern($source; $decoder; "DataProcReg") != ("x" + $pattern[1:])
         or ($decode | contains("let 'n = UInt(Rn);") and contains("let condition : bits(4) = cond;")
             and contains($executor + $semantics.call) | not)
         or ($execute | contains("if ConditionHolds(condition) then {") and contains("X_read(n, datasize)") | not)
         or ($semantics.second and ($decode | contains("let 'm = UInt(Rm);") | not))
         or ($execute | contains("X_read(m, datasize)") != $semantics.second)
         or (if $semantics.select then
               ($decode | contains("let 'd = UInt(Rd);") | not) or
               ($execute | contains("X_set(d, datasize) =") and (contains("PSTATE") | not) | not)
             else
               ($execute | contains("(PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) = flags;")
                and (contains("X_set(") | not) | not)
             end)
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | {"поляЧтения":(if $semantics.second then ["Rn","Rm"] else ["Rn"] end),
       "поляЗаписи":(if $semantics.select then ["Rd"] else [] end),
       "состояниеЧтения":conditionFlags($base),
       "состояниеЗаписи":(if $semantics.select then [] else ["NZCV"] end)};

def multiplyDivideEffects($source; $operation; $pattern):
    (if $operation | IN("MADD","MSUB") then "mul_uniform_add_sub"
     elif $operation | IN("SMADDL","SMSUBL","UMADDL","UMSUBL") then "mul_widening_32_64"
     elif $operation | IN("SMULH","UMULH") then "mul_widening_64_128hi"
     elif $operation | IN("SDIV","UDIV") then "div"
     else error("Не поддерживается операция Sail: " + $operation) end) as $family
    | ("execute_aarch64_instrs_integer_arithmetic_" + $family) as $executor
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_arithmetic_" + $family) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | sailPattern($source; $decoder; "DataProcReg") as $rawPattern
    | ($family | IN("mul_uniform_add_sub", "mul_widening_32_64")) as $accumulate
    | (if $accumulate then "(a, d, datasize, destsize, m, n, sub_op" else "(d, datasize, m, n, is_unsigned)" end) as $call
    | if ($pattern | test("^[01][01]{2}[01x]{29}$") | not)
         or (if $rawPattern[0:1] == "x" then $pattern[0:1] + $rawPattern[1:] else $rawPattern end) != $pattern
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("let 'm = UInt(Rm);") and contains($executor + $call) | not)
         or ($execute | contains("X_read(n, datasize)") and contains("X_read(m, datasize)")
             and test("X_set\\(d, (datasize|destsize|64)\\) =")
             and (test("PSTATE|SP_read|SP_set") | not) | not)
         or ($execute | contains("X_read(a, destsize)") != $accumulate)
         or ($accumulate and ($decode | contains("let 'a = UInt(Ra);") | not))
      then error("Не совпадают кодировка или обращения Sail: " + $operation) else . end
    | {"поляЧтения":(if $accumulate then ["Rn","Rm","Ra"] else ["Rn","Rm"] end),
       "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]};

def logicalForm:
    ."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","dpreg","log_shift"];

def scalarMemoryEffects($source; $base; $operation; $pattern; $family):
    ({
      ldst_pos: {decoder:"immediate_unsigned", major:"1", suffix:"x{22}", offset:"LSL(ZeroExtend(imm12, 64), scale)"},
      ldst_immpre: {decoder:"immediate_signed_pre_idx", major:"0", suffix:"0x{9}11x{10}", offset:"SignExtend(imm9, 64)", index:"до-доступа"},
      ldst_immpost: {decoder:"immediate_signed_post_idx", major:"0", suffix:"0x{9}01x{10}", offset:"SignExtend(imm9, 64)", index:"после-доступа"},
      ldst_unscaled: {decoder:"immediate_signed_offset_normal", executor:"immediate_signed_offset_normal",
                      major:"0", suffix:"0x{9}00x{10}", offset:"SignExtend(imm9, 64)"},
      ldst_unpriv: {decoder:"immediate_signed_offset_unpriv", executor:"immediate_signed_offset_unpriv",
                    major:"0", suffix:"0x{9}10x{10}", offset:"SignExtend(imm9, 64)",
                    privilege:"AArch64_IsUnprivAccessPriv"},
      ldst_regoff: {decoder:"register", executor:"register", major:"0", suffix:"1x{5}(xxxx|011x)10x{10}"}
    }[$family]) as $mode
    | ($mode.index != null) as $writeback
    | ($family == "ldst_regoff") as $registerOffset
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_memory_single_general_" + $mode.decoder) as $decoder
    | ("execute_aarch64_instrs_memory_single_general_" + ($mode.executor // "immediate_signed_post_idx")) as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | sailPattern($source; $decoder; "LoadStore") as $rawPattern
    | ($pattern[8:10] != "00") as $load
    | if ($pattern | test("^[01]{2}11100" + $mode.major + "[01]{2}" + $mode.suffix + "$") | not)
         or ([range(32) as $i | select($rawPattern[$i:$i+1] != "x" and $rawPattern[$i:$i+1] != $pattern[$i:$i+1])] | length) != 0
         or $rawPattern[2:8] != $pattern[2:8]
         or (if $registerOffset then $rawPattern[10:] != ("1" + ("x" * 9) + "10" + ("x" * 10))
              else $rawPattern[10:] != $pattern[10:] end)
         or ($decode | contains("wback : bool = " + ($writeback | tostring) + ";")
             and contains("postindex : bool = " + (($family == "ldst_immpost") | tostring) + ";")
             and contains("let 'scale = UInt(size);")
             and contains("let 'datasize = (8 << scale);") and contains("let 'n = UInt(Rn);")
             and contains("let 't = UInt(Rt);")
             and contains("memop = if [opc[0]] == 0b1 then MemOp_LOAD else MemOp_STORE;")
             and contains("memop = MemOp_LOAD;")
             | not)
         or (if $registerOffset then
               ($decode | contains("let 'm = UInt(Rm);")
                and contains("if [option_name[1]] == 0b0 then")
                and contains("DecodeRegExtend(option_name)")
                and contains("let 'shift = if S == 0b1 then scale else 0;")
                and contains($executor + "(datasize, extend_type, m, memop, n, nontemporal, postindex, regsize, rt_unknown, shift, is_signed, t, tagchecked, wb_unknown, wback)") | not)
               or ($execute | contains("let offset : bits(64) = ExtendReg(m, extend_type, shift, 64);") | not)
               or ($base | functionBody("ExtendReg") | contains("X_read(reg, N)") | not)
             else
               ($decode | contains($mode.offset)
                and contains($executor + "(datasize, memop, n, nontemporal, offset, postindex, regsize, rt_unknown, is_signed, t, tagchecked, wb_unknown, wback)") | not)
             end)
         or ($execute | contains("address = SP_read()") and contains("address = X_read(n, 64)")
             and contains("address = address + offset") and contains("data = X_read(t, datasize)")
             and contains("Mem_set(address, DIV(datasize, 8), accdesc) = data")
             and contains("Mem_read(address, DIV(datasize, 8), accdesc)")
             and contains("X_set(t, regsize) = SignExtend(data, regsize)")
             and contains("X_set(t, regsize) = ZeroExtend(data, regsize)") | not)
         or ($mode.privilege != null and (
             ($execute | contains("let privileged : bool = AArch64_IsUnprivAccessPriv();")
                and contains("CreateAccDescGPR(memop, nontemporal, privileged, tagchecked)") | not)
             or ($base | functionBody($mode.privilege)
                | contains("? if ? == EL0 => {\n          privileged = false")
                  and contains("HaveUAOExt() & PSTATE.UAO == 0b1") | not)))
         or ($writeback and (
             ($decode | contains("if ((memop == MemOp_LOAD & wback) & n == t) & n != 31 then")
              and contains("if ((memop == MemOp_STORE & wback) & n == t) & n != 31 then")
              and contains("ConstrainUnpredictable(Unpredictable_WBOVERLAPLD)")
              and contains("ConstrainUnpredictable(Unpredictable_WBOVERLAPST)") | not)
             or ($execute | contains("if not_bool(postindex) then {\n        address = address + offset")
              and contains("if wback then {")
              and contains("else if postindex then {\n            address = address + offset")
              and contains("SP_set() = address") and contains("X_set(n, 64) = address") | not)))
      then error("Не совпадают кодировка или обращения памяти Sail: " + $operation + " " + $family) else . end
    | {"поляЧтения":(["Rn"] + (if $registerOffset then ["Rm"] else [] end) + (if $load then [] else ["Rt"] end)),
       "поляЗаписи":((if $load then ["Rt"] else [] end) + (if $writeback then ["Rn"] else [] end)),
       "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
       "эффектПамяти":({"направление":(if $load then "чтение" else "запись" end),
                       "байтов":({"00":1,"01":2,"10":4,"11":8}[$pattern[0:2]])}
          + (if $writeback then {"индексация":$mode.index} else {} end)
          + (if $mode.privilege != null then {"правилоПривилегий":$mode.privilege} else {} end))};

def pairMemoryEffects($source; $operation; $pattern; $family):
    ({
      ldstnapair_offs: {decoder:"no_alloc", mode:"00"},
      ldstpair_off: {decoder:"offset", mode:"10"},
      ldstpair_pre: {decoder:"pre_idx", mode:"11", index:"до-доступа"},
      ldstpair_post: {decoder:"post_idx", mode:"01", index:"после-доступа"}
    }[$family]) as $mode
    | ($mode.index != null) as $writeback
    | ($family == "ldstnapair_offs") as $nonTemporal
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_memory_pair_general_" + $mode.decoder) as $decoder
    | ("execute_aarch64_instrs_memory_pair_general_" + (if $nonTemporal then "no_alloc" else "post_idx" end)) as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | sailPattern($source; $decoder; "LoadStore") as $rawPattern
    | ($pattern[9:10] == "1") as $load
    | (if $nonTemporal then "(datasize, memop, n, nontemporal, offset, postindex, rt_unknown, t, t2, tagchecked, wback)"
       else "(datasize, memop, n, nontemporal, offset, postindex, rt_unknown, is_signed, t, t2, tagchecked, wb_unknown, wback)" end) as $call
    | if ($pattern | test("^(00|01|10)10100" + $mode.mode + "[01]x{22}$") | not)
         or $rawPattern[2:] != $pattern[2:]
         or any(range(2); . as $i | $rawPattern[$i:$i+1] != "x" and $rawPattern[$i:$i+1] != $pattern[$i:$i+1])
         or (($pattern[1:2] == "1") != ($operation == "LDPSW"))
         or ($decode | contains("wback : bool = " + ($writeback | tostring) + ";")
             and contains("postindex : bool = " + (($family == "ldstpair_post") | tostring) + ";")
             and contains("nontemporal : bool = " + ($nonTemporal | tostring) + ";")
             and contains("let memop : MemOp = if L == 0b1 then MemOp_LOAD else MemOp_STORE;")
             and contains("let 'n = UInt(Rn);") and contains("let 't = UInt(Rt);")
             and contains("let 't2 = UInt(Rt2);") and contains("let 'scale = 2 + UInt([opc[1]]);")
             and contains("let 'datasize = (8 << scale);") and contains("LSL(SignExtend(imm7, 64), scale)")
             and contains("if memop == MemOp_LOAD & t == t2 then")
             and contains("ConstrainUnpredictable(Unpredictable_LDPOVERLAP)")
             and contains($executor + $call) | not)
         or ($execute | contains("let 'dbytes = DIV(datasize, 8);")
             and contains("address = SP_read()") and contains("address = X_read(n, 64)")
             and contains("if not_bool(postindex) then {\n        address = address + offset")
             and contains("data1 = X_read(t, datasize)") and contains("data2 = X_read(t2, datasize)")
             and contains("Mem_set(address + 0, dbytes, accdesc) = data1")
             and contains("Mem_set(address + dbytes, dbytes, accdesc) = data2")
             and contains("Mem_read(address + 0, dbytes, accdesc)")
             and contains("Mem_read(address + dbytes, dbytes, accdesc)")
             and contains("Mem_read__1(address, 2 * dbytes, accdesc, ispair)")
             and contains("X_set(t, datasize) = data1") and contains("X_set(t2, datasize) = data2") | not)
         or ($operation == "LDPSW" and (
             ($decode | contains("let is_signed : bool = [opc[0]] != 0b0;") | not)
             or ($execute | contains("X_set(t, 64) = SignExtend(data1, 64)")
                 and contains("X_set(t2, 64) = SignExtend(data2, 64)") | not)))
         or ($writeback and (
             ($decode | contains("(t == n | t2 == n)) & n != 31 then")
              and contains("ConstrainUnpredictable(Unpredictable_WBOVERLAPLD)")
              and contains("ConstrainUnpredictable(Unpredictable_WBOVERLAPST)") | not)
             or ($execute | contains("if wback then {") and contains("SP_set() = address")
              and contains("X_set(n, 64) = address") | not)))
      then error("Не совпадают кодировка или обращения парной формы Sail: " + $operation + " " + $family) else . end
    | {"поляЧтения":(if $load then ["Rn"] else ["Rn","Rt","Rt2"] end),
       "поляЗаписи":((if $load then ["Rt","Rt2"] else [] end) + (if $writeback then ["Rn"] else [] end)),
       "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
       "эффектПамяти":({"направление":(if $load then "чтение" else "запись" end),
                        "байтов":(if $pattern[0:1] == "1" then 8 else 4 end), "элементов":2}
          + (if $writeback then {"индексация":$mode.index} else {} end))};

def literalMemoryEffects($source; $operation; $pattern):
    ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_memory_literal_general") as $decoder
    | "execute_aarch64_instrs_memory_literal_general" as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | sailPattern($source; $decoder; "LoadStore") as $rawPattern
    | ($pattern[0:2]) as $opc
    | if ($pattern | test("^(00|01|10)011000x{24}$") | not)
         or $rawPattern[2:] != $pattern[2:]
         or any(range(2); . as $i | $rawPattern[$i:$i+1] != "x" and $rawPattern[$i:$i+1] != $pattern[$i:$i+1])
         or (($opc == "10") != ($operation == "LDRSW_lit"))
         or ($decode | contains("let 't = UInt(Rt);")
             and contains("memop : MemOp = MemOp_LOAD;")
             and contains("0b00 => {\n          size = 4")
             and contains("0b01 => {\n          size = 8")
             and contains("0b10 => {\n          size = 4;\n          is_signed = true")
             and contains("SignExtend(imm19 @ 0b00, 64)")
             and contains($executor + "(memop, nontemporal, offset, is_signed, size, t, tagchecked)") | not)
         or ($execute | contains("let address : bits(64) = PC_read() + offset;")
             and contains("Mem_read(address, size, accdesc)")
             and contains("X_set(t, 64) = SignExtend(data, 64)")
             and contains("X_set(t, size * 8) = data") | not)
      then error("Не совпадают кодировка или PC-относительная загрузка Sail: " + $operation) else . end
    | {"поляЧтения":[],"поляЗаписи":["Rt"],"состояниеЧтения":["PC"],"состояниеЗаписи":[],
       "эффектПамяти":{"направление":"чтение","байтов":(if $opc == "01" then 8 else 4 end)}};

def directBranchEffects($source; $base; $operation; $pattern):
    ({
      B_uncond: {family:"unconditional_immediate", pattern:"000101x{26}", field:"imm26"},
      BL: {family:"unconditional_immediate", pattern:"100101x{26}", field:"imm26"},
      B_cond: {family:"conditional_cond", pattern:"01010100x{19}0x{4}", field:"imm19"},
      BC_cond: {family:"conditional_hinted", pattern:"01010100x{19}1x{4}", field:"imm19"},
      CBZ: {family:"conditional_compare", pattern:"[01]0110100x{24}", field:"imm19"},
      CBNZ: {family:"conditional_compare", pattern:"[01]0110101x{24}", field:"imm19"},
      TBZ: {family:"conditional_test", pattern:"x0110110x{24}", field:"imm14"},
      TBNZ: {family:"conditional_test", pattern:"x0110111x{24}", field:"imm14"}
    }[$operation]) as $mode
    | ($mode.family == "unconditional_immediate") as $unconditional
    | ($mode.family | IN("conditional_cond","conditional_hinted")) as $flags
    | ($mode.family | IN("conditional_compare","conditional_test")) as $register
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_branch_" + $mode.family) as $decoder
    | ("execute_aarch64_instrs_branch_" + $mode.family) as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | sailPattern($source; $decoder; "BranchExcSys") as $rawPattern
    | if ($pattern | test("^" + $mode.pattern + "$") | not)
         or (if $mode.family == "conditional_compare" then $rawPattern != ("x" + $pattern[1:]) else $rawPattern != $pattern end)
         or ($decode | contains("SignExtend(" + $mode.field + " @ 0b00, 64)") and contains($executor + "(") | not)
         or ($execute | contains("BranchTo(PC_read() + offset,") | not)
         or ($base | functionBody("BranchTo") | contains("_PC = target_vaddress") | not)
         or ($register and ($decode | contains("let 't = UInt(Rt);") | not))
         or ($register and ($execute | contains("X_read(t, datasize)") | not))
         or ($mode.family == "conditional_compare" and (
              ($decode | contains("if sf == 0b1 then 64 else 32") and contains("iszero : bool = op == 0b0")
                 and contains($executor + "(datasize, iszero, offset, t)") | not)
              or ($execute | contains("if IsZero(operand1) == iszero then") | not)))
         or ($mode.family == "conditional_test" and (
              ($decode | contains("if b5 == 0b1 then 64 else 32") and contains("UInt(b5 @ b40)")
                 and contains($executor + "(bit_pos, bit_val, datasize, offset, t)") | not)
              or ($execute | contains("if [operand[bit_pos]] == bit_val then") | not)))
         or ($flags and ($execute | contains("ConditionHolds(condition)") | not))
         or ($operation == "BC_cond" and ($decode | contains("if not_bool(HaveFeatHBC()) then") | not))
         or ($unconditional and (
             ($decode | contains("if op == 0b1 then BranchType_DIRCALL else") | not)
             or ($execute | contains("if branch_type == BranchType_DIRCALL then")
                 and contains("X_set(30, 64) = PC_read() + 4")
                 and contains("AddGCSRecord(PC_read() + 4)") | not)))
         or (($unconditional | not) and ($execute | contains("BranchNotTaken(BranchType_DIR, branch_conditional)") | not))
      then error("Не совпадают кодировка или эффекты прямого перехода Sail: " + $operation) else . end
    | {"поляЧтения":(if $register then ["Rt"] else [] end),"поляЗаписи":[],
       "состояниеЧтения":((if $flags then conditionFlags($base) else [] end) + ["PC"]),
       "состояниеЗаписи":(if $operation == "BL" then ["PC","X30"] else ["PC"] end),
       "полеПерехода":$mode.field}
      + (if $operation == "BL" then {"видПерехода":"вызов","условныйЭффект":"GCS"}
         elif $unconditional then {"видПерехода":"безусловный"}
         else {} end);

def registerBranchEffects($source; $base; $operation; $pattern):
    ($operation | IN("BRA","BLRA","RETA")) as $pac
    | (if $pac then $operation[:-1] else $operation end) as $plain
    | ({BR:{opcode:"00", branch:"INDIR"}, BLR:{opcode:"01", branch:"INDCALL"},
        RET:{opcode:"10", branch:"RET"}}[$plain]) as $mode
    | "aarch64_instrs_branch_unconditional_register" as $family
    | ("decode_" + ($operation | ascii_downcase) + "_" + $family) as $decoder
    | ("execute_" + $family) as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | ("110101100" + $mode.opcode + "11111000000xxxxx00000") as $encoding
    | sailPattern($source; $decoder; "BranchExcSys") as $rawPattern
    | ($pattern[7:8] == "1") as $registerModifier
    | ($pattern[21:22]) as $keyBit
    | ($plain == "RET") as $return
    | (if $return then "1111111111"
       elif $registerModifier then "xxxxxxxxxx" else "xxxxx11111" end) as $operands
    | if (if $pac then
            ($pattern != ("1101011" + (if $registerModifier then "1" else "0" end) + "0" + $mode.opcode
                + "1111100001" + $keyBit + $operands))
            or ($keyBit | IN("0","1") | not)
            or ($plain == "RET" and $registerModifier)
            or $rawPattern != (if $return then $pattern[0:21] + "x" + $operands
                                else $pattern[0:7] + "x" + $pattern[8:21] + "xxxxxxxxxxx" end)
            or ($decode | contains("let 'm = UInt(Rm);") and contains("let use_key_a : bool = M == 0b0;")
                and contains("Z == 0b1 & m == 31") and contains("not_bool(HavePACExt())") | not)
            or ($plain == "RET" and ($decode | contains("n = 30;") and contains("source_is_sp = true") | not))
            or ($execute | contains("if pac then {") and contains("if source_is_sp then SP_read() else")
                and contains("X_read(m, 64)") and contains("let auth_then_branch : bool = true;")
                and test("if use_key_a then \\{\\s*target = AuthIA\\(target, modifier, auth_then_branch\\)\\s*\\} else \\{\\s*target = AuthIB\\(target, modifier, auth_then_branch\\)") | not)
          else $pattern != $encoding or $rawPattern != $encoding end)
         or ($decode | contains("n : range(0, 31) = UInt(Rn);")
             and contains("let pac : bool = A == 0b1;")
             and test("0b" + $mode.opcode + " => \\{\\s*branch_type = BranchType_" + $mode.branch + "\\s*\\}")
             and contains($executor + "(branch_type, m, n, pac, source_is_sp, use_key_a)") | not)
         or ($execute | contains("target : bits(64) = X_read(n, 64);")
             and contains("BranchTo(target, branch_type, branch_conditional)")
             and contains("let branch_conditional : bool = false;") | not)
         or ($base | functionBody("BranchTo") | contains("_PC = target_vaddress") | not)
         or ($plain == "BR" and ($execute | test(
             "BranchType_INDIR => \\{\\s*if InGuardedPage then \\{\\s*if n == 16 \\| n == 17 then \\{\\s*BTypeNext = 0b01\\s*\\} else \\{\\s*BTypeNext = 0b11\\s*\\}\\s*\\} else \\{\\s*BTypeNext = 0b01") | not))
         or ($plain == "BLR" and ($execute | test("BranchType_INDCALL => \\{\\s*BTypeNext = 0b10")
             and test("if branch_type == BranchType_INDCALL then \\{\\s*if HaveGCS\\(\\) & GCSPCREnabled\\(PSTATE.EL\\) then \\{\\s*AddGCSRecord\\(PC_read\\(\\) \\+ 4\\)\\s*\\};\\s*X_set\\(30, 64\\) = PC_read\\(\\) \\+ 4") | not))
         or ($plain == "RET" and ($execute | test("BranchType_RET => \\{\\s*BTypeNext = 0b00")
             and contains("if (branch_type == BranchType_RET & HaveGCS()) & GCSPCREnabled(PSTATE.EL) then")
             and contains("target = LoadCheckGCSRecord(target, inst_type);")
             and contains("SetCurrentGCSPointer(GetCurrentGCSPointer() + 8)") | not))
      then error("Не совпадают кодировка или эффекты регистрового перехода Sail: " + $operation) else . end
    | {"поляЧтения":(if $pac and $return then []
                      elif $pac and $registerModifier then ["Rn","Rm"] else ["Rn"] end),"поляЗаписи":[],
       "состояниеЧтения":(if $plain == "BLR" then ["PC"]
                           elif $pac and $return then ["X30","SP"] else [] end),
       "состояниеЗаписи":(["PC","BTypeNext"] + (if $plain == "BLR" then ["X30"] else [] end))}
      + (if $pac then
           {"аутентификацияПерехода": {
               "цель":(if $return then "X30" else "Rn" end),
               "модификатор":(if $return then "SP" elif $registerModifier then "Rm" else "ноль" end),
               "ключ":(if $keyBit == "0" then "IA" else "IB" end)},
            "видПерехода":(if $return then "возврат" elif $plain == "BLR" then "вызов" else "безусловный" end)}
           + (if $plain == "BR" then {} else {"условныйЭффект":"GCS"} end)
           + (if $registerModifier then {"поляСтековогоУказателя":["Rm"]} else {} end)
         elif $plain == "RET" then {"полеВозврата":"Rn","условныйЭффект":"GCS"}
         elif $plain == "BLR" then {"полеКосвенногоПерехода":"Rn","видПерехода":"вызов","условныйЭффект":"GCS"}
         else {"полеКосвенногоПерехода":"Rn","видПерехода":"безусловный"} end);

def exceptionReturnEffects($source; $base; $operation; $pattern):
    ($operation == "DRPS") as $debug
    | ($operation == "ERETA") as $pac
    | (if $debug then "dret" else "eret" end) as $family
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_branch_unconditional_" + $family) as $decoder
    | ("execute_aarch64_instrs_branch_unconditional_" + $family) as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | if $debug then
        if $pattern != "11010110101111110000001111100000"
           or ($decode | contains("if not_bool(Halted()) | PSTATE.EL == EL0 then") and
                         contains("throw(Error_Undefined())") and contains($executor + "()") | not)
           or ($execute | contains("DRPSInstruction()") | not)
           or ($base | functionBody("DRPSInstruction") | contains("DebugRestorePSR();") | not)
           or ($base | functionBody("DebugRestorePSR") | contains("let spsr : bits(64) = SPSR_read(64);")
                  and contains("SetPSTATEFromPSR(spsr);")
                  and contains("DLR_EL0 = __UNKNOWN_bits(64);")
                  and contains("DSPSR_EL0 = Mk_DSPSR_EL0_Type(__UNKNOWN_bits(64))")
                  and contains("UpdateEDSCRFields()") | not)
        then error("Не совпадают кодировка или эффекты отладочного восстановления Sail: " + $operation) else . end
        | {"поляЧтения":[],"поляЗаписи":[],"состояниеЧтения":["SPSR"],
           "состояниеЗаписи":["PSTATE","DLR_EL0","DSPSR_EL0","EDSCR"],
           "условиеКонтекста":"остановленная-отладка-вне-EL0"}
      else
        if (if $pac then
              ($pattern | test("^110101101001111100001[01]1111111111$") | not)
              or sailPattern($source; $decoder; "BranchExcSys") != ($pattern[0:21] + "x" + $pattern[22:])
              or ($decode | contains("let pac : bool = A == 0b1;") and
                     contains("let use_key_a : bool = M == 0b0;") and contains("not_bool(HavePACExt())") | not)
              or ($execute | contains("if pac then {") and contains("let modifier : bits(64) = SP_read();")
                  and contains("let auth_then_branch : bool = true;")
                  and test("if use_key_a then \\{\\s*target = AuthIA\\(target, modifier, auth_then_branch\\)\\s*\\} else \\{\\s*target = AuthIB\\(target, modifier, auth_then_branch\\)") | not)
            else $pattern != "11010110100111110000001111100000" end)
           or ($decode | contains("if PSTATE.EL == EL0 then") and contains("throw(Error_Undefined())")
                  and contains($executor + "(pac, use_key_a)") | not)
           or ($execute | contains("AArch64_CheckForERetTrap(pac, use_key_a);")
                  and contains("target : bits(64) = ELR_read__1();")
                  and contains("AArch64_ExceptionReturn(target, SPSR_read(64))") | not)
           or ($base | functionBody("AArch64_ExceptionReturn") | contains("SetPSTATEFromPSR__1(spsr, illegal_psr_state);")
                  and contains("BranchToAddr(new_pc, BranchType_ERET)") | not)
           or ($base | functionBody("BranchToAddr") | contains("_PC = target[63 .. 0]") | not)
        then error("Не совпадают кодировка или эффекты возврата из исключения Sail: " + $operation) else . end
        | {"поляЧтения":[],"поляЗаписи":[],"состояниеЧтения":(["ELR","SPSR"] + (if $pac then ["SP"] else [] end)),
           "состояниеЗаписи":["PC","PSTATE"],"условиеКонтекста":"вне-EL0",
           "возвратИзИсключения": ({"адрес":"ELR","состояние":"SPSR"}
              + (if $pac then {"аутентификация":{"модификатор":"SP","ключ":(if $pattern[21:22]=="0" then "IA" else "IB" end)}} else {} end))}
      end
    | if $pac or ($source | test("(?m)^function clause __DecodeA64_BranchExcSys .*0b" + $pattern
                              + " as __opcode[^\\n]*\\n(?:[^\\n]*\\n){0,6}    " + $decoder + "\\("))
      then . else error("Не найдена точная кодировка возврата в Sail: " + $operation) end;

def pcRelativeAddressEffects($source; $operation; $pattern):
    ($operation == "ADRP") as $page
    | "aarch64_instrs_integer_arithmetic_address_pc_rel" as $family
    | ("decode_" + ($operation | ascii_downcase) + "_" + $family) as $decoder
    | ("execute_" + $family) as $executor
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody($executor)) as $execute
    | ((if $page then "1" else "0" end) + "xx10000" + ("x" * 24)) as $encoding
    | if $pattern != $encoding or sailPattern($source; $decoder; "DataProcImm") != $encoding
         or ($decode | contains("let 'd = UInt(Rd);")
             and contains("let page : bool = op == 0b1;")
             and test("if page then \\{\\s*imm = SignExtend\\(\\(immhi @ immlo\\) @ Zeros\\(12\\), 64\\)\\s*\\} else \\{\\s*imm = SignExtend\\(immhi @ immlo, 64\\)")
             and contains($executor + "(d, imm, page)") | not)
         or ($execute | contains("base : bits(64) = PC_read();")
             and test("if page then \\{\\s*base\\[11 \\.\\. 0\\] = Zeros\\(12\\)")
             and contains("X_set(d, 64) = base + imm") | not)
      then error("Не совпадают кодировка или эффекты PC-относительного адреса Sail: " + $operation) else . end
    | {"поляЧтения":[],"поляЗаписи":["Rd"],"состояниеЧтения":["PC"],"состояниеЗаписи":[],
       "формированиеАдреса":{"поляСмещения":["immhi","immlo"],"битСмещения":21,
                           "сдвиг":(if $page then 12 else 0 end)}};

def variableShiftEffects($source; $base; $operation; $pattern):
    ({LSLV:{bits:"00", shift:"LSL"}, LSRV:{bits:"01", shift:"LSR"},
      ASRV:{bits:"10", shift:"ASR"}, RORV:{bits:"11", shift:"ROR"}}[$operation]) as $mode
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_shift_variable") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_shift_variable")) as $execute
    | ("0011010110xxxxx0010" + $mode.bits + "xxxxxxxxxx") as $encoding
    | if ($pattern | test("^[01]" + $encoding + "$") | not)
         or sailPattern($source; $decoder; "DataProcReg") != ("x" + $encoding)
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("let 'm = UInt(Rm);")
             and contains("if sf == 0b1 then 64 else 32")
             and contains("DecodeShift(op2)")
             and contains("execute_aarch64_instrs_integer_shift_variable(d, datasize, m, n, shift_type)") | not)
         or ($execute | contains("let operand2 : bits('datasize) = X_read(m, datasize);")
             and contains("ShiftReg(n, shift_type, MOD(UInt(operand2), datasize), datasize)")
             and contains("X_set(d, datasize) = result")
             and (test("PSTATE|SP_read|SP_set") | not) | not)
         or ($base | split("function DecodeShift op = {\n") | if length == 2 then .[1] else error("Ожидалось одно определение Sail: DecodeShift") end | split("\n}")[0] |
             test("0b" + $mode.bits + " => \\{\\s*return\\(ShiftType_" + $mode.shift + "\\)") | not)
         or ($base | functionBody("ShiftReg") | contains("result : bits('N) = X_read(reg, N);")
             and test("ShiftType_" + $mode.shift + " => \\{[^}]*result = " + $mode.shift + "\\(result, amount\\)")
             and (test("PSTATE|SP_read|SP_set") | not) | not)
      then error("Не совпадают кодировка или эффекты переменного сдвига Sail: " + $operation) else . end
    | {"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]};

def crcEffects($source; $base; $operation; $pattern):
    (if $operation == "CRC32C" then "1" else "0" end) as $castagnoli
    | ("decode_" + ($operation | ascii_downcase) + "_aarch64_instrs_integer_crc") as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_crc")) as $execute
    | ("0011010110xxxxx010" + $castagnoli) as $prefix
    | ($pattern[20:22]) as $size
    | if ($size | IN("00","01","10","11") | not)
         or $pattern != ((if $size == "11" then "1" else "0" end) + $prefix + $size + "xxxxxxxxxx")
         or sailPattern($source; $decoder; "DataProcReg") != ("x" + $prefix + "xxxxxxxxxxxx")
         or ($decode | contains("if not_bool(HaveCRCExt()) then")
             and contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);") and contains("let 'm = UInt(Rm);")
             and contains("if sf == 0b1 & sz != 0b11 then") and contains("if sf == 0b0 & sz == 0b11 then")
             and contains("let 'size = (8 << UInt(sz));")
             and contains("let crc32c : bool = C == 0b1;")
             and contains("execute_aarch64_instrs_integer_crc(crc32c, d, m, n, size)") | not)
         or ($execute | contains("X_read(n, 32)") and contains("X_read(m, size)")
             and contains("if crc32c then UInt(0x1EDC6F41) else UInt(0x04C11DB7)")
             and contains("BitReverse(acc) @ Zeros(size)")
             and contains("BitReverse(val_name) @ Zeros(32)")
             and contains("X_set(d, 32) = BitReverse(Poly32Mod2(EOR(tempacc, tempval), poly))")
             and (test("PSTATE|SP_read|SP_set") | not) | not)
         or ($base | functionBody("Poly32Mod2")
             | contains("foreach (i from ('N - 1) to 32 by 1 in dec)")
               and contains("EOR(data[i - 1 .. 0], poly @ Zeros(i - 32))")
               and contains("return(data[31 .. 0])") | not)
      then error("Не совпадают кодировка или эффекты CRC Sail: " + $operation) else . end
    | {"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]};

def extractEffects($source; $pattern):
    "decode_extr_aarch64_instrs_integer_ins_ext_extract_immediate" as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_aarch64_instrs_integer_ins_ext_extract_immediate")) as $execute
    | if ($pattern | IN("00010011100xxxxx0xxxxxxxxxxxxxxx","10010011110xxxxxxxxxxxxxxxxxxxxx") | not)
         or sailPattern($source; $decoder; "DataProcImm") != "x00100111x0xxxxxxxxxxxxxxxxxxxxx"
         or ($decode | contains("let 'd = UInt(Rd);") and contains("let 'n = UInt(Rn);")
             and contains("let 'm = UInt(Rm);") and contains("if sf == 0b1 then 64 else 32")
             and contains("if N != sf then {\n        throw(Error_Undefined())")
             and contains("if sf == 0b0 & [imms[5]] == 0b1 then {\n        throw(Error_Undefined())")
             and contains("let 'lsb = UInt(imms);")
             and contains("execute_aarch64_instrs_integer_ins_ext_extract_immediate(d, datasize, lsb, m, n)") | not)
         or ($execute | contains("operand1 : bits('datasize) = X_read(n, datasize);")
             and contains("operand2 : bits('datasize) = X_read(m, datasize);")
             and contains("operand1 @ operand2;")
             and contains("concat[lsb + datasize - 1 .. lsb];")
             and contains("X_set(d, datasize) = result")
             and (test("PSTATE|SP_read|SP_set") | not) | not)
      then error("Не совпадают кодировка или эффекты EXTR Sail") else . end
    | {"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]};

def flagManipulationEffects($source; $base; $operation; $pattern):
    ($operation | ascii_downcase) as $name
    | ("aarch64_instrs_integer_flags_" + $name) as $procedure
    | ("decode_" + $name + "_" + $procedure) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_" + $procedure)) as $execute
    | if ($base | functionBody("HaveFlagManipulateExt")
          | contains("return(IsFeatureImplemented(FEAT_FlagM))") | not)
         or ($decode | contains("let 'n = UInt(Rn);") | not)
         or ($execute | test("X_set|SP_read|SP_set"))
         or (if $operation == "RMIF" then
               $pattern != "10111010000xxxxxx00001xxxxx0xxxx"
               or sailPattern($source; $decoder; "DataProcReg") != $pattern
               or ($decode | contains("if not_bool(HaveFlagManipulateExt()) | sf != 0b1 then")
                   and contains("let 'lsb = UInt(imm6);")
                   and contains("execute_aarch64_instrs_integer_flags_rmif(lsb, mask, n)") | not)
               or ($execute | contains("X_read(n, 64)")
                   and contains("(tmpreg @ tmpreg)[lsb + 3 .. lsb]")
                   and contains("if [mask[3]] == 0b1 then {\n        PSTATE.N = [tmp[3]]")
                   and contains("if [mask[2]] == 0b1 then {\n        PSTATE.Z = [tmp[2]]")
                   and contains("if [mask[1]] == 0b1 then {\n        PSTATE.C = [tmp[1]]")
                   and contains("if [mask[0]] == 0b1 then {\n        PSTATE.V = [tmp[0]]") | not)
             else
               ($pattern | IN("0011101000000000000010xxxxx01101","0011101000000000010010xxxxx01101") | not)
               or sailPattern($source; $decoder; "DataProcReg") != "00111010000000000x0010xxxxx01101"
               or ($decode | contains("if not_bool(HaveFlagManipulateExt()) | sf != 0b0 then")
                   and contains("let 'msb = if sz == 0b1 then 15 else 7;")
                   and contains("execute_aarch64_instrs_integer_flags_setf(msb, n)") | not)
               or ($execute | contains("X_read(n, 32)")
                   and contains("PSTATE.N = [tmpreg[msb]];")
                   and contains("PSTATE.Z = if tmpreg[msb .. 0] == Zeros(msb + 1) then 0b1 else 0b0;")
                   and contains("PSTATE.V = EOR([tmpreg[msb + 1]], [tmpreg[msb]])")
                   and (contains("PSTATE.C") | not) | not)
             end)
      then error("Не совпадают кодировка или эффекты Sail: " + $operation) else . end
    | {"поляЧтения":["Rn"],"поляЗаписи":[],"состояниеЧтения":["NZCV"],"состояниеЗаписи":["NZCV"]};

def pointerAuthenticationEffects($source; $base; $operation; $pattern):
    ($operation == "XPAC") as $strip
    | ($operation == "PACGA") as $generic
    | ($operation | startswith("AUT")) as $authenticate
    | (if $generic then "Rm" else "Rn" end) as $modifier
    | (if $strip or $generic then false else $pattern[18:19] == "1" end) as $zero
    | ($operation | ascii_downcase) as $name
    | (if $generic then "dp_2src" else "dp_1src" end) as $family
    | ("aarch64_instrs_integer_pac_" + (if $strip then "strip" else $name end) + "_" + $family) as $procedure
    | ("decode_" + $name + "_" + $procedure) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_" + $procedure)) as $execute
    | ($operation[-2:]) as $key
    | ("AP" + $key) as $keyRegister
    | (if $strip then "Strip" elif $authenticate then "Auth" + $key else "AddPAC" + $key end) as $helper
    | ($base | functionBody($helper)) as $body
    | (if $authenticate then ", auth_then_branch" else "" end) as $authArgument
    | sailPattern($source; $decoder; "DataProcReg") as $rawPattern
    | if ($base | functionBody("HavePACExt") | contains("return(IsFeatureImplemented(FEAT_PAuth))") | not)
         or ($decode | contains("let 'd = UInt(Rd);") and contains("if not_bool(HavePACExt()) then") | not)
         or ($body | contains("PSTATE.EL") | not)
         or (if $strip then
               ($pattern | IN("110110101100000101000011111xxxxx","110110101100000101000111111xxxxx") | not)
               or $rawPattern != "110110101100000101000x11111xxxxx"
               or ($decode | contains("let data : bool = D == 0b1;") and contains("if n != 31 then")
                   and contains("execute_aarch64_instrs_integer_pac_strip_dp_1src(d, data)") | not)
               or ($execute | contains("X_set(d, 64) = Strip(X_read(d, 64), data)") | not)
             elif $generic then
               $pattern != "10011010110xxxxx001100xxxxxxxxxx" or $rawPattern != $pattern
               or ($decode | contains("let 'm = UInt(Rm);") and contains("let 'n = UInt(Rn);")
                   and contains("if m == 31 then {\n        source_is_sp = true")
                   and contains("execute_aarch64_instrs_integer_pac_pacga_dp_2src(d, m, n, source_is_sp)") | not)
               or ($execute | contains("X_set(d, 64) = AddPACGA(X_read(n, 64), SP_read())")
                   and contains("X_set(d, 64) = AddPACGA(X_read(n, 64), X_read(m, 64))") | not)
             else
               ({PACIA:"000",PACIB:"001",PACDA:"010",PACDB:"011",AUTIA:"100",AUTIB:"101",AUTDA:"110",AUTDB:"111"}[$operation]) as $opcode
               | ("110110101100000100" + (if $zero then "1" else "0" end) + $opcode
                 + (if $zero then "11111xxxxx" else "xxxxxxxxxx" end)) != $pattern
               or $rawPattern != ("110110101100000100x" + $opcode + "xxxxxxxxxx")
               or ($decode | contains("let 'n = UInt(Rn);")
                   and contains("if Z == 0b0 then {\n        if n == 31 then {\n            source_is_sp = true")
                   and contains("if n != 31 then {\n            throw(Error_Undefined())")
                   and contains("execute_" + $procedure + "(d, n, source_is_sp)") | not)
               or ($execute | contains("X_set(d, 64) = " + $helper + "(X_read(d, 64), SP_read()" + $authArgument + ")")
                   and contains("X_set(d, 64) = " + $helper + "(X_read(d, 64), X_read(n, 64)" + $authArgument + ")")
                   and (if $authenticate then contains("let auth_then_branch : bool = false;") else true end) | not)
             end)
         or ($strip | not) and ($body | contains($keyRegister + "KeyHi_EL1[63 .. 0] @ " + $keyRegister + "KeyLo_EL1[63 .. 0]") | not)
      then error("Не совпадают кодировка или эффекты PAuth Sail: " + $operation) else . end
    | {"поляЧтения": (if $strip or $zero then ["Rd"] elif $generic then ["Rn","Rm"] else ["Rd","Rn"] end),
       "поляЗаписи":["Rd"],
       "состояниеЧтения": (["PSTATE"] + (if $strip then [] else
          [$keyRegister + "KeyHi_EL1", $keyRegister + "KeyLo_EL1"] end)),
       "состояниеЗаписи":[]}
      + (if $strip or $zero then {} else {"поляСтековогоУказателя":[$modifier]} end);

def orderedMemoryEffects($source; $base; $operation; $pattern):
    ($operation | startswith("LD")) as $load
    | ($operation | test("^(LDLAR|STLLR)")) as $limited
    | "aarch64_instrs_memory_ordered" as $family
    | ("decode_" + ($operation | ascii_downcase) + "_" + $family) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_" + $family)) as $execute
    | (if $limited then "CreateAccDescLOR" else "CreateAccDescAcqRel" end) as $descriptor
    | ($base | functionBody($descriptor)) as $access
    | ($pattern[0:2]) as $size
    | (if $operation | endswith("B") then "00"
       elif $operation | endswith("H") then "01"
       else "1x" end) as $rawSize
    | ("0010001" + (if $load then "1" else "0" end) + "011111"
       + (if $limited then "0" else "1" end) + "11111xxxxxxxxxx") as $body
    | if ($size | test("^" + $rawSize + "$" | gsub("x"; "[01]")) | not)
         or $pattern != ($size + $body)
         or sailPattern($source; $decoder; "LoadStore") != ($rawSize + $body)
         or ($decode | contains("let 'n = UInt(Rn);") and contains("let 't = UInt(Rt);")
             and contains("let wback : bool = false;") and contains("let 'offset = 0;")
             and contains("let rt_unknown : bool = false;")
             and contains("let limitedordered : bool = o0 == 0b0;")
             and contains("let memop : MemOp = if L == 0b1 then MemOp_LOAD else MemOp_STORE;")
             and contains("let 'elsize = (8 << UInt(size));")
             and contains("let 'regsize = if elsize == 64 then 64 else 32;")
             and contains("let 'datasize = elsize;")
             and contains("execute_" + $family + "(datasize, limitedordered, memop, n, offset, regsize, rt_unknown, t, tagchecked, wback)") | not)
         or ($execute | contains("DIV(datasize, 8)")
             and contains("if limitedordered then {\n        accdesc = CreateAccDescLOR(memop, tagchecked)\n    } else {\n        accdesc = CreateAccDescAcqRel(memop, tagchecked)")
             and contains("if n == 31 then {\n        CheckSPAlignment();\n        address = SP_read()\n    } else {\n        address = X_read(n, 64)")
             and contains("data = X_read(t, datasize)") and contains("Mem_set(address, dbytes, accdesc) = data;")
             and contains("let data : bits('datasize) = Mem_read(address, dbytes, accdesc);")
             and contains("X_set(t, regsize) = ZeroExtend(data, regsize)") | not)
         or ($access | contains("accdesc.acqsc = memop == MemOp_LOAD;")
             and contains("accdesc.relsc = memop == MemOp_STORE;")
             and contains("accdesc.read = memop == MemOp_LOAD;")
             and contains("accdesc.write = memop == MemOp_STORE;")
             and (contains("accdesc.limitedordered = true;") == $limited) | not)
      then error("Не совпадают кодировка или упорядочение памяти Sail: " + $operation) else . end
    | {"поляЧтения": (if $load then ["Rn"] else ["Rn","Rt"] end),
       "поляЗаписи": (if $load then ["Rt"] else [] end),
       "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
       "эффектПамяти":{"направление":(if $load then "чтение" else "запись" end),
                       "байтов":({"00":1,"01":2,"10":4,"11":8}[$size]),
                       "упорядочение":{"вид":(if $load then "acquire" else "release" end),
                                       "ограниченное":$limited}}};

def checkedCompareSwapPrimitive($base):
    ($base | functionBody("CreateAccDescAtomicOp")) as $access
    | ($base | functionBody("MemAtomic")) as $memory
    | ($access | contains("accdesc.acqsc = acquire;") and contains("accdesc.relsc = release;")
             and contains("accdesc.atomicop = true;") and contains("accdesc.modop = modop;")
             and contains("accdesc.read = true;") and contains("accdesc.write = true;"))
      and ($memory | contains("MemAtomicOp_CAS => {\n          newvalue = operand;\n          cmpfail = cmpoperand != oldvalue")
             and test("if not_bool\\(cmpfail\\) then \\{[^}]*}[^}]*PhysMemWrite\\(memaddrdesc, bytes, accdesc, None\\(\\), newvalue\\)")
             and contains("return(oldvalue)"));

def compareSwapEffects($source; $base; $operation; $pattern):
    "aarch64_instrs_memory_atomicops_cas_single" as $family
    | ("decode_" + ($operation | ascii_downcase) + "_" + $family) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_" + $family)) as $execute
    | ($pattern[0:2]) as $size
    | ({"CASB":"00","CASH":"01","CAS":"1x"}[$operation]) as $rawSize
    | ($pattern[9:10]) as $acquire
    | ($pattern[16:17]) as $release
    | if ($size | test("^" + ($rawSize | gsub("x"; "[01]")) + "$") | not)
         or ($acquire | IN("0","1") | not) or ($release | IN("0","1") | not)
         or $pattern != ($size + "0010001" + $acquire + "1xxxxx" + $release + "11111xxxxxxxxxx")
         or sailPattern($source; $decoder; "LoadStore") != ($rawSize + "0010001x1xxxxxx11111xxxxxxxxxx")
         or ($base | functionBody("HaveAtomicExt") | contains("return(IsFeatureImplemented(FEAT_LSE))") | not)
         or ($decode | contains("if not_bool(HaveAtomicExt()) then")
             and contains("let 'n = UInt(Rn);") and contains("let 's = UInt(Rs);") and contains("let 't = UInt(Rt);")
             and contains("let 'datasize = (8 << UInt(size));")
             and contains("let 'regsize = if datasize == 64 then 64 else 32;")
             and contains("let acquire : bool = L == 0b1;") and contains("let release : bool = o0 == 0b1;")
             and contains("execute_" + $family + "(acquire, datasize, n, regsize, release, s, t, tagchecked)") | not)
         or ($execute | contains("CreateAccDescAtomicOp(MemAtomicOp_CAS, acquire, release, tagchecked)")
             and contains("comparevalue : bits('datasize) = X_read(s, datasize);")
             and contains("newvalue : bits('datasize) = X_read(t, datasize);")
             and contains("if n == 31 then {\n        CheckSPAlignment();\n        address = SP_read()\n    } else {\n        address = X_read(n, 64)")
             and contains("let data : bits('datasize) = MemAtomic(address, comparevalue, newvalue, accdesc);")
             and contains("X_set(s, regsize) = ZeroExtend(data, regsize)") | not)
         or (checkedCompareSwapPrimitive($base) | not)
      then error("Не совпадают кодировка или эффекты CAS Sail: " + $operation) else . end
    | {"поляЧтения":["Rn","Rs","Rt"],"поляЗаписи":["Rs"],"поляСтековогоУказателя":["Rn"],
       "состояниеЧтения":[],"состояниеЗаписи":[],
       "эффектПамяти":{"направление":"чтение-и-запись","байтов":({"00":1,"01":2,"10":4,"11":8}[$size]),
                       "сравнениеИЗамена":{"acquireПриRsНеZR":($acquire == "1"),"releaseПриЗаписи":($release == "1")}}};

def compareSwapPairEffects($source; $base; $pattern):
    "aarch64_instrs_memory_atomicops_cas_pair" as $family
    | ("decode_casp_" + $family) as $decoder
    | ($source | functionBody($decoder)) as $decode
    | ($source | functionBody("execute_" + $family)) as $execute
    | ($pattern[1:2]) as $size
    | ($pattern[9:10]) as $acquire
    | ($pattern[16:17]) as $release
    | if ($size | IN("0","1") | not) or ($acquire | IN("0","1") | not) or ($release | IN("0","1") | not)
         or $pattern != ("0" + $size + "0010000" + $acquire + "1xxxxx" + $release + "11111xxxxxxxxxx")
         or sailPattern($source; $decoder; "LoadStore") != "0x0010000x1xxxxxx11111xxxxxxxxxx"
         or ($base | functionBody("HaveAtomicExt") | contains("return(IsFeatureImplemented(FEAT_LSE))") | not)
         or ($decode | contains("if not_bool(HaveAtomicExt()) then")
             and contains("if [Rs[0]] == 0b1 then {\n        throw(Error_Undefined())")
             and contains("if [Rt[0]] == 0b1 then {\n        throw(Error_Undefined())")
             and contains("let 'n = UInt(Rn);") and contains("let 's = UInt(Rs);") and contains("let 't = UInt(Rt);")
             and contains("let 'datasize = (32 << UInt(sz));")
             and contains("let acquire : bool = L == 0b1;") and contains("let release : bool = o0 == 0b1;")
             and contains("execute_" + $family + "(acquire, datasize, n, release, s, t, tagchecked)") | not)
         or ($execute | contains("s1 : bits('datasize) = X_read(s, datasize);")
             and contains("s2 : bits('datasize) = X_read(s + 1, datasize);")
             and contains("t1 : bits('datasize) = X_read(t, datasize);")
             and contains("t2 : bits('datasize) = X_read(t + 1, datasize);")
             and contains("CreateAccDescAtomicOp(MemAtomicOp_CAS, acquire, release, tagchecked)")
             and contains("comparevalue : bits(2 * 'datasize) = if BigEndian(accdesc.acctype) then\n      s1 @ s2\n    else\n      s2 @ s1;")
             and contains("newvalue : bits(2 * 'datasize) = if BigEndian(accdesc.acctype) then\n      t1 @ t2\n    else\n      t2 @ t1;")
             and contains("if n == 31 then {\n        CheckSPAlignment();\n        address = SP_read()\n    } else {\n        address = X_read(n, 64)")
             and contains("let data : bits(2 * 'datasize) = MemAtomic(address, comparevalue, newvalue, accdesc);")
             and contains("if BigEndian(accdesc.acctype) then {\n        X_set(s, datasize) = data[2 * datasize - 1 .. datasize];\n        X_set(s + 1, datasize) = data[datasize - 1 .. 0]\n    } else {\n        X_set(s, datasize) = data[datasize - 1 .. 0];\n        X_set(s + 1, datasize) = data[2 * datasize - 1 .. datasize]") | not)
         or (checkedCompareSwapPrimitive($base) | not)
      then error("Не совпадают кодировка или эффекты CASP Sail") else . end
    | {"поляЧтения":["Rn","Rs","Rt"],"поляЗаписи":["Rs"],"поляСтековогоУказателя":["Rn"],
       "состояниеЧтения":[],"состояниеЗаписи":[],
       "эффектПамяти":{"направление":"чтение-и-запись","байтов":(if $size == "0" then 8 else 16 end),
                       "сравнениеИЗамена":{"acquireПриRsНеZR":($acquire == "1"),"releaseПриЗаписи":($release == "1"),
                                           "парныеПоля":["Rs","Rt"]}}};
