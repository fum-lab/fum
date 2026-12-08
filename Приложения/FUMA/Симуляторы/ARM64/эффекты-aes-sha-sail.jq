include "тела-sail";

def vectorCryptoResources($source):
    . as $catalog
    | "aarch64_instrs_vector_crypto_" as $prefix
    | ($source | simdDecodeClauses($prefix)) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:2]==["A64","simd_dp"] and (."путь"[2]|startswith("crypto")) and
          (."путь"[-1]|test("^(AES(E|D|MC|IMC)|SHA(1|256|512)[A-Z0-9]+|RAX1|EOR3|BCAX|XAR)_")))
      | ."путь"[-1] as $name
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix) as $stem
      | [$clauses[] | select(.mask==$mask and (.decoder|startswith($stem))) | .decoder] as $decoders
      | if ($decoders|length)==1 then . else error("Не совпадает маска AES/SHA: "+$name) end
      | ($source|functionBody($decoders[0])) as $decode
      | ($decode|capture("(?<name>execute_"+$prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | [$body|scan("V_read\\(([a-z]+),")|.[0]] as $reads
      | [["n","Rn"],["m","Rm"],["a","Ra"],["d","Rd"]] as $registers
      | if ($decode|contains("let 'd = UInt(Rd);"))
           and ($body|contains("V_set(d,") and (test("FPCR|FPSR|NZCV")|not))
           and ($reads|index("n"))!=null and all($reads[]; IN("n","m","a","d"))
           and all($registers[]; . as [$reg,$field] |
               if ($reads|index($reg))!=null then
                 ($decode|contains("let '"+$reg+" = UInt("+$field+");"))
               else true end)
        then . else error("Не совпадают эффекты AES/SHA: "+$name) end
      | {"формы":[$name],"поляЧтения":[$registers[]|.[0] as $r|select(($reads|index($r))!=null)|.[1]],
         "поляЗаписи":["Rd"],"состояниеЧтения":[],"состояниеЗаписи":[]}]
    | if length==22 then . else error("Неполный набор форм AES/SHA") end;
