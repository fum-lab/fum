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

def simdLaneResources($source):
    "aarch64_instrs_memory_vector_single_" as $family
    | ($source | functionBody("execute_"+$family+"no_wb")) as $body
    | if ($body | contains("let 'ebytes = DIV(esize, 8)")
          and contains("Mem_read(address + offs, ebytes, accdesc)")
          and contains("Mem_set(address + offs, ebytes, accdesc) = Elem_read(rval, index, esize)")
          and contains("rval = V_read(t, 128)") and contains("V_set(t, 128) = rval")
          and contains("V_set(t, datasize) = Replicate(element, DIV(datasize, esize))")
          and contains("offs = offs + ebytes") and contains("t = MOD(t + 1, 32)")
          and contains("if m != 31 then") and contains("offs = X_read(m, 64)")
          and contains("CheckSPAlignment()") and contains("SP_set() = address + offs")
          and contains("X_set(n, 64) = address + offs"))
      then . else error("Не совпадают эффекты постиндексации элементов SIMD Sail") end
    | {"B":["00","x","xx",1],"H":["01","x","x0",2],"S":["10","x","00",4],
       "D":["10","0","01",8],"R":["11","0","xx",null]} as $kinds
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and ."путь"[0:2]==["A64","ldst"] and
          (."путь"[2]|IN("asisdlso","asisdlsop")) and (."путь"[-1]|test("^(LD|ST)[1-4]")))
      | (."путь"[-1]|capture("^(?<op>(LD|ST)[1-4]R?)_asisdlsop?_(?<kind>[BHSDR])X?(?<count>[1-4])(?:_(?<mode>[ri]?).*)?$")) as $form
      | ($form.op|startswith("LD")) as $load
      | ($form.kind=="R") as $replicate
      | (."путь"[2]=="asisdlsop") as $writeback
      | ($writeback and $form.mode=="r") as $register
      | ($form.count|tonumber) as $count
      | $kinds[$form.kind] as [$opHigh,$s,$size,$bytes]
      | (."операция"|ascii_downcase) as $operation
      | ($source | functionBody("decode_"+$operation+"_"+$family+(if $writeback then "post_inc" else "no_wb" end))) as $decode
      | INDEX(."поляКодировки"[]|select(."имя"!=null); ."имя") as $bits
      | if ($decode|contains("let wback : bool = "+($writeback|tostring)) and contains("UInt([opcode[0]] @ R) + 1")
            and contains("scale = UInt(size)") and contains("let 'esize = (8 << scale)")
            and contains("if L == 0b1 then MemOp_LOAD else MemOp_STORE"))
           and $bits.op1."шаблон"=="1" and $bits.L."шаблон"==(if $load then "1" else "0" end)
           and $bits.R."шаблон"==(if $count%2==0 then "1" else "0" end)
           and $bits.opcode."шаблон"==($opHigh+(if $count>2 then "1" else "0" end))
           and $bits.S."шаблон"==$s and $bits.size."шаблон"==$size
           and (if $writeback then $bits.Rm."шаблон"==(if $register then "xxxxx" else "11111" end)
                else $bits.Rm==null and $bits.o2."шаблон"=="0" end)
        then . else error("Не совпадает постиндексная форма элементов SIMD: "+."путь"[-1]) end
      | {"формы":[."путь"[-1]],"поляЧтения":(["Rn"] +
          (if $register then ["Rm"] else [] end) + (if $replicate then [] else ["Rt"] end)),
         "поляЗаписи":((if $load then ["Rt"] else [] end)+(if $writeback then ["Rn"] else [] end)),
         "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
         "эффектСтруктурыSIMD":({"направление":(if $load then "чтение" else "запись" end),
           "регистров":$count,"первыйРегистр":"Rt","поМодулю":32,
           "элемент":(if $replicate then "репликация" else "полоса" end)}
           + (if $writeback then {"индексация":"после-доступа",
                 "смещение":(if $register then "Rm" else "размер-структуры" end)} else {} end)
           + if $replicate then {"полеРазмера":"size","байтовПоРазмеру":[1,2,4,8]} else {"байтовНаРегистр":$bytes} end)}]
    | if length==108 then . else error("Неполный набор форм элементов SIMD") end;
