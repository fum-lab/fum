include "тела-sail";

def vectorShiftResources($source; $base):
    "aarch64_instrs_vector_arithmetic_binary_uniform_shift" as $family
    | ($source | functionBody("execute_" + $family + "_sisd")) as $body
    | ($base | functionBody("RShr")) as $rightShift
    | if ($body | contains("CheckFPAdvSIMDEnabled64();")
                  and contains("V_read(n, datasize)") and contains("V_read(m, datasize)")
                  and contains("SInt(Elem_read(operand2, e, esize)[7 .. 0])")
                  and contains("RShr(element, shift, rounding)")
                  and contains("if saturating then {")
                  and contains("SatQ(element, esize, is_unsigned)")
                  and contains("if sat then {\n                FPSR[QC] = 0b1")
                  and contains("V_set(d, datasize) = result"))
         and ($rightShift | contains("(value_name + (1 << (shift - 1))) >> shift")
                            and contains("return((value_name >> shift))"))
      then . else error("Не совпадают эффекты SIMD-сдвигов Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
          (."путь"[-1]|test("^[SU]Q?R?SHL_asimdsame_only$")))
      | (."путь"[-1]|split("_")[0]) as $name
      | ($name|contains("Q")) as $saturation
      | (if $saturation and ($name|contains("R")|not) then "_reg" else "" end) as $suffix
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd" + $suffix + "_" + $family + "_simd")) as $decode
      | {U:($name | startswith("U")),S:$saturation,R:($name|contains("R"))} as $flags
      | if ($decode | contains("(size @ Q) == 0b110")
             and contains("if Q == 0b1 then 128 else 64")
             and contains("let 'esize = (8 << UInt(size));")
             and contains("let is_unsigned : bool = U == 0b1")
             and contains("let rounding : bool = R == 0b1")
             and contains("let saturating : bool = S == 0b1")
             and contains("execute_" + $family + "_sisd("))
          and (."поляКодировки" as $fields | all($flags | keys[]; . as $key |
               [$fields[] | select(."имя"==$key) | ."шаблон"] ==
                 [if $flags[$key] then "1" else "0" end]))
        then . else error("Не совпадает декодирование SIMD-сдвига Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":(if $saturation then ["FPSR.QC"] else [] end)}]
    | if length==8 then . else error("Неполный набор SIMD-сдвигов") end;
