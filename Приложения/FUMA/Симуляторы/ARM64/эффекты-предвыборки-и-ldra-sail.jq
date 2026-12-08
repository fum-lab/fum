include "тела-sail";
include "эффекты-sail";

def prefetchAndAuthenticatedMemoryResources($source; $base):
    . as $catalog
    | "aarch64_instrs_memory_" as $prefix
    | {
        loadlit:["literal_general","SignExtend(imm19 @ 0b00, 64)"],
        ldst_unscaled:["single_general_immediate_signed_offset_normal","SignExtend(imm9, 64)"],
        ldst_pos:["single_general_immediate_unsigned","LSL(ZeroExtend(imm12, 64), scale)"],
        ldst_regoff:["single_general_register","if S == 0b1 then scale else 0"],
        ldst_pac:["single_general_immediate_signed_pac","LSL(SignExtend(S10, 64), scale)"]
      } as $modes
    | [$catalog."формы"[] | select(."тип"=="Instruction.Instruction" and
          ."путь"[0:2]==["A64","ldst"] and (."операция"|IN("PRFM_lit","PRFM_reg","PRFUM","PRFM_imm","LDRA")))
      | ."путь"[-1] as $name
      | ."путь"[2] as $mode
      | ($mode=="ldst_pac") as $auth
      | ($mode=="loadlit") as $pc
      | ($mode=="ldst_regoff") as $reg
      | $modes[$mode] as [$suffix,$offset]
      | ("decode_"+(."операция"|ascii_downcase)+"_"+$prefix+$suffix) as $decoder
      | ($source|functionBody($decoder)) as $decode
      | ($decode|capture("(?<name>execute_"+$prefix+"[a-z0-9_]+)\\(").name) as $executor
      | ($source|functionBody($executor)) as $body
      | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
      | sailPattern($source; $decoder; "LoadStore") as $sailMask
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if ($decode|contains($offset)) and
           (if $auth then
               ($sailMask[:8]+$mask[8:9]+$sailMask[9:20]+$mask[20:21]+$sailMask[21:])==$mask
               and ($decode|contains("W == 0b1") and contains("M == 0b0") and contains("S @ imm9"))
               and ($body|contains("AuthDA(address, X_read(31, 64), auth_then_branch)")
                         and contains("AuthDB(address, X_read(31, 64), auth_then_branch)")
                         and contains("address : bits(64) = address + offset;\n    let data : bits(64) = Mem_read(address, 8, accdesc)")
                         and contains("X_set(t, 64) = data") and contains("SP_set() = address") and contains("X_set(n, 64) = address"))
            else ($decode|contains("MemOp_PREFETCH")) and ($body|contains("Prefetch(address, t[4 .. 0])"))
               and all(range(32); . as $i | $sailMask[$i:$i+1]=="x" or $sailMask[$i:$i+1]==$mask[$i:$i+1])
               and (if $pc then $sailMask==$mask and ($body|contains("PC_read() + offset"))
                    elif $reg then $bits.option."шаблон"=="x1x" and ($decode|contains("if [option_name[1]] == 0b0"))
                    else ($decode|contains("wback : bool = false")) end)
            end)
        then . else error("Не совпадают эффекты предвыборки или аутентификации: "+$name) end
      | (if $bits.M."шаблон"=="0" then "DA" else "DB" end) as $key
      | ($auth and $bits.W."шаблон"=="1") as $writeback
      | if $auth and ($base|functionBody("Auth"+$key)|contains("AP"+$key+"KeyHi_EL1[63 .. 0] @ AP"+$key+"KeyLo_EL1[63 .. 0]")|not)
        then error("Не совпадает ключ аутентификации: "+$name) else . end
      | {"формы":[$name],"поляЧтения":(if $pc then [] elif $reg then ["Rn","Rm"] else ["Rn"] end),
         "поляЗаписи":(if $auth then ["Rt"]+(if $writeback then ["Rn"] else [] end) else [] end),
         "состояниеЧтения":(if $pc then ["PC"] elif $auth then ["AP"+$key+"KeyHi_EL1","AP"+$key+"KeyLo_EL1","PSTATE"] else [] end),
         "состояниеЗаписи":[]}
        + (if $pc then {} else {"поляСтековогоУказателя":["Rn"]} end)
        + (if $auth then {"эффектПамяти":({"байтов":8,"направление":"чтение"}
                              +(if $writeback then {"индексация":"до-доступа"} else {} end))} else {} end)]
    | if length==8 then . else error("Неполный набор предвыборки и аутентифицированных загрузок") end;
