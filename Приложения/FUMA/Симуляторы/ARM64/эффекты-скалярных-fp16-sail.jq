include "тела-sail";

def scalarHalfResources($source):
    . as $catalog
    | [
        {family:"asisdmiscfp16",kind:"unary",count:20,reads:["Rn"]},
        {family:"asisdsamefp16",kind:"binary_uniform",count:9,reads:["Rn","Rm"]}
      ][] as $profile
    | ("aarch64_instrs_vector_arithmetic_"+$profile.kind+"_") as $prefix
    | ($source | simdDecodeClauses($prefix)) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp",$profile.family])
      | ."путь"[-1] as $name
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix) as $stem
      | [$clauses[] | select(.mask==$mask and (.decoder|startswith($stem))) | .decoder] as $decoders
      | if ($decoders|length)==1 then . else error("Не совпадает маска скалярной формы FP16: "+$name) end
      | ($source|functionBody($decoders[0])) as $decode
      | ($decode|capture("(?<name>execute_"+$prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | if ($body|contains("V_read(n,") and contains("V_set(d,") and contains("FPCR_read()"))
           and (($body|contains("V_read(m,"))==($profile.kind!="unary"))
        then . else error("Не совпадают эффекты скалярной формы FP16: "+$name+" "+$executor) end
      | {"формы":[$name],"поляЧтения":($profile.reads+(if $body|contains("V_read(d,") then ["Rd"] else [] end)),
         "поляЗаписи":["Rd"],"состояниеЧтения":["FPCR"],"состояниеЗаписи":["FPSR"]}]
    | if length==$profile.count then . else error("Неполный набор "+$profile.family) end;
