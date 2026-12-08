include "тела-sail";

def elementRules($decode):
    if $decode|contains("let 'm = UInt(Rmhi @ Rm)") and contains("Rmhi = 0b0") and contains("Rmhi = M")
       and contains("index = UInt((H @ L) @ M)") and contains("index = UInt(H @ L)") then
        {"полеРазмера":"size","варианты":{"01":{"номерРегистра":["Rm"],"номерЭлемента":["H","L","M"]},
                                         "10":{"номерРегистра":["M","Rm"],"номерЭлемента":["H","L"]}}}
    elif $decode|contains("let 'm = UInt(Rmhi @ Rm)") and contains("let Rmhi : bits(1) = M") and contains("match sz @ L")
       and contains("index = UInt(H @ L)") and contains("index = UInt(H)") then
        {"полеРазмера":"sz","варианты":{"0":{"номерРегистра":["M","Rm"],"номерЭлемента":["H","L"]},
                                        "1":{"номерРегистра":["M","Rm"],"номерЭлемента":["H"]}}}
    elif $decode|contains("let 'm = UInt(M @ Rm)") and contains("size == 0b01") and contains("size == 0b10")
       and contains("index = UInt(H @ L)") and contains("index = UInt(H)") then
        {"полеРазмера":"size","варианты":{"01":{"номерРегистра":["M","Rm"],"номерЭлемента":["H","L"]},
                                         "10":{"номерРегистра":["M","Rm"],"номерЭлемента":["H"]}}}
    elif $decode|contains("let 'm = UInt(M @ Rm)") and contains("let 'index = UInt(H @ L)") then
        {"номерРегистра":["M","Rm"],"номерЭлемента":["H","L"]}
    elif $decode|(contains("let 'm = UInt(Rm)") or contains("let 'm = UInt(0b0 @ Rm)"))
                 and contains("let 'index = UInt((H @ L) @ M)") then
        {"номерРегистра":["Rm"],"номерЭлемента":["H","L","M"]}
    else error("Не подтверждён выбор элемента SIMD Sail") end;

def vectorElementResources($source):
    . as $catalog
    | [
      [["mul_acc_long","mul_acc_long"],["SMLAL_asimdelem_L","SMLSL_asimdelem_L","UMLAL_asimdelem_L","UMLSL_asimdelem_L"]],
      [["mul_acc_double_simd","mul_acc_double_sisd"],["SQDMLAL_asimdelem_L","SQDMLSL_asimdelem_L"]],
      [["mul_int","mul_int"],["MUL_asimdelem_R"]],
      [["mul_long","mul_long"],["SMULL_asimdelem_L","UMULL_asimdelem_L"]],
      [["mul_double_simd","mul_double_sisd"],["SQDMULL_asimdelem_L"]],
      [["mul_high_simd","mul_high_sisd"],["SQDMULH_asimdelem_R","SQRDMULH_asimdelem_R"]],
      [["dotp","dotp"],["SDOT_asimdelem_D","UDOT_asimdelem_D"]],
      [["mul_acc_fp16_simd","mul_acc_fp16_sisd"],["FMLA_asimdelem_RH_H","FMLS_asimdelem_RH_H"]],
      [["mul_fp16_simd","mul_fp16_sisd"],["FMUL_asimdelem_RH_H","FMULX_asimdelem_RH_H"]],
      [["mul_acc_fp_simd","mul_acc_fp16_sisd"],["FMLA_asimdelem_R_SD","FMLS_asimdelem_R_SD"]],
      [["mul_fp_simd","mul_fp16_sisd"],["FMUL_asimdelem_R_SD","FMULX_asimdelem_R_SD"]],
      [["mul_acc_mul_norounding_i_lower","mul_acc_mul_norounding_i_lower"],["FMLAL_asimdelem_LH","FMLSL_asimdelem_LH"]],
      [["mul_acc_int","mul_acc_int"],["MLA_asimdelem_R","MLS_asimdelem_R"]],
      [["mul_acc_high_simd","mul_acc_high_sisd"],["SQRDMLAH_asimdelem_R","SQRDMLSH_asimdelem_R"]],
      [["mul_acc_complex","mul_acc_complex"],["FCMLA_advsimd_elt"]],
      [["mul_acc_mul_norounding_i_upper","mul_acc_mul_norounding_i_lower"],["FMLAL2_asimdelem_LH","FMLSL2_asimdelem_LH"]]
      ] | INDEX(.[] | .[0] as $route | .[1][] | [.,$route]; .[0]) as $routeByName
    | ($source | [scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")]) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdelem"])
      | ."путь"[-1] as $name
      | $routeByName[$name][1] as $route
      | select($route!=null)
      | "aarch64_instrs_vector_arithmetic_binary_element_" as $prefix
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$route[0]) as $decoder
      | ("execute_"+$prefix+$route[1]) as $executor
      | ($source | functionBody($decoder)) as $decode
      | ($source | functionBody($executor)) as $body
      | ([$clauses[] | select(.[1]|contains($decoder+"(")) | .[0] | split(", ")
           | map({"bitzero":"0","bitone":"1","_":"x"}[.]) | join("")]) as $sailMasks
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | if ($decode|contains($executor+"(")) and
           ($body|test("V(part)?_read\\(n,") and contains("V_read(m,") and contains("V_set(d,"))
           and ($sailMasks|index($mask))!=null
        then . else error("Не совпадают эффекты или маска формы Sail: "+$name) end
      | elementRules($decode) as $selection
      | ($body|contains("FPCR_read()")) as $fp
      | ($body|contains("FPSR[QC] = 0b1")) as $qc
      | ($body|contains("V_read(d,")) as $previous
      | {"формы":[$name],"поляЧтения":(if $previous then ["Rn","Rm","Rd"] else ["Rn","Rm"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $fp then ["FPCR"] else [] end),
         "состояниеЗаписи":(if $qc then ["FPSR.QC"] elif $fp then ["FPSR"] else [] end),
         "выборЭлементаSIMD":$selection}]
    | if length==31 then . else error("Неполный набор форм asimdelem") end;
