include "тела-sail";

def decoderClause($source; $name):
    [$source | scan("(?m)^function " + $name +
      " [^\n]* = \\{[\\s\\S]*?\\n\\}\\n\\nfunction clause __DecodeA64_(?:LoadStore|BranchExcSys) \\(\\(pc, \\(\\[([^\\n]+)\\] as __opcode\\)\\)[^\n]*\\n([\\s\\S]*?)\\n\\}") |
        {pattern:(.[0]|split(", ")|map(if .=="bitone" then "1" elif .=="bitzero" then "0"
                  elif .=="_" then "x" else error("Неизвестный бит декодера") end)|join("")), body:.[1]}]
    | if length==1 then .[0] else error("Не найден однозначный декодер " + $name) end;
def bitNumber: reduce explode[] as $bit (0; . * 2 + ($bit - 48));
def require($ok; $message):
    if $ok then . else error($message) end;

def checkMonitorBodies($sail; $base):
["single","pair"] | map(
    ("execute_aarch64_instrs_memory_exclusive_" + .) as $name
    | ($sail | functionBody($name)) as $execute
    | require(($execute |
          contains("CreateAccDescExLDST(memop, acqrel, tagchecked)") and
          contains("address = SP_read()") and contains("address = X_read(n, 64)") and
          contains("if AArch64_ExclusiveMonitorsPass(address, dbytes) then {\n              Mem_set(address, dbytes, accdesc) = data;") and
          contains("status : bits(1) = 0b1;") and contains("status = ExclusiveMonitorsStatus()") and
          contains("X_set(s, 32) = ZeroExtend(status, 32)") and
          contains("MemOp_LOAD => {\n          AArch64_SetExclusiveMonitors(address, dbytes);") and
          contains("X_set(t, regsize) = ZeroExtend(data, regsize)") and
          contains("X_set(t2, 64) = Mem_read(address + 8, 8, accdesc)") and
          (contains("PSTATE")|not)); "Изменились эффекты " + $name))
| require(($sail | functionBody("execute_aarch64_instrs_system_monitors") | gsub("^\\s+|\\s+$";"")) ==
      "ClearExclusiveLocal(ProcessorID())"; "Изменился эффект CLREX")
| require(($base | functionBody("AArch64_SetExclusiveMonitors") |
      contains("MarkExclusiveGlobal(memaddrdesc.paddress, ProcessorID(), size)") and
      contains("MarkExclusiveLocal(memaddrdesc.paddress, ProcessorID(), size)") and
      contains("AArch64_MarkExclusiveVA(address, ProcessorID(), size)")); "Изменилась установка резервирования")
| require(($base | functionBody("AArch64_ExclusiveMonitorsPass") |
      contains("if not_bool(AArch64_IsExclusiveVA(address, ProcessorID(), size)) then {\n        return(false)") and
      contains("ClearExclusiveLocal(ProcessorID());")); "Изменилась проверка резервирования")
;

def exclusiveResourceGroups($sail):
[."формы"[] | select(."тип" == "Instruction.Instruction" and
    ((."путь"[2] | IN("ldstexclp","ldstexclr")) or ."операция"=="CLREX"))
 | . as $form
 | ($form."операция"|ascii_downcase) as $op
 | (if $op=="clrex" then "system_monitors"
    elif $form."путь"[2]=="ldstexclp" then "memory_exclusive_pair" else "memory_exclusive_single" end) as $kind
 | decoderClause($sail; "decode_" + $op + "_aarch64_instrs_" + $kind) as $decoder
 | ($form."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $pattern
 | if ($decoder.pattern|length)!=32 or any(range(32); . as $i | $decoder.pattern[$i:$i+1] != "x" and $decoder.pattern[$i:$i+1] != $pattern[$i:$i+1])
   then error("Неверная маска " + $form."путь"[-1]) else . end
 | [."поляКодировки"[]|select(if $op=="clrex" then ."имя"=="CRm" else ."имя"|IN("Rn","Rt","Rt2","Rs","o0","L","size","sz") end)] as $fields
 | if any($fields[]; . as $f | $decoder.body | contains("let " + $f."имя" + " = Slice(__opcode, " + ($f."смещение"|tostring) + ", " + ($f."ширина"|tostring) + ");") | not)
   then error("Неверное поле " + $form."путь"[-1]) else . end
 | if ."операция" == "CLREX" then
     {"путь":."путь", "чтение":[], "запись":[], "память":null, "резервирование":"сбросить-локальное", "NZCV":"сохраняются"}
   else
     (."путь"[2] == "ldstexclp") as $pair
     | INDEX(."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
     | ($bits.L."шаблон" == "1") as $load
     | ($bits.o0."шаблон" == "1") as $ordered
     | (if $pair then 4 * pow(2; $bits.sz."шаблон"|bitNumber)
        else pow(2; $bits.size."шаблон"|bitNumber) end) as $bytes
     | (["Rt"] + (if $pair then ["Rt2"] else [] end)) as $data
     | {"путь":."путь",
        "чтение":(["Rn"] + (if $load then [] else $data end)),
        "запись":(if $load then $data else ["Rs"] end),
        "память":{"направление":(if $load then "чтение" else "условная-запись" end),
                 "байтовНаЭлемент":$bytes,"элементов":($data|length),
                 "упорядочение":(if $ordered then if $load then "acquire" else "release" end else null end)},
        "резервирование":(if $load then "установить" else "проверить" end),
        "NZCV":"сохраняются"}
   end]

| if length!=25 then error("Неполный набор эксклюзивных ресурсов Sail") else . end
| "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/" as $source
| map(."память" as $memory
    | {"формы":[."путь"[-1]],"поляЧтения":."чтение","поляЗаписи":."запись",
       "состояниеЧтения":[],"состояниеЗаписи":[],
       "эксклюзивныйМонитор":{"действие":."резервирование"},
       "источники":[$source+"instrs64.sail",$source+"v8_base.sail"]}
    + (if $memory == null then {} else
        {"поляСтековогоУказателя":["Rn"],
         "эффектПамяти":({"байтов":$memory."байтовНаЭлемент",
           "направление":(if $memory."направление"=="чтение" then "чтение" else "запись" end)}
         + (if $memory."элементов"==2 then {"элементов":2} else {} end)),
         "эксклюзивныйМонитор":({"действие":."резервирование","байтов":($memory."байтовНаЭлемент"*$memory."элементов"),
           "упорядочение":$memory."упорядочение"}
           + (if ."резервирование"=="проверить" then {"полеСтатуса":"Rs","записьУсловна":true} else {} end))}
       end))
| group_by(del(."формы"))
| map(.[0]+{"формы":([.[]."формы"[]]|sort)})
;
