include "тела-sail";

def simdRegisterMemoryResources($source):
    "aarch64_instrs_memory_single_simdfp_" as $prefix
    | {"pos":"immediate_unsigned","immpre":"immediate_signed_pre_idx","immpost":"immediate_signed_post_idx",
       "unscaled":"immediate_signed_offset_normal","regoff":"register"} as $suffixes
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and ."путь"[0:2]==["A64","ldst"] and
          (."путь"[-1]|test("^((LDR|STR)_[BHQSD]_ldst_(pos|immpre|immpost)|(LDUR|STUR)_[BHQSD]_ldst_unscaled|(LDR|STR)_(BL|[HQSD])_ldst_regoff)$")))
      | (."путь"[-1]|split("_")) as [$op,$kind,$ldst,$mode]
      | ($op|startswith("LD")) as $load
      | ($mode|IN("immpre","immpost")) as $writeback
      | (if $mode|IN("pos","immpre") then "immpost" else $mode end) as $execution
      | (if $mode=="regoff" then "_reg" elif $mode=="unscaled" then "" else "_imm" end) as $qualifier
      | ($source | functionBody("decode_"+($op|ascii_downcase)+$qualifier+"_fpsimd_"+$prefix+$suffixes[$mode])) as $decode
      | ($source | functionBody("execute_"+$prefix+$suffixes[$execution])) as $body
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | {"B":["00","0",1],"BL":["00","0",1],"H":["01","0",2],"S":["10","0",4],"D":["11","0",8],"Q":["00","1",16]}[$kind] as [$size,$high,$bytes]
      | if ($decode|contains("UInt([opc[1]] @ size)") and contains("MemOp_LOAD else MemOp_STORE")
            and contains("let wback : bool = "+($writeback|tostring))
            and contains("let postindex : bool = "+(($mode=="immpost")|tostring))
            and contains(if $mode=="pos" then "LSL(ZeroExtend(imm12, 64), scale)"
                         elif $mode=="regoff" then "if S == 0b1 then scale else 0"
                         else "SignExtend(imm9, 64)" end))
           and ($body|contains("CreateAccDescASIMD") and contains("CheckSPAlignment()")
             and contains("Mem_set(address, DIV(datasize, 8), accdesc)")
             and contains("Mem_read(address, DIV(datasize, 8), accdesc)")
             and contains("V_read(t, datasize)") and contains("V_set(t, datasize)")
             and contains("if wback then") and contains("X_set(n, 64) = address"))
           and $bits.size."шаблон"==$size and $bits.VR."шаблон"=="1"
           and $bits.opc."шаблон"==($high + if $load then "1" else "0" end)
        then . else error("Не совпадают эффекты памяти SIMD Sail: "+."путь"[-1]) end
      | {"формы":[."путь"[-1]],
         "поляЧтения":(["Rn"] + (if $mode=="regoff" then ["Rm"] else [] end) + (if $load then [] else ["Rt"] end)),
         "поляЗаписи":((if $load then ["Rt"] else [] end) + (if $writeback then ["Rn"] else [] end)),
         "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
         "эффектПамяти":({"байтов":$bytes,"направление":(if $load then "чтение" else "запись" end)}
           + if $writeback then {"индексация":(if $mode=="immpre" then "до-доступа" else "после-доступа" end)} else {} end)}]
    | if length==50 then . else error("Неполный набор форм памяти SIMD") end;
