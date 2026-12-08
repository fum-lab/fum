include "тела-sail";

def vectorProductResources($source):
    "aarch64_instrs_vector_arithmetic_binary_uniform_" as $prefix
    | {
        MLA:["mul_int_accum","_vec","",0,true,false],
        MLS:["mul_int_accum","_vec","",1,true,false],
        MUL:["mul_int_product","_vec","",0,false,false],
        PMUL:["mul_int_product","","",1,false,false],
        SABD:["diff","","",0,false,false],
        UABD:["diff","","",1,false,false],
        SABA:["diff","","",0,true,false],
        UABA:["diff","","",1,true,false],
        SQDMULH:["mul_int_doubling","_vec","_simd",0,false,true],
        SQRDMULH:["mul_int_doubling","_vec","_simd",1,false,true]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdsame"] and (."путь"[-1]|endswith("_asimdsame_only")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$family,$alias,$decodeSuffix,$u,$readsDestination,$saturation]
      | ($prefix + $family + if $saturation then "_sisd" else "" end) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd" + $alias +
           "_" + $prefix + $family + $decodeSuffix)) as $decode
      | if ($decode | contains("size == 0b11")
             and contains("if Q == 0b1 then 128 else 64")
             and contains("let 'esize = (8 << UInt(size));")
             and contains("execute_" + $execution + "(")
             and (if $family == "mul_int_accum" then contains("let sub_op : bool = U == 0b1")
                  elif $family == "mul_int_product" then contains("let poly : bool = U == 0b1")
                    and contains("U == 0b1 & size != 0b00")
                  elif $family == "diff" then contains("let accumulate : bool = ac == 0b1")
                    and contains("let is_unsigned : bool = U == 0b1")
                  else contains("let rounding : bool = U == 0b1") and contains("size == 0b00") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("V_read(m, datasize)") and contains("V_set(d, datasize) = result")
             and (if $family == "mul_int_accum" then contains("V_read(d, datasize)")
                    and contains("Elem_read(operand3, e, esize)")
                  elif $family == "mul_int_product" then contains("PolynomialMult(element1, element2)")
                    and (contains("V_read(d, datasize)") | not)
                  elif $family == "diff" then contains("if accumulate then V_read(d, datasize)")
                    and contains("Abs(element1 - element2)")
                  else contains("RShr(product, esize, rounding)") and contains("SignedSatQ(product, esize)")
                    and (contains("V_read(d, datasize)") | not) end)
             and (if $saturation then contains("if sat then {\n            FPSR[QC] = 0b1")
                  else test("FPSR|NZCV") | not end))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u|tostring])
          and (if $family=="diff" then
                 [."поляКодировки"[] | select(."имя"=="ac") | ."шаблон"]==
                   [if $readsDestination then "1" else "0" end]
               else true end)
        then . else error("Не совпадают эффекты SIMD-произведений Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":(["Rn","Rm"] + if $readsDestination then ["Rd"] else [] end),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":(if $saturation then ["FPSR.QC"] else [] end)}]
    | if length==10 then . else error("Неполный набор SIMD-произведений") end;
