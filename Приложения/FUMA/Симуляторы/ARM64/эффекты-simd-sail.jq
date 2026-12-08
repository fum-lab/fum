include "тела-sail";

def vectorLogicalResources($source; $base):
    "aarch64_instrs_vector_arithmetic_binary_uniform_logical_" as $prefix
    | ($source | functionBody("execute_" + $prefix + "and_orr")) as $logical
    | ($source | functionBody("execute_" + $prefix + "bsl_eor")) as $select
    | ($source | functionBody("decode_and_advsimd_" + $prefix + "and_orr")) as $decodeLogical
    | ($source | functionBody("decode_bif_advsimd_" + $prefix + "bsl_eor")) as $decodeSelect
    | if all([$logical,$select][]; contains("CheckFPAdvSIMDEnabled64();"))
         and all([$decodeLogical,$decodeSelect][]; contains("if Q == 0b1 then 128 else 64"))
         and ($logical | contains("V_read(n, datasize)") and contains("V_read(m, datasize)")
             and contains("operand2 = not_vec(operand2)") and contains("V_set(d, datasize) = result"))
         and ($decodeLogical | contains("[size[0]] == 0b1") and contains("[size[1]] == 0b1 then LogicalOp_ORR"))
         and ($decodeSelect | contains("0b00 => {\n          op = VBitOp_VEOR")
             and contains("0b01 => {\n          op = VBitOp_VBSL")
             and contains("0b10 => {\n          op = VBitOp_VBIT")
             and contains("0b11 => {\n          op = VBitOp_VBIF"))
         and ($select | contains("V_read(n, datasize)")
             and contains("operand3 = V_read(d, datasize)")
             and contains("operand1 = V_read(d, datasize)")
             and contains("operand3 = not_vec(V_read(m, datasize))")
             and contains("V_set(d, datasize) = EOR(operand1, EOR(operand2, operand4) & operand3)"))
         and ($base | functionBody("V_set") | contains("ZeroExtend(value_name, MAX_VL)")
             and contains("ZeroExtend(value_name, vlen)"))
      then . else error("Не совпадают эффекты логических SIMD в Sail") end
    | {AND:"00",BIC:"01",ORR:"10",ORN:"11",EOR:"00",BSL:"01",BIT:"10",BIF:"11"} as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdsame"])
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | if ([."поляКодировки"[]|select(."смещение"==22 and ."ширина"==2)|."шаблон"]==[$operations[$name]])
          and ([."поляКодировки"[]|select(."имя"=="Q")|."шаблон"]==["x"])
        then . else error("Не совпала кодировка логической SIMD-формы " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":(["Rn","Rm"] + if ($name|IN("BSL","BIT","BIF")) then ["Rd"] else [] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==8 then . else error("Неполный набор логических SIMD-форм") end;
