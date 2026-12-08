include "тела-sail";

def vectorFPReduceResources($source; $base):
    "aarch64_instrs_vector_reduce_fp" as $prefix
    | ($base | functionBody("Reduce__1")) as $reduce
    | ($base | functionBody("FPProcessException")) as $exception
    | if ($reduce | contains("FPMinNum(lo, hi, FPCR_read())") and contains("FPMaxNum(lo, hi, FPCR_read())")
                     and contains("FPMin__1(lo, hi, FPCR_read(), altfp)") and contains("FPMax__1(lo, hi, FPCR_read(), altfp)"))
          and ($exception | contains("FPSR.bits[cumul] = Bit(0b1)") and contains("FPExc_InvalidOp => {\n          cumul = 0")
                           and contains("FPExc_InputDenorm => {\n          cumul = 7"))
          and ($base | functionBody("FPProcessNaN__1") | contains("FPProcessException(FPExc_InvalidOp, fpcr)"))
          and ($base | functionBody("FPProcessDenorms") | contains("FPProcessException(FPExc_InputDenorm, fpcr)"))
      then . else error("Не совпадают эффекты FPCR и FPSR вещественных SIMD-свёрток Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdall"] and
          (."путь"[-1]|test("^F(MIN|MAX)(NM)?V_asimdall_only_(H|SD)$")))
      | (."путь"[-1]|split("_")[0]) as $name
      | (."путь"[-1]|endswith("_H")) as $half
      | ($name|contains("NM")) as $numeric
      | ($name|startswith("FMIN")) as $min
      | (if $numeric then "_maxnm_simd" else "_max_simd" end) as $family
      | ($prefix + "16" + $family) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" +
          $prefix + (if $half then "16" else "" end) + $family)) as $decode
      | if ($decode | contains("if Q == 0b1 then 128 else 64") and contains("execute_" + $execution + "(")
             and contains(if $half then "HaveFP16Ext()" else "(sz @ Q) != 0b01" end)
             and contains("if o1 == 0b1 then ReduceOp_FMIN"+(if $numeric then "NUM" else "" end)+
                          " else ReduceOp_FMAX"+(if $numeric then "NUM" else "" end)))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains(if $numeric then "V_set(d, esize) = Reduce__1(op, operand, esize, altfp)"
                          else "V_set(d, esize) = Reduce(op, operand, esize)" end))
          and ([."поляКодировки"[] | select(."имя"=="o1") | ."шаблон"]==[if $min then "1" else "0" end])
        then . else error("Не совпадают эффекты вещественной SIMD-свёртки Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn"],"поляЗаписи":["Rd"],
         "состояниеЧтения":["FPCR"],"состояниеЗаписи":(if $half then ["FPSR.IOC"] else ["FPSR.IOC","FPSR.IDC"] end)}]
    | if length==8 then . else error("Неполный набор вещественных SIMD-свёрток") end;
