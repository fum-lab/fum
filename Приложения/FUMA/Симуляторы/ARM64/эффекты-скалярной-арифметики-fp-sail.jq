include "тела-sail";

def scalarFPBinaryResources($source; $base):
    "aarch64_instrs_float_arithmetic_" as $prefix
    | {"FADD":"add_sub","FSUB":"add_sub","FDIV":"div","FMUL":"mul_product","FNMUL":"mul_product",
       "FMAX":"max_min","FMIN":"max_min","FMAXNM":"max_min","FMINNM":"max_min"} as $families
    | {"H":"11","S":"00","D":"01"} as $types
    | {"FADD":"0","FSUB":"1","FMUL":"0","FNMUL":"1","FMAX":"00","FMIN":"01","FMAXNM":"10","FMINNM":"11"} as $operations
    | if ($base | functionBody("FPProcessException") | contains("FPSR.bits[cumul] = Bit(0b1)"))
         and ($base | functionBody("FPDiv") | contains("FPProcessException(FPExc_DivideByZero, fpcr)"))
         and ($base | functionBody("FPRoundBase__1") | contains("FPExc_Overflow") and contains("FPExc_Underflow") and contains("FPExc_Inexact"))
      then . else error("Не совпадают эффекты исключений вещественной арифметики Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","floatdp2"])
      | (."путь"[-1]|split("_")) as [$name,$kind]
      | select($families[$name] != null and $types[$kind] != null)
      | ($prefix+$families[$name]) as $function
      | ($source | functionBody("execute_"+$function)) as $execute
      | ($source | functionBody("decode_"+($name|ascii_downcase)+"_float_"+$function)) as $decode
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if ($execute | contains("CheckFPEnabled64();") and contains("V_read(n, esize)")
            and contains("V_read(m, esize)") and contains("FPCR_read()")
            and contains("if merge then V_read(n, 128) else Zeros(128)")
            and contains("V_set(d, 128) = result"))
         and ($decode | contains("HaveFP16Ext()") and contains("0b10 => {\n          throw(Error_Undefined())")
              and contains("execute_"+$function+"(d, esize, m, n"))
         and $bits.ftype."шаблон" == $types[$kind]
         and $bits.op."шаблон" == $operations[$name]
        then . else error("Не совпадают эффекты скалярной вещественной формы Sail: " + ."путь"[-1]) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],
         "состояниеЧтения":["FPCR"],"состояниеЗаписи":["FPSR"]}]
    | if length==27 then . else error("Неполный набор скалярной вещественной арифметики") end;
