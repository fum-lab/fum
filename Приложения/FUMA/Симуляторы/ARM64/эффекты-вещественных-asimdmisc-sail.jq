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
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdmisc"])
      | ."путь"[-1] as $name
      | $byName[($name|split("_")[0])][1] as $route
      | select($route!=null)
      | "aarch64_instrs_vector_arithmetic_unary_" as $prefix
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$route[0]) as $decoder
      | ("execute_"+$prefix+$route[1]) as $executor
      | ($source | functionBody($decoder)) as $decode
      | ($source | functionBody($executor)) as $body
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if ($decode|contains($executor+"(")) and
           ($body|test("V(part)?_read\\(n,") and test("V(part)?_set\\(d,") and contains("CheckFPAdvSIMDEnabled64()"))
           and $bits.Q."ширина"==1 and $bits.Q."смещение"==30
           and $bits.Q."шаблон"=="x"
        then . else error("Не совпадают ресурсы векторной формы Sail: "+$name) end
      | ($name|test("^(URECPE|URSQRTE)_")) as $integer
      | ($name|test("^(FABS|FNEG)_")) as $sign
      | ($body|contains("V_read(d,") or contains("Vpart_set(d, part,")) as $previous
      | {"формы":[$name],"поляЧтения":(if $previous then ["Rn","Rd"] else ["Rn"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $integer then [] else ["FPCR"] end),
         "состояниеЗаписи":(if $integer or $sign then [] else ["FPSR"] end)}]
    | if length==38 then . else error("Неполный набор форм asimdmisc") end;
