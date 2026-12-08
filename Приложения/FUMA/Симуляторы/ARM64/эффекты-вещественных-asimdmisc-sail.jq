include "тела-sail";

def vectorFPMiscResources($source; $base):
    if ($base | functionBody("Vpart_set") | contains("value_name[63 .. 0] @ vreg")) then .
    else error("Не подтверждено сохранение нижней части вектора") end
    | . as $catalog
    | [
      [["float_narrow","float_narrow"],["FCVTN"]],
      [["float_widen","float_widen"],["FCVTL"]],
      [["float_round","fp16_round"],["FRINTN","FRINTM","FRINTP","FRINTZ","FRINTA","FRINTX","FRINTI"]],
      [["float_conv_float_bulk_simd","fp16_conv_float_bulk_sisd"],["FCVTNS","FCVTMS","FCVTPS","FCVTZS","FCVTNU","FCVTMU","FCVTPU","FCVTZU"]],
      [["float_conv_float_tieaway_simd","fp16_conv_float_tieaway_sisd"],["FCVTAS","FCVTAU"]],
      [["float_conv_int_simd","fp16_conv_int_sisd"],["SCVTF","UCVTF"]],
      [["float_round_frint_32_64","float_round_frint_32_64"],["FRINT32Z","FRINT64Z","FRINT32X","FRINT64X"]],
      [["cmp_float_bulk_simd","cmp_fp16_bulk_sisd"],["FCMGT","FCMEQ","FCMGE","FCMLE"]],
      [["cmp_float_lessthan_simd","cmp_fp16_lessthan_sisd"],["FCMLT"]],
      [["diff_neg_float","diff_neg_fp16"],["FABS","FNEG"]],
      [["special_recip_int","special_recip_int"],["URECPE"]],
      [["special_recip_float_simd","special_recip_fp16_sisd"],["FRECPE"]],
      [["float_xtn_simd","float_xtn_sisd"],["FCVTXN"]],
      [["special_sqrt_est_int","special_sqrt_est_int"],["URSQRTE"]],
      [["special_sqrt_est_float_simd","special_sqrt_est_fp16_sisd"],["FRSQRTE"]],
      [["special_sqrt","special_sqrt_fp16"],["FSQRT"]]
      ] | INDEX(.[] | .[0] as $route | .[1][] | [.,$route]; .[0]) as $byName
    | {"float_round":"fp16_round",
       "float_conv_float_bulk_simd":"fp16_conv_float_bulk_simd",
       "float_conv_float_tieaway_simd":"fp16_conv_float_tieaway_simd",
       "float_conv_int_simd":"fp16_conv_int_simd",
       "cmp_float_bulk_simd":"cmp_fp16_bulk_simd",
       "cmp_float_lessthan_simd":"cmp_fp16_lessthan_simd",
       "diff_neg_float":"diff_neg_fp16","special_recip_float_simd":"special_recip_fp16_simd",
       "special_sqrt_est_float_simd":"special_sqrt_est_fp16_simd",
       "special_sqrt":"special_sqrt_fp16"} as $halfDecoders
    | ($source | [scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")]) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:2]==["A64","simd_dp"] and (."путь"[2]|IN("asimdmisc","asimdmiscfp16")))
      | (."путь"[2]=="asimdmiscfp16") as $half
      | ."путь"[-1] as $name
      | $byName[($name|split("_")[0])][1] as $route
      | select($route!=null)
      | (if $half then $halfDecoders[$route[0]] else $route[0] end) as $family
      | select($family!=null)
      | "aarch64_instrs_vector_arithmetic_unary_" as $prefix
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$family) as $decoder
      | ("execute_"+$prefix+$route[1]) as $executor
      | ($source | functionBody($decoder)) as $decode
      | ($source | functionBody($executor)) as $body
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | ([$clauses[] | select(.[1]|contains($decoder+"(")) | .[0] | split(", ")
           | map({"bitzero":"0","bitone":"1","_":"x"}[.]) | join("")]) as $sailMasks
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | if ($decode|contains($executor+"(")) and
           ($body|test("V(part)?_read\\(n,") and test("V(part)?_set\\(d,") and contains("CheckFPAdvSIMDEnabled64()"))
           and $bits.Q."ширина"==1 and $bits.Q."смещение"==30
           and $bits.Q."шаблон"=="x"
           and (if $half then ($sailMasks|index($mask))!=null
                  and ($decode|contains("let 'esize = 16") and
                       contains("let 'datasize = if Q == 0b1 then 128 else 64") and
                       contains("let 'elements = DIV(datasize, esize)"))
                  and ($body|(contains("V_read(d,")|not) or contains("elements == 1 & IsMerging(fpcr)"))
                else true end)
        then . else error("Не совпадают ресурсы векторной формы Sail: "+$name) end
      | ($name|test("^(URECPE|URSQRTE)_")) as $integer
      | ($name|test("^(FABS|FNEG)_")) as $sign
      | (($half|not) and ($body|contains("V_read(d,") or contains("Vpart_set(d, part,"))) as $previous
      | {"формы":[$name],"поляЧтения":(if $previous then ["Rn","Rd"] else ["Rn"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $integer then [] else ["FPCR"] end),
         "состояниеЗаписи":(if $integer or $sign then [] else ["FPSR"] end)}]
    | if length==67 then . else error("Неполный набор форм asimdmisc") end;
