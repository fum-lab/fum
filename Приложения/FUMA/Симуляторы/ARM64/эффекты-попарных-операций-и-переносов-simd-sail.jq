include "тела-sail";

def pairAndTransferResources($source; $base):
    . as $catalog
    | ($base|functionBody("Reduce__1")) as $reduce
    | if ($reduce|contains("FPAdd(lo, hi, FPCR_read())") and contains("FPMinNum(lo, hi, FPCR_read())")
                  and contains("FPMaxNum(lo, hi, FPCR_read())") and contains("FPMin__1(lo, hi, FPCR_read(), altfp)")
                  and contains("FPMax__1(lo, hi, FPCR_read(), altfp)") and contains("ReduceOp_ADD => {\n          result = lo + hi"))
        and ($base|functionBody("FPProcessException")|contains("FPSR.bits[cumul] = Bit(0b1)"))
      then . else error("Не сверены эффекты попарной свёртки Sail") end
    | [
        {family:"asisdpair",prefix:"aarch64_instrs_vector_reduce_",count:11},
        {family:"asimdins",prefix:"aarch64_instrs_vector_transfer_",count:8}
      ][] as $profile
    | ($source | simdDecodeClauses($profile.prefix)) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","simd_dp",$profile.family])
      | ."путь"[-1] as $name
      | ($name|startswith("F")) as $fp
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$profile.prefix) as $stem
      | [$clauses[] | select(.decoder|startswith($stem))
          | select(.mask==$mask
             or (($name|endswith("_H")) and .mask[9:10]=="x" and (.mask[:9]+"0"+.mask[10:])==$mask)
             or ($name=="ADDP_asisdpair_only" and .mask[8:10]=="xx" and (.mask[:8]+"11"+.mask[10:])==$mask)
             or (($name|test("^(SMOV|UMOV)_")) and .mask[1:2]=="x"
                and (.mask[:1]+$mask[1:2]+.mask[2:])==$mask)
             or ($name=="UMOV_asimdins_X_x" and .mask[1:2]=="x" and .mask[11:16]=="xxxxx"
                and (.mask[:1]+"1"+.mask[2:11]+"x1000"+.mask[16:])==$mask))] as $matches
      | if ($matches|length)==1 then . else error("Не совпадает маска SIMD: "+$name) end
      | ($source|functionBody($matches[0].decoder)) as $decode
      | ($decode|capture("(?<name>execute_"+$profile.prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | if ($body|test("[XV]_read\\(n,") and test("[XV]_set\\(d,"))
           and (if $profile.family=="asisdpair" then
                  ($body|test("Reduce(__1)?\\(op, operand, esize")
                     and (test("V_read\\(d,")|not))
                  and ($decode|contains("let 'datasize = esize * 2;"))
                  and (if $fp then ($decode|contains("ReduceOp_F") and (if $name|endswith("_H") then contains("if sz == 0b1") else true end))
                       else ($decode|contains("if size != 0b11 then") and contains("ReduceOp_ADD")) end)
                else (($name|test("^(SMOV|UMOV)_")|not)
                      or ($decode|contains("match Q @ imm5") and contains("let 'datasize = if Q == 0b1 then 64 else 32"))
                         and (if $name=="UMOV_asimdins_X_x" then
                                ($decode|contains("[bitone, _, bitone, bitzero, bitzero, bitzero]"))
                              else true end)) end)
        then . else error("Не совпадают эффекты SIMD: "+$name) end
      | {"формы":[$name],"поляЧтения":(["Rn"]+(if $body|contains("V_read(d,") then ["Rd"] else [] end)),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $fp then ["FPCR"] else [] end),
         "состояниеЗаписи":(if $fp then ["FPSR"] else [] end)}]
    | if length==$profile.count then . else error("Неполный набор "+$profile.family) end;
