include "тела-sail";
include "эффекты-sail";

def literalSIMDAndBaseRcpcResources($source; $base):
    . as $catalog
    | "aarch64_instrs_memory_literal_simdfp" as $literal
    | "aarch64_instrs_memory_ordered_rcpc" as $rcpc
    | ($source|functionBody("execute_"+$literal)) as $literalBody
    | ($source|functionBody("execute_"+$rcpc)) as $rcpcBody
    | ($base|sub("function CreateAccDescLDAcqPC tagchecked =";"function CreateAccDescLDAcqPC (tagchecked) =")
            | functionBody("CreateAccDescLDAcqPC")) as $acquire
    | if ($literalBody|contains("PC_read() + offset") and contains("Mem_read(address, size, accdesc)")
                    and contains("V_set(t, size * 8)"))
         and ($rcpcBody|contains("CreateAccDescLDAcqPC(tagchecked)") and contains("SP_read()")
                    and contains("X_read(n, 64)") and contains("Mem_read(address, dbytes, accdesc)")
                    and contains("X_set(t, regsize) = ZeroExtend(data, regsize)"))
         and ($acquire|contains("accdesc.acqpc = true;") and contains("accdesc.read = true;") and (contains("accdesc.acqsc")|not))
      then . else error("Не совпадают эффекты литеральной загрузки или RCpc Sail") end
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          (."путь"[0:2]==["A64","ldst"]) and
          (."путь"[-1]|test("^(LDR_[SDQ]_loadlit|LDAP(RB|RH|R)_(32|64)L_memop)$")))
      | ."путь"[-1] as $name
      | (."путь"[2]=="loadlit") as $pc
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | ("decode_"+(."операция"|ascii_downcase)+"_"+(if $pc then $literal else $rcpc end)) as $decoder
      | ($source|functionBody($decoder)) as $decode
      | sailPattern($source; $decoder; "LoadStore") as $sailMask
      | if $sailMask[2:]==$mask[2:]
           and all(range(2); . as $i | $sailMask[$i:$i+1]=="x" or $sailMask[$i:$i+1]==$mask[$i:$i+1])
           and (if $pc then
                   ($decode|contains("SignExtend(imm19 @ 0b00, 64)") and contains("execute_"+$literal+"(")
                            and contains("0b"+$mask[:2]+" => {\n          size = "+({"00":4,"01":8,"10":16}[$mask[:2]]|tostring)))
                else $mask[11:16]=="11111"
                   and ($decode|contains("wback : bool = false") and contains("let 'offset = 0;")
                               and contains("let 'elsize = (8 << UInt(size));")
                               and contains("execute_"+$rcpc+"(")) end)
        then . else error("Не совпадает кодировка литеральной загрузки или RCpc: "+$name) end
      | {"формы":[$name],"поляЧтения":(if $pc then [] else ["Rn"] end),
         "поляЗаписи":["Rt"],"состояниеЧтения":(if $pc then ["PC"] else [] end),"состояниеЗаписи":[],
         "эффектПамяти":({"направление":"чтение","байтов":
              ((if $pc then {"00":4,"01":8,"10":16} else {"00":1,"01":2,"10":4,"11":8} end)[$mask[:2]])}
              + (if $pc then {} else {"расширение":"нулевое",
                     "упорядочение":{"вид":"acquire","ограниченное":false,"модель":"RCpc"}} end))}
        + (if $pc then {} else {"поляСтековогоУказателя":["Rn"]} end)]
    | if length==7 then . else error("Неполный набор литеральных загрузок SIMD и LDAPR") end;
