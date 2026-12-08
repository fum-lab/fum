include "тела-sail";

def vectorSignedUnaryResources($source):
    "aarch64_instrs_vector_arithmetic_unary_" as $prefix
    | {
        ABS:["diff_neg_int","","0",null], NEG:["diff_neg_int","","1",null],
        SQABS:["diff_neg_sat","","0",null], SQNEG:["diff_neg_sat","","1",null],
        CMGT:["cmp_int_bulk","_zero","0","0"], CMGE:["cmp_int_bulk","_zero","1","0"],
        CMEQ:["cmp_int_bulk","_zero","0","1"], CMLE:["cmp_int_bulk","","1","1"],
        CMLT:["cmp_int_lessthan","","0",null]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and (."путь"[-1]|test("_asimdmisc_[RZ]$")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$family,$alias,$u,$op]
      | ($name|startswith("CM")) as $compare
      | ($family=="diff_neg_sat") as $saturation
      | ($prefix + $family) as $execution
      | ($source | functionBody("execute_" + $execution + "_sisd")) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd" + $alias + "_" + $execution + "_simd")) as $decode
      | if ($decode | contains("(size @ Q) == 0b110") and contains("if Q == 0b1 then 128 else 64")
             and contains("let 'esize = (8 << UInt(size));")
             and contains("execute_" + $execution + "_sisd(")
             and (if $family=="cmp_int_bulk" then contains("match op @ U")
                    and contains("0b"+$op+$u+" => {\n          comparison = CompareOp_"+$name[2:])
                  elif $name=="CMLT" then contains("CompareOp_LT") else contains("let neg : bool = U == 0b1") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("SInt(Elem_read(operand, e, esize))") and contains("V_set(d, datasize)")
             and (if $compare then contains("if test_passed then Ones(esize) else\n          Zeros(esize)")
                  else contains("element = negate(element)") and contains("element = Abs(element)") end)
             and (if $saturation then contains("SignedSatQ(element, esize)")
                    and contains("if sat then {\n            FPSR[QC] = 0b1")
                  else (contains("FPSR")|not) end))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
          and (if $op==null then true else [."поляКодировки"[] | select(."имя"=="op") | ."шаблон"]==[$op] end)
        then . else error("Не совпадают эффекты знаковой SIMD-операции Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":(if $saturation then ["FPSR.QC"] else [] end)}]
    | if length==9 then . else error("Неполный набор знаковых SIMD-операций") end;
