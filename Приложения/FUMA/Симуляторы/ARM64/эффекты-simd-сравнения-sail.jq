include "тела-sail";

def vectorComparisonResources($source):
    "aarch64_instrs_vector_arithmetic_binary_uniform_" as $prefix
    | {
        SMAX:["0","max_min_single","", "let minimum : bool = o1 == 0b1"],
        SMIN:["0","max_min_single","", "let minimum : bool = o1 == 0b1"],
        UMAX:["1","max_min_single","", "let minimum : bool = o1 == 0b1"],
        UMIN:["1","max_min_single","", "let minimum : bool = o1 == 0b1"],
        CMGE:["0","cmp_int","_reg","let cmp_eq : bool = eq == 0b1"],
        CMGT:["0","cmp_int","_reg","let cmp_eq : bool = eq == 0b1"],
        CMHI:["1","cmp_int","","let cmp_eq : bool = eq == 0b1"],
        CMHS:["1","cmp_int","","let cmp_eq : bool = eq == 0b1"],
        CMEQ:["1","cmp_bitwise","_reg","let and_test : bool = U == 0b0"],
        CMTST:["0","cmp_bitwise","","let and_test : bool = U == 0b0"]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdsame"] and (."путь"[-1]|endswith("_asimdsame_only")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$u,$family,$suffix,$selector]
      | ($family=="max_min_single") as $extreme
      | ($prefix + $family + if $extreme then "" else "_sisd" end) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd" + $suffix +
           "_" + $prefix + $family + if $extreme then "" else "_simd" end)) as $decode
      | if ($decode | contains(if $extreme then "size == 0b11" else "(size @ Q) == 0b110" end)
             and contains("if Q == 0b1 then 128 else 64")
             and contains("let 'esize = (8 << UInt(size));")
             and contains($selector)
             and contains("execute_" + $execution + "(")
             and (if $family=="cmp_bitwise" then true else contains("let is_unsigned : bool = U == 0b1") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("V_read(m, datasize)") and contains("V_set(d, datasize) = result")
             and (test("FPSR|NZCV") | not))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
        then . else error("Не совпадают эффекты SIMD-сравнения Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==10 then . else error("Неполный набор SIMD-сравнений") end;
