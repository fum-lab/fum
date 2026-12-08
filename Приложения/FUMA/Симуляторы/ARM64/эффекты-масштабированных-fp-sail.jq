include "тела-sail";

def scalarScaledFPResources($source; $base):
    "aarch64_instrs_float_convert_fix" as $family
    | ($source | functionBody("execute_"+$family)) as $execute
    | {"H":"11","S":"00","D":"01"} as $types
    | {"SCVTF":"010","UCVTF":"011","FCVTZS":"000","FCVTZU":"001"} as $opcodes
    | if ($execute | contains("FPCR_read()") and contains("V_read(n, fsize)")
           and contains("FPToFixed(fltval, fracbits, is_unsigned, fpcr, rounding, intsize)")
           and contains("X_set(d, intsize) = intval") and contains("X_read(n, intsize)")
           and contains("if merge then V_read(d, fsize)") and contains("V_set(d, fsize)")
           and contains("FixedToFP(intval, fracbits, is_unsigned, fpcr, rounding, fltsize)"))
         and ($base|functionBody("FixedToFP")|contains("Real(int_operand) / 2.0 ^ fbits"))
         and ($base|functionBody("FPToFixed")|contains("value_name * 2.0 ^ fbits")
             and contains("FPExc_InvalidOp") and contains("FPExc_Inexact"))
      then . else error("Не совпадают эффекты масштабированных вещественных преобразований Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","float2fix"])
      | (."путь"[-1]|capture("^(?<name>SCVTF|UCVTF|FCVTZS|FCVTZU)_(?<sizes>[HSD](32|64)|(32|64)[HSD])_float2fix$")) as $form
      | ($form.name|IN("SCVTF","UCVTF")) as $toFP
      | (if $toFP then $form.sizes[0:1] else $form.sizes[-1:] end) as $kind
      | ($source|functionBody("decode_"+($form.name|ascii_downcase)+"_float_fix_"+$family)) as $decode
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if ($decode|contains("64 - UInt(scale)") and contains("sf == 0b0 & [scale[5]] == 0b0")
                and contains("HaveFP16Ext()") and contains("rounding = FPRounding_ZERO")
                and contains("rounding = FPRoundingMode(FPCR_read())"))
           and $bits.scale."ширина"==6 and $bits.scale."смещение"==10
           and $bits.ftype."шаблон"==$types[$kind]
           and $bits.sf."шаблон"==(if $form.sizes|contains("64") then "1" else "0" end)
           and $bits.opcode."шаблон"==$opcodes[$form.name]
           and $bits.rmode."шаблон"==(if $toFP then "00" else "11" end)
        then . else error("Не совпадает масштабированная форма Sail: "+."путь"[-1]) end
      | {"формы":[."путь"[-1]],"поляЧтения":(if $toFP then ["Rn","Rd"] else ["Rn"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":["FPCR"],"состояниеЗаписи":["FPSR"]}]
    | if length==24 then . else error("Неполный набор масштабированных вещественных форм") end;
