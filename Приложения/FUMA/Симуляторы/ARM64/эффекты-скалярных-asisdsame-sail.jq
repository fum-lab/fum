include "тела-sail";

def scalarSameResources($source):
    . as $catalog
    | [
      [["uniform_add_saturating_sisd","uniform_add_saturating_sisd"],["SQADD","UQADD"]],
      [["uniform_sub_saturating_sisd","uniform_sub_saturating_sisd"],["SQSUB","UQSUB"]],
      [["uniform_cmp_int_sisd","uniform_cmp_int_sisd"],["CMGT","CMGE","CMHI","CMHS"]],
      [["uniform_shift_sisd","uniform_shift_sisd"],["SSHL","SQSHL","SRSHL","SQRSHL","USHL","UQSHL","URSHL","UQRSHL"]],
      [["uniform_add_wrapping_single_sisd","uniform_add_wrapping_single_sisd"],["ADD","SUB"]],
      [["uniform_cmp_bitwise_sisd","uniform_cmp_bitwise_sisd"],["CMTST","CMEQ"]],
      [["uniform_mul_int_doubling_sisd","uniform_mul_int_doubling_sisd"],["SQDMULH","SQRDMULH"]],
      [["uniform_mul_fp_extended_sisd","uniform_mul_fp16_extended_sisd"],["FMULX"]],
      [["uniform_cmp_fp_sisd","uniform_cmp_fp16_sisd"],["FCMEQ","FCMGE","FACGE","FCMGT","FACGT"]],
      [["uniform_recps_sisd","uniform_recps_fp16_sisd"],["FRECPS"]],
      [["uniform_rsqrts_sisd","uniform_rsqrts_fp16_sisd"],["FRSQRTS"]],
      [["uniform_sub_fp_sisd","uniform_sub_fp16_sisd"],["FABD"]]
      ] | INDEX(.[] | .[0] as $route | .[1][] | [.,$route]; .[0]) as $routeByName
    | ($source | [scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")]) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asisdsame"])
      | ."путь"[-1] as $name
      | $routeByName[($name|split("_")[0])][1] as $route
      | select($route!=null)
      | "aarch64_instrs_vector_arithmetic_binary_" as $prefix
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$route[0]) as $decoder
      | ("execute_"+$prefix+$route[1]) as $executor
      | ($source | functionBody($decoder)) as $decode
      | ($source | functionBody($executor)) as $body
      | ([$clauses[] | select(.[1]|contains($decoder+"(")) | .[0] | split(", ")
           | map({"bitzero":"0","bitone":"1","_":"x"}[.]) | join("")]) as $sailMasks
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | if ($decode|contains($executor+"(")) and
           ($body|contains("V_read(n,") and contains("V_read(m,") and contains("V_set(d,"))
           and ($sailMasks|length)==1
           and ($sailMasks[0]==$mask
             or ((($decode|contains("if size != 0b11 then")) or
                 (($decode|contains("if S == 0b0 & size != 0b11 then")) and
                  any(."поляКодировки"[]; ."имя"=="S" and ."шаблон"=="0"))) and $sailMasks[0][8:10]=="xx"
                 and ($sailMasks[0][:8]+"11"+$sailMasks[0][10:])==$mask)
)
        then . else error("Не совпадают эффекты или маска скалярной формы Sail: "+$name) end
      | ($body|contains("FPCR_read()")) as $fp
      | (any(."поляКодировки"[]; ."имя"=="S" and ."шаблон"=="0") and
         ($decode|contains("let saturating : bool = S == 0b1"))) as $nonSaturating
      | (($body|contains("FPSR[QC] = 0b1")) and ($nonSaturating|not)) as $qc
      | if ($body|contains("V_read(d,")) then error("Неожиданное чтение Rd: "+$name) else . end
      | {"формы":[$name],"поляЧтения":["Rn","Rm"],
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $fp then ["FPCR"] else [] end),
         "состояниеЗаписи":(if $qc then ["FPSR.QC"] elif $fp then ["FPSR"] else [] end)}]
    | if length==31 then . else error("Неполный набор форм asisdsame") end;
