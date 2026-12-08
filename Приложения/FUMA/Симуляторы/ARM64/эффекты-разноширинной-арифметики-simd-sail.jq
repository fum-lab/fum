include "тела-sail";

def vectorDisparateResources($source):
    . as $catalog
    | "aarch64_instrs_vector_arithmetic_binary_disparate_" as $prefix
    | ($source | [scan("(?m)^function clause __DecodeA64_DataProcFPSIMD \\(\\(pc, \\(\\[([^\\]]+)\\][^\\n]*\\n([\\s\\S]*?)\\n\\}")
      | select(.[1]|contains($prefix))
      | {mask:(.[0]|split(", ")|map({"bitzero":"0","bitone":"1","_":"x"}[.])|join("")),
         decoder:(.[1]|capture("(?<name>decode_[a-z0-9_]+"+$prefix+"[a-z0-9_]+)\\(").name)}]) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp","asimddiff"])
      | ."путь"[-1] as $name
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix) as $stem
      | [$clauses[] | select(.mask==$mask and (.decoder|startswith($stem))) | .decoder] as $decoders
      | if ($decoders|length)==1 then . else error("Не совпадает маска asimddiff: "+$name) end
      | ($source|functionBody($decoders[0])) as $decode
      | ($decode|capture("(?<name>execute_"+$prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if ($body|test("V(part)?_read\\(n,") and test("V(part)?_read\\(m,") and test("V(part)?_set\\(d,"))
           and $bits.Q."ширина"==1 and $bits.Q."смещение"==30
           and ($decode|contains("let 'part = UInt(Q);"))
        then . else error("Не совпадают эффекты asimddiff: "+$name) end
      | (if $body|contains("Vpart_set(d, part,") then true
         elif $body|contains("if accumulate then V_read(d,") then
            if ($decode|contains("let accumulate : bool = op == 0b0;"))
               and ($bits.op."шаблон"|IN("0","1"))
            then $bits.op."шаблон"=="0" else error("Не сверено накопление: "+$name) end
         else $body|contains("V_read(d,") end) as $previous
      | {"формы":[$name],"поляЧтения":(["Rn","Rm"]+(if $previous then ["Rd"] else [] end)),
         "поляЗаписи":["Rd"],"состояниеЧтения":[],
         "состояниеЗаписи":(if $body|contains("FPSR[QC] = 0b1") then ["FPSR.QC"] else [] end)}]
    | if length==26 then . else error("Неполный набор форм asimddiff") end;
