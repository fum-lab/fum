include "тела-sail";

def scalarFPControlResources($source; $base):
    ($source | functionBody("execute_aarch64_instrs_float_arithmetic_mul_add_sub")) as $fused
    | ($source | functionBody("execute_aarch64_instrs_float_compare_uncond")) as $compare
    | ($source | functionBody("execute_aarch64_instrs_float_compare_cond")) as $conditional
    | ($source | functionBody("execute_aarch64_instrs_float_move_fp_select")) as $select
    | if ($fused | contains("V_read(a, esize)") and contains("V_read(n, esize)") and contains("V_read(m, esize)")
         and contains("if merge then V_read(a, 128)") and contains("FPCR_read()")
         and contains("FPMulAdd(operanda, operand1, operand2, fpcr)") and contains("V_set(d, 128)"))
       and ($compare | contains("V_read(n, datasize)") and contains("if cmp_with_zero then FPZero")
         and contains("V_read(m, datasize)") and contains("(PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) = FPCompare")
         and contains("FPCR_read()"))
       and ($conditional | contains("flags : bits(4) = flags__arg") and contains("if ConditionHolds(condition)")
         and contains("V_read(n, datasize)") and contains("V_read(m, datasize)") and contains("FPCR_read()")
         and contains("(PSTATE.N @ PSTATE.Z @ PSTATE.C @ PSTATE.V) = flags"))
       and ($select | contains("if ConditionHolds(condition)") and contains("V_read(n, datasize)")
         and contains("V_read(m, datasize)") and contains("V_set(d, datasize)"))
       and ($base | functionBody("FPCompare") | contains("FPProcessException(FPExc_InvalidOp, fpcr)"))
       and ($base | functionBody("FPProcessException") | contains("FPSR.bits[cumul] = Bit(0b1)"))
      then . else error("Не совпадают эффекты слитых или условных вещественных форм Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:2]==["A64","simd_dp"] and (."путь"[2]|IN("floatdp3","floatcmp","floatccmp","floatsel")))
      | ."путь"[2] as $family
      | ."путь"[-1] as $name
      | {"формы":[$name],
         "поляЧтения":(if $family=="floatdp3" then ["Rn","Rm","Ra"]
                       elif ($name|test("Z_floatcmp$")) then ["Rn"] else ["Rn","Rm"] end),
         "поляЗаписи":(if $family|IN("floatdp3","floatsel") then ["Rd"] else [] end),
         "состояниеЧтения":(if $family=="floatsel" then ["NZCV"]
                           elif $family=="floatccmp" then ["NZCV","FPCR"] else ["FPCR"] end),
         "состояниеЗаписи":(if $family=="floatsel" then []
                            elif $family=="floatdp3" then ["FPSR"]
                            else ["NZCV","FPSR"] end)}]
    | if length==33 then . else error("Неполный набор слитых и условных вещественных форм") end;
