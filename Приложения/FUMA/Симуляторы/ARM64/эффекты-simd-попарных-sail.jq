include "тела-sail";

def vectorPairResources($source):
    "aarch64_instrs_vector_arithmetic_binary_uniform_" as $prefix
    | {
        SHADD:"add_halving_truncating", UHADD:"add_halving_truncating",
        SRHADD:"add_halving_rounding", URHADD:"add_halving_rounding",
        SHSUB:"sub_int", UHSUB:"sub_int", ADDP:"add_wrapping_pair",
        SMAXP:"max_min_pair", SMINP:"max_min_pair", UMAXP:"max_min_pair", UMINP:"max_min_pair"
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdsame"] and (."путь"[-1]|endswith("_asimdsame_only")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as $family
      | ($name == "ADDP") as $addp
      | ($family == "max_min_pair") as $minmax
      | ($prefix + $family) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd" +
           (if $addp then "_vec" else "" end) + "_" + $execution)) as $decode
      | if ($decode | contains(if $addp then "(size @ Q) == 0b110" else "size == 0b11" end)
            and contains("if Q == 0b1 then 128 else 64")
            and contains("let 'esize = (8 << UInt(size));")
            and contains("execute_" + $execution + "(")
            and (if $addp then true else contains("let is_unsigned : bool = U == 0b1") end)
            and (if $minmax then contains("let minimum : bool = o1 == 0b1") else true end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
            and contains("V_read(m, datasize)") and contains("V_set(d, datasize) = result")
            and (test("FPSR|NZCV|V_read\\(d,")|not)
            and (if $addp or $minmax then
                   contains("operand2 @ operand1") and contains("Elem_read(concat, 2 * e,")
                   and contains("Elem_read(concat, 2 * e + 1,")
                   and (if $addp then contains("element1 + element2")
                        else contains("Min(element1, element2)") and contains("Max(element1, element2)") end)
                 elif $family=="sub_int" then contains("(element1 - element2) >> 1")
                 elif $family=="add_halving_rounding" then contains("(element1 + element2 + 1) >> 1")
                 else contains("(element1 + element2) >> 1") end))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==
                [if $name|startswith("U") then "1" else "0" end])
          and (if $minmax then [."поляКодировки"[] | select(."имя"=="o1") | ."шаблон"]==
                [if $name|contains("MIN") then "1" else "0" end] else true end)
        then . else error("Не совпадают эффекты попарной и половинной SIMD-арифметики Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==11 then . else error("Неполный набор попарной и половинной SIMD-арифметики") end;
