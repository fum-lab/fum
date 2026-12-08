include "тела-sail";

def vectorArithmeticResources($source):
    "aarch64_instrs_vector_arithmetic_binary_uniform_" as $prefix
    | {ADD:["0","add_wrapping_single",false],SUB:["1","add_wrapping_single",false],
       SQADD:["0","add_saturating",true],UQADD:["1","add_saturating",true],
       SQSUB:["0","sub_saturating",true],UQSUB:["1","sub_saturating",true]} as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdsame"])
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$u,$family,$saturating]
      | ($source | functionBody("execute_" + $prefix + $family + "_sisd")) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" + $prefix + $family + "_simd")) as $decode
      | if ($decode | contains("(size @ Q) == 0b110") and contains("if Q == 0b1 then 128 else 64")
             and contains("let 'esize = (8 << UInt(size));")
             and contains((if $saturating then "is_unsigned" else "sub_op" end) + " : bool = U == 0b1"))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("V_read(m, datasize)") and contains("V_set(d, datasize) = result"))
          and (if $saturating then $body | contains("SatQ(") and contains("if sat then {\n            FPSR[QC] = 0b1")
               else $body | contains("FPSR") | not end)
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
        then . else error("Не совпадают эффекты SIMD-арифметики Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":(if $saturating then ["FPSR.QC"] else [] end)}]
    | if length==6 then . else error("Неполный набор SIMD-арифметики") end;
