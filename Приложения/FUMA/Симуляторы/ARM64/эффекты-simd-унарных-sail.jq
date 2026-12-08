include "тела-sail";

def vectorUnaryResources($source):
    "aarch64_instrs_vector_arithmetic_unary_" as $prefix
    | {
        CLS:["clsz","0",["CountLeadingSignBits","CountLeadingZeroBits"]],
        CLZ:["clsz","1",["CountLeadingSignBits","CountLeadingZeroBits"]],
        CNT:["cnt","0",["BitCount(Elem_read(operand, e, esize))"]],
        NOT:["not","1",["not_vec(element)"]],
        RBIT:["rbit","1",["rev[esize - 1 - i] = Bit([element[i]])"]],
        REV16:["rev","0",["rev_element = element + elements_per_container - 1","rev_element = rev_element - 1"]],
        REV32:["rev","1",["rev_element = element + elements_per_container - 1","rev_element = rev_element - 1"]],
        REV64:["rev","0",["rev_element = element + elements_per_container - 1","rev_element = rev_element - 1"]]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and (."путь"[-1]|endswith("_asimdmisc_R")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$family,$u,$fragments]
      | ($prefix + $family) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" + $execution)) as $decode
      | if ($decode | contains("if Q == 0b1 then 128 else 64") and contains("execute_" + $execution + "(")
             and (if $family=="rev" then contains("o0 @ U") and contains("UInt(op) + UInt(size) >= 3")
                  elif $family=="clsz" then contains("size == 0b11")
                       and contains("if U == 0b1 then CountOp_CLZ else CountOp_CLS")
                  elif $family=="cnt" then contains("size != 0b00")
                  else contains("let 'esize = 8;") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("V_set(d, datasize)") and (test("FPSR|NZCV|V_read\\([dm],")|not))
          and all($fragments[]; . as $fragment | $body | contains($fragment))
          and ([."поляКодировки"[] | select(."имя"=="U") | ."шаблон"]==[$u])
          and (if $family=="rev" then [."поляКодировки"[] | select(."имя"=="o0") | ."шаблон"]==
               [if $name=="REV16" then "1" else "0" end] else true end)
        then . else error("Не совпадают эффекты унарной SIMD-операции Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==8 then . else error("Неполный набор унарных SIMD-операций") end;
