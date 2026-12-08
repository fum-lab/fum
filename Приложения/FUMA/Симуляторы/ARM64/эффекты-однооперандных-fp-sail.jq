include "тела-sail";

def scalarFPUnaryResources($source; $base):
    "aarch64_instrs_float_" as $prefix
    | {"arithmetic_unary":["FPAbs(operand)","FPNeg(operand)","FPSqrt(operand, fpcr)","fpop != FPUnaryOp_MOV & IsMerging(fpcr)"],
       "convert_fp":["FPConvert__1(operand, fpcr, dstsize)","IsMerging(fpcr)"],
       "arithmetic_round_frint":["FPRoundInt(operand, fpcr, rounding, exact)","IsMerging(fpcr)"],
       "arithmetic_round_frint_32_64":["FPRoundIntN(operand, fpcr, rounding, intsize)","IsMerging(fpcr)"]} as $bodies
    | if all($bodies | to_entries[]; . as $family
          | ($source | functionBody("execute_"+$prefix+$family.key)) as $body
          | all($family.value[]; . as $part | $body | contains($part))
            and ($body|contains("FPCR_read()") and contains("if merge then V_read(d, 128)") and contains("V_set(d, 128)")))
         and ($base|functionBody("FPRoundIntN")|contains("FPProcessException(FPExc_InvalidOp, fpcr)"))
         and ($base|functionBody("FPRoundInt")|contains("FPProcessException(FPExc_Inexact, fpcr)"))
         and ($base|functionBody("FPSqrt")|contains("FPProcessException(FPExc_InvalidOp, fpcr)"))
      then . else error("Не совпадают эффекты однооперандных вещественных форм Sail") end
    | {"FMOV":["opc","00"],"FABS":["opc","01"],"FNEG":["opc","10"],"FSQRT":["opc","11"],
       "FRINTN":["rmode","000"],"FRINTP":["rmode","001"],"FRINTM":["rmode","010"],"FRINTZ":["rmode","011"],
       "FRINTA":["rmode","100"],"FRINTX":["rmode","110"],"FRINTI":["rmode","111"],
       "FRINT32Z":["op","00"],"FRINT32X":["op","01"],"FRINT64Z":["op","10"],"FRINT64X":["op","11"]} as $selectors
    | {"H":"11","S":"00","D":"01"} as $types
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","floatdp1"] and (."путь"[-1]|startswith("BFCVT_")|not))
      | (."путь"[-1]|capture("^(?<name>[A-Z0-9]+)_(?<sizes>[HSD]{1,2})_floatdp1$")) as $form
      | ($form.name=="FMOV") as $move
      | (if $form.name=="FCVT" then ["opc",$types[$form.sizes[0:1]]] else $selectors[$form.name] end) as [$selector,$pattern]
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if $pattern==null or $bits[$selector]."шаблон"!=$pattern
           or $bits.ftype."шаблон"!=$types[$form.sizes[-1:]]
        then error("Не совпадает однооперандная форма FP: "+."путь"[-1]) else . end
      | {"формы":[."путь"[-1]],"поляЧтения":(if $move then ["Rn"] else ["Rn","Rd"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $move then [] else ["FPCR"] end),
         "состояниеЗаписи":(if $form.name|IN("FMOV","FABS","FNEG") then [] else ["FPSR"] end)}]
    | if length==47 then . else error("Неполный набор однооперандных вещественных форм") end;
