include "тела-sail";

def remainingArithmeticResources($source):
    . as $catalog
    | ($source | simdDecodeClauses("aarch64_instrs_")) as $clauses
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:2]==["A64","simd_dp"] and
          (."путь"[2]|IN("asisdone","asisdsame2","asisddiff","asimdsame2","floatimm")) and
          (."путь"[-1]|test("^(DUP|SQRDMLAH|SQRDMLSH|SQDML[AS]L|SQDMULL|[SU]DOT|FCMLA|FCADD|FMOV)_")))
      | ."путь"[-1] as $name
      | (."путь"[2]=="floatimm") as $immediate
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_aarch64_instrs_") as $stem
      | [$clauses[] | select(.decoder|startswith($stem))
          | select(.mask==$mask or ($immediate and ($mask[8:10]|IN("00","01","11")) and .mask[8:10]=="xx"
             and (.mask[:8]+$mask[8:10]+.mask[10:])==$mask))] as $matches
      | if ($matches|length)==1 then . else error("Не совпадает маска SIMD: "+$name) end
      | ($source|functionBody($matches[0].decoder)) as $decode
      | ($decode|capture("(?<name>execute_aarch64_instrs_[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | if ($body|contains("V_set(d,"))
           and (if $immediate then
                  ($decode|contains("VFPExpandImm(imm8, datasize)") and contains("HaveFP16Ext()"))
                  and ($body|contains("V_set(d, datasize) = imm") and (contains("V_read(")|not))
                else ($body|test("V(part)?_read\\(n,")) end)
        then . else error("Не совпадают эффекты SIMD: "+$name) end
      | ($body|test("V(part)?_read\\(m,")) as $second
      | ($body|contains("FPCR_read()")) as $fp
      | ($body|contains("FPSR[QC] = 0b1")) as $qc
      | {"формы":[$name],"поляЧтения":((if $immediate then [] else ["Rn"] end)
               +(if $second then ["Rm"] else [] end)+(if $body|contains("V_read(d,") then ["Rd"] else [] end)),
         "поляЗаписи":["Rd"],"состояниеЧтения":(if $fp then ["FPCR"] else [] end),
         "состояниеЗаписи":(if $qc then ["FPSR.QC"] elif $fp then ["FPSR"] else [] end)}]
    | if length==15 then . else error("Неполный набор оставшихся арифметических форм SIMD") end;
