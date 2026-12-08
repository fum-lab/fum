include "тела-sail";

def vectorAccumulateResources($source):
    "aarch64_instrs_vector_arithmetic_unary_" as $prefix
    | {
        SADDLP:["0","0"], UADDLP:["1","0"],
        SADALP:["0","1"], UADALP:["1","1"],
        SUQADD:["0",null], USQADD:["1",null]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and (."путь"[-1]|test("_asimdmisc_[PR]$")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$u,$op]
      | ($op==null) as $saturation
      | ($prefix + if $saturation then "add_saturating" else "add_pairwise" end) as $execution
      | ($source | functionBody("execute_" + $execution + if $saturation then "_sisd" else "" end)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" + $execution +
          if $saturation then "_simd" else "" end)) as $decode
      | if ($decode | contains("if Q == 0b1 then 128 else 64") and contains("let 'esize = (8 << UInt(size));")
             and contains("let is_unsigned : bool = U == 0b1")
             and (if $saturation then contains("(size @ Q) == 0b110") and contains("execute_" + $execution + "_sisd(")
                  else contains("size == 0b11") and contains("let acc : bool = op == 0b1")
                       and contains("DIV(datasize, 2 * esize)") and contains("execute_" + $execution + "(") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("V_set(d, datasize) = result")
             and (if $saturation then contains("V_read(d, datasize)") and contains("not_bool(is_unsigned)")
                    and contains("SatQ(op1 + op2, esize, is_unsigned)") and contains("if sat then {\n            FPSR[QC] = 0b1")
                  else contains("if acc then {\n        result = V_read(d, datasize)")
                    and contains("Elem_read(operand, 2 * e + 0, esize)") and contains("Elem_read(operand, 2 * e + 1, esize)")
                    and contains("Elem_read(result, e, 2 * esize) + sum") and (contains("FPSR")|not) end))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
          and (if $saturation then true else [."поляКодировки"[] | select(."имя"=="op") | ."шаблон"]==[$op] end)
        then . else error("Не совпадают эффекты накопления SIMD Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":(["Rn"] + if $op=="0" then [] else ["Rd"] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":(if $saturation then ["FPSR.QC"] else [] end)}]
    | if length==6 then . else error("Неполный набор форм накопления SIMD") end;
