include "тела-sail";

def vectorBinaryFPResources($source):
    . as $catalog
    | "aarch64_instrs_vector_arithmetic_binary_uniform_" as $prefix
    | ($source | simdDecodeClauses($prefix)) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          (."путь"[0:3]|IN(["A64","simd_dp","asimdsamefp16"],["A64","simd_dp","asimdsame"])) and
          (."путь"[-1]|test("^F") and (test("^(FAMAX|FAMIN|FSCALE)_")|not)))
      | ."путь"[-1] as $name
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix) as $stem
      | [$clauses[] | select(.mask==$mask and (.decoder|startswith($stem))) | .decoder] as $decoders
      | if ($decoders|length)==1 then . else error("Не совпадает маска SIMD FP: "+$name) end
      | ($source|functionBody($decoders[0])) as $decode
      | ($decode|capture("(?<name>execute_"+$prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | if ($body|test("V(part)?_read\\(n,") and test("V(part)?_read\\(m,") and test("V(part)?_set\\(d,") and contains("FPCR_read()"))
        then . else error("Не совпадают эффекты SIMD FP: "+$name+" "+$executor) end
      | {"формы":[$name],"поляЧтения":(["Rn","Rm"]+(if $body|test("V(part)?_read\\(d,") then ["Rd"] else [] end)),
         "поляЗаписи":["Rd"],"состояниеЧтения":["FPCR"],"состояниеЗаписи":["FPSR"]}]
    | if length==52 then . else error("Неполный набор двухоперандных форм SIMD FP") end;
