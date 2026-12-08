include "тела-sail";

def vectorPermuteResources($source):
    "aarch64_instrs_vector_transfer_vector_" as $prefix
    | {
        EXT:["extract",["hi @ lo","concat[position + datasize - 1 .. position]"]],
        TRN1:["permute_transpose",["Elem_read(operand1, 2 * p + part, esize)","Elem_read(operand2, 2 * p + part, esize)"]],
        TRN2:["permute_transpose",["Elem_read(operand1, 2 * p + part, esize)","Elem_read(operand2, 2 * p + part, esize)"]],
        UZP1:["permute_unzip",["operandh @ operandl","Elem_read(zipped, 2 * e + part, esize)"]],
        UZP2:["permute_unzip",["operandh @ operandl","Elem_read(zipped, 2 * e + part, esize)"]],
        ZIP1:["permute_zip",["part * pairs","Elem_read(operand1, base + p, esize)","Elem_read(operand2, base + p, esize)"]],
        ZIP2:["permute_zip",["part * pairs","Elem_read(operand1, base + p, esize)","Elem_read(operand2, base + p, esize)"]]
      } as $operations
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          (."путь"[0:3]==["A64","simd_dp","asimdperm"] or ."путь"[0:3]==["A64","simd_dp","asimdext"]) and
          (."путь"[-1]|endswith("_only")))
      | (."путь"[-1]|split("_")[0]) as $name
      | select($operations|has($name))
      | $operations[$name] as [$family,$fragments]
      | ($prefix + $family) as $execution
      | ($source | functionBody("execute_" + $execution)) as $body
      | ($source | functionBody("decode_" + ($name|ascii_downcase) + "_advsimd_" + $execution)) as $decode
      | if ($decode | contains("if Q == 0b1 then 128 else 64")
             and contains("execute_" + $execution + "(")
             and (if $name=="EXT" then contains("Q == 0b0 & [imm4[3]] == 0b1")
                  and contains("UInt(imm4) << 3")
                  else contains("(size @ Q) == 0b110") and contains("let 'esize = (8 << UInt(size));")
                  and contains("let 'part = UInt(op)") end))
          and ($body | contains("CheckFPAdvSIMDEnabled64();") and contains("V_read(n, datasize)")
             and contains("V_read(m, datasize)") and contains("V_set(d, datasize)")
             and (test("FPSR|NZCV|V_read\\(d,")|not))
          and all($fragments[]; . as $fragment | $body | contains($fragment))
          and (if $name=="EXT" then true else
                 [."поляКодировки"[] | select(."имя"=="op") | ."шаблон"]==
                   [if $name|endswith("2") then "1" else "0" end] end)
        then . else error("Не совпадают эффекты SIMD-перестановки Sail: " + $name) end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rm"],"поляЗаписи":["Rd"],
         "состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==7 then . else error("Неполный набор SIMD-перестановок") end;
