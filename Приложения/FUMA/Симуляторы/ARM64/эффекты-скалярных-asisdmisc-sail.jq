include "тела-sail";

def scalarMiscResources($source):
    . as $catalog
    | [
      [["add_saturating_sisd","add_saturating_sisd"],["SUQADD","USQADD"]],
      [["diff_neg_sat_sisd","diff_neg_sat_sisd"],["SQABS","SQNEG"]],
      [["cmp_int_bulk_sisd","cmp_int_bulk_sisd"],["CMGT","CMEQ","CMGE","CMLE"]],
      [["cmp_int_lessthan_sisd","cmp_int_lessthan_sisd"],["CMLT"]],
      [["diff_neg_int_sisd","diff_neg_int_sisd"],["ABS","NEG"]],
      [["extract_sat_sisd","extract_sat_sisd"],["SQXTN","UQXTN"]],
      [["float_conv_float_bulk_sisd","fp16_conv_float_bulk_sisd"],["FCVTNS","FCVTMS","FCVTPS","FCVTZS","FCVTNU","FCVTMU","FCVTPU","FCVTZU"]],
      [["float_conv_float_tieaway_sisd","fp16_conv_float_tieaway_sisd"],["FCVTAS","FCVTAU"]],
      [["float_conv_int_sisd","fp16_conv_int_sisd"],["SCVTF","UCVTF"]],
      [["cmp_float_bulk_sisd","cmp_fp16_bulk_sisd"],["FCMGT","FCMEQ","FCMGE","FCMLE"]],
      [["cmp_float_lessthan_sisd","cmp_fp16_lessthan_sisd"],["FCMLT"]],
      [["special_recip_float_sisd","special_recip_fp16_sisd"],["FRECPE"]],
      [["special_frecpx","special_frecpx_fp16"],["FRECPX"]],
      [["extract_sqxtun_sisd","extract_sqxtun_sisd"],["SQXTUN"]],
      [["float_xtn_sisd","float_xtn_sisd"],["FCVTXN"]],
      [["special_sqrt_est_float_sisd","special_sqrt_est_fp16_sisd"],["FRSQRTE"]]
      ] | INDEX(.[] | .[0] as $route | .[1][] | [.,$route]; .[0]) as $routeByName
    | ($source | [scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")]) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asisdmisc"])
      | ."путь"[-1] as $name
      | $routeByName[($name|split("_")[0])][1] as $route
      | select($route!=null)
      | "aarch64_instrs_vector_arithmetic_unary_" as $prefix
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$route[0]) as $decoder
      | ("execute_"+$prefix+$route[1]) as $executor
      | ($source | functionBody($decoder)) as $decode
      | ($source | functionBody($executor)) as $body
      | ([$clauses[] | select(.[1]|contains($decoder+"(")) | .[0] | split(", ")
           | map({"bitzero":"0","bitone":"1","_":"x"}[.]) | join("")]) as $sailMasks
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | if ($decode|contains($executor+"(")) and
           ($body|contains("V_read(n,") and test("V(part)?_set\\(d,"))
           and ($sailMasks|length)==1
           and ($sailMasks[0]==$mask
             or (($decode|contains("if size != 0b11 then")) and $sailMasks[0][8:10]=="xx"
                 and ($sailMasks[0][:8]+"11"+$sailMasks[0][10:])==$mask)
             or (($decode|contains("if sz == 0b0 then")) and $sailMasks[0][9:10]=="x"
                 and ($sailMasks[0][:9]+"1"+$sailMasks[0][10:])==$mask))
        then . else error("Не совпадают эффекты или маска скалярной формы Sail: "+$name) end
      | ($body|contains("FPCR_read()")) as $fp
      | ($body|contains("FPSR[QC] = 0b1")) as $qc
      | ($body|contains("V_read(d,")) as $previous
      | if ($body|contains("Vpart_set(d, part,")) and ($decode|contains("let 'part = 0")|not)
        then error("Не установлена нижняя часть скалярной формы: "+$name) else . end
      | {"формы":[$name],"поляЧтения":(if $previous then ["Rn","Rd"] else ["Rn"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $fp then ["FPCR"] else [] end),
         "состояниеЗаписи":(if $qc then ["FPSR.QC"] elif $fp then ["FPSR"] else [] end)}]
    | if length==35 then . else error("Неполный набор форм asisdmisc") end;
