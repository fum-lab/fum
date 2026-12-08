include "эффекты-sail";
include "тела-sail";


def simdPairMemoryResources($source):
    ({
      ldstnapair_offs: {decoder:"no_alloc",mode:"00"},
      ldstpair_off: {decoder:"offset",mode:"10"},
      ldstpair_pre: {decoder:"pre_idx",mode:"11",index:"до-доступа"},
      ldstpair_post: {decoder:"post_idx",mode:"01",index:"после-доступа"}
    }) as $modes
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
          (."путь"[0:2]==["A64","ldst"]) and (."операция"|IN("LDP_fpsimd","STP_fpsimd","LDNP_fpsimd","STNP_fpsimd")))
       | ."путь"[-1] as $name
       | $modes[."путь"[2]] as $mode
       | ($mode.index!=null) as $writeback
       | ($mode.mode=="00") as $nonTemporal
       | (."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $mask
       | ("decode_"+(."операция"|ascii_downcase)+"_aarch64_instrs_memory_pair_simdfp_"+$mode.decoder) as $decoder
       | ($source | functionBody($decoder)) as $decode
       | ("execute_aarch64_instrs_memory_pair_simdfp_"+(if $nonTemporal then "no_alloc" else "post_idx" end)) as $executor
       | ($source | functionBody($executor)) as $body
       | sailPattern($source; $decoder; "LoadStore") as $sailMask
       | (."операция"|startswith("LD")) as $load
       | if ($mask|test("^(00|01|10)10110"+$mode.mode+(if $load then "1" else "0" end)+"x{22}$"))
             and $sailMask[2:]==$mask[2:]
             and all(range(2); . as $i | $sailMask[$i:$i+1]=="x" or $sailMask[$i:$i+1]==$mask[$i:$i+1])
             and ($decode|contains("wback : bool = "+($writeback|tostring)+";")
                  and contains("postindex : bool = "+(($mode.mode=="01")|tostring)+";")
                  and contains("nontemporal : bool = "+($nonTemporal|tostring)+";")
                  and contains("if opc == 0b11 then") and contains("let 'scale = 2 + UInt(opc);")
                  and contains("let 'datasize = (8 << scale);") and contains("LSL(SignExtend(imm7, 64), scale)")
                  and contains("if L == 0b1 then MemOp_LOAD else MemOp_STORE;")
                  and contains($executor+"(datasize, memop, n, nontemporal, offset, postindex, rt_unknown, t, t2, tagchecked, wback)"))
             and ($body|contains("let 'dbytes = DIV(datasize, 8);")
                  and contains("address = SP_read()") and contains("address = X_read(n, 64)")
                  and contains("if not_bool(postindex) then {\n        address = address + offset")
                  and contains("V_read(t, datasize)") and contains("V_read(t2, datasize)")
                  and contains("V_set(t, datasize) = data1") and contains("V_set(t2, datasize) = data2")
                  and contains("Mem_read(address + 0, dbytes, accdesc)") and contains("Mem_read(address + dbytes, dbytes, accdesc)")
                  and contains("Mem_set(address + 0, dbytes, accdesc) = data1")
                  and contains("Mem_set(address + dbytes, dbytes, accdesc) = data2")
                  and contains("if wback then {\n        if postindex then {\n            address = address + offset")
                  and contains("SP_set() = address") and contains("X_set(n, 64) = address"))
          then . else error("Не совпадают кодировка или эффекты парной памяти SIMD: "+$name) end
       | {"формы":[$name],"поляЧтения":(if $load then ["Rn"] else ["Rn","Rt","Rt2"] end),
          "поляЗаписи":((if $load then ["Rt","Rt2"] else [] end)+(if $writeback then ["Rn"] else [] end)),
          "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
          "эффектПамяти":({"направление":(if $load then "чтение" else "запись" end),
                            "байтов":({"00":4,"01":8,"10":16}[$mask[:2]]),"элементов":2}
                         +(if $writeback then {"индексация":$mode.index} else {} end))}]
    | if length==24 then . else error("Неполный набор форм парной памяти SIMD") end;
