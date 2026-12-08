include "тела-sail";

def vectorReduceResources($source):
    "aarch64_instrs_vector_reduce_" as $prefix
    | {
        ADDV:["add_simd","0",null],
        SADDLV:["add_long","0",null], UADDLV:["add_long","1",null],
        SMAXV:["int_max","0","0"], SMINV:["int_max","0","1"],
        UMAXV:["int_max","1","0"], UMINV:["int_max","1","1"]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdall"] and (."путь"[-1]|endswith("_asimdall_only")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$family,$u,$op]
      | ($prefix + $family) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" + $execution)) as $decode
      | if ($decode | contains("(size @ Q) == 0b100") and contains("size == 0b11")
             and contains("if Q == 0b1 then 128 else 64") and contains("let 'esize = (8 << UInt(size));")
             and contains("execute_" + $execution + "(")
             and (if $name=="ADDV" then contains("ReduceOp_ADD")
                  else contains("let is_unsigned : bool = U == 0b1") end)
             and (if $op==null then true else contains("let min : bool = op == 0b1") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and (test("FPSR|NZCV|V_read\\(d,")|not)
             and (if $family=="add_simd" then contains("V_set(d, esize) = Reduce(op, operand, esize)")
                  elif $family=="add_long" then contains("sum = sum + asl_Int(Elem_read(operand, e, esize), is_unsigned)")
                                               and contains("V_set(d, 2 * esize) = sum")
                  else contains("Min(maxmin, element) else Max(maxmin, element)")
                       and contains("V_set(d, esize) = maxmin") end))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
          and (if $op==null then true else [."поляКодировки"[] | select(."имя"=="op") | ."шаблон"]==[$op] end)
        then . else error("Не совпадают эффекты целочисленной SIMD-свёртки Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==7 then . else error("Неполный набор целочисленных SIMD-свёрток") end;
