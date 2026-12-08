include "тела-sail";
include "эффекты-sail";

def systemHintResources($source; $base):
    . as $catalog
    | "aarch64_instrs_system_hints" as $system
    | "aarch64_instrs_integer_pac_" as $pac
    | ($source | sub("function execute_"+$system+" op =";"function execute_"+$system+" (op) =")
               | functionBody("execute_"+$system)) as $body
    | {NOP:"return()",YIELD:"Hint_Yield()",WFE:"Hint_WFE(localtimeout, WFxType_WFE)",
       WFI:"Hint_WFI(localtimeout, WFxType_WFI)",SEV:"SendEvent()",SEVL:"SendEventLocal()",
       ESB:"AArch64_ESBOperation()",CSDB:"ConsumptionOfSpeculativeDataBarrier()"} as $actions
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:3]==["A64","control","hints"])
      | (."путь"[-1]|split("_")[0]) as $name
      | ."операция" as $operation
      | ($name|test("^(PAC|AUT)I[AB](1716|Z|SP)$")) as $pointer
      | select($pointer or $name=="XPACLRI" or $name=="HINT" or ($actions|has($name)))
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | (if $pointer then
          ("decode_"+($operation|ascii_downcase)+"_"+$pac+($operation|ascii_downcase)+"_hint") as $decoder
          | ($source|functionBody($decoder)) as $decode
          | sailPattern($source; $decoder; "BranchExcSys") as $sailMask
          | ($name|endswith("1716")) as $pair
          | ($name|endswith("SP")) as $stack
          | ($operation[-2:]) as $key
          | (if $operation|startswith("AUT") then "Auth" else "AddPAC" end) as $kind
          | ($source|functionBody("execute_"+$pac+($operation|ascii_downcase)+"_dp_1src")) as $execute
          | if all(range(32); . as $i | $sailMask[$i:$i+1]=="x" or $sailMask[$i:$i+1]==$mask[$i:$i+1])
                and ($decode|capture("0b"+$mask[20:27]+" => \\{(?<part>[^}]+)").part
                     | contains(if $pair then "d = 17;\n          n = 16"
                                elif $stack then "d = 30;\n          source_is_sp = true"
                                else "d = 30;\n          n = 31" end))
                and ($execute|contains($kind+$key+"(X_read(d, 64), SP_read()")
                          and contains($kind+$key+"(X_read(d, 64), X_read(n, 64)"))
                and ($base|functionBody($kind+$key)|contains("AP"+$key+"KeyHi_EL1[63 .. 0] @ AP"+$key+"KeyLo_EL1[63 .. 0]"))
             then {"состояниеЧтения":((if $pair then ["X17","X16"] else ["X30"]+(if $stack then ["SP"] else [] end) end)
                       +["PSTATE","AP"+$key+"KeyHi_EL1","AP"+$key+"KeyLo_EL1"]),
                   "состояниеЗаписи":[if $pair then "X17" else "X30" end]}
             else error("Не совпадают эффекты PAuth-подсказки: "+$name) end
        elif $name=="XPACLRI" then
          if ($source|functionBody("decode_xpac_"+$pac+"strip_hint")
                       | contains("let 'd = 30;") and contains("let data : bool = false"))
             and ($source|functionBody("execute_"+$pac+"strip_dp_1src")|contains("X_set(d, 64) = Strip(X_read(d, 64), data)"))
             and ($source|contains("(0b"+$mask+" as __opcode)) if SEE < "))
          then {"состояниеЧтения":["X30","PSTATE"],"состояниеЗаписи":["X30"]}
          else error("Не совпадают эффекты XPACLRI") end
        else
          ("decode_"+($name|ascii_downcase)+"_"+$system) as $decoder
          | ($source|functionBody($decoder)) as $decode
          | (if $name=="HINT" then sailPattern($source; $decoder; "BranchExcSys")==$mask
             else ($source|test("(?m)^function clause __DecodeA64_BranchExcSys [^\\n]*0b"+$mask+
                         " as __opcode[^\\n]*\\n[^}]*"+$decoder+"\\(")) end) as $maskMatches
          | if $maskMatches and ($decode|contains("execute_"+$system+"(op)"))
                and (if $name=="HINT" then ($decode|contains("_ => {\n          EndOfInstruction()"))
                      else ($decode|contains("0b"+$mask[20:27]+" => {")
                                   and contains("op = SystemHintOp_"+$name))
                       and ($body|contains("SystemHintOp_"+$name+" => {") and contains($actions[$name])) end)
             then {"состояниеЧтения":(if $name|IN("WFE","WFI","ESB") then ["PSTATE"] else [] end),
                   "состояниеЗаписи":[]}
             else error("Не совпадают эффекты системной подсказки: "+$name) end
        end)
      + {"формы":[."путь"[-1]],"поляЧтения":[],"поляЗаписи":[],"эффектПодсказки":$name}]
    | if length==22 then . else error("Неполный набор системных подсказок") end;
