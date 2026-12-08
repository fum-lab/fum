include "тела-sail";
include "эксклюзивные-эффекты-sail";

def checkSwpPrimitive($base):
    ($base | functionBody("MemAtomic")) as $atomic
    | ($atomic |
        contains("(memstatus, oldvalue) = PhysMemRead(memaddrdesc, bytes, accdesc, None())") and
        contains("cmpfail : bool = false;") and
        contains("MemAtomicOp_SWP => {\n          newvalue = operand\n      },") and
        contains("PhysMemWrite(memaddrdesc, bytes, accdesc, None(), newvalue)") and
        contains("return(oldvalue)") and
        contains("if memaddrdesc.memattrs.shareability != Shareability_NSH then {\n        ClearExclusiveByAddress(memaddrdesc.paddress, ProcessorID(), 'size)"));

def swpResources($source; $base):
    "aarch64_instrs_memory_atomicops_swp" as $family
    | ($source | functionBody("execute_" + $family)) as $execute
    | if ($base | functionBody("HaveAtomicExt") | contains("return(IsFeatureImplemented(FEAT_LSE))"))
        and checkSwpPrimitive($base)
        and ($execute | contains("CreateAccDescAtomicOp(MemAtomicOp_SWP, acquire, release, tagchecked)")
          and contains("CheckSPAlignment();") and contains("address = SP_read()")
          and contains("address = X_read(n, 64)") and contains("= X_read(s, datasize);")
          and contains("= MemAtomic(address, comparevalue, store_value, accdesc);")
          and contains("X_set(t, regsize) = ZeroExtend(data, regsize)") and (contains("PSTATE")|not))
      then . else error("Не совпадают эффекты атомарного обмена Sail") end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
         ."путь"[0:3]==["A64","ldst","memop"] and (."путь"[-1]|startswith("SWP")))
      | . as $form
      | ("decode_" + ($form."операция"|ascii_downcase) + "_" + $family) as $decoder
      | decoderClause($source; $decoder) as $clause
      | ($source | functionBody($decoder)) as $decode
      | ($form."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $pattern
      | if ($clause.pattern|length)!=32 or any(range(32); . as $i |
           $clause.pattern[$i:$i+1]!="x" and $clause.pattern[$i:$i+1]!=$pattern[$i:$i+1]) or
           ($decode | contains("if not_bool(HaveAtomicExt()) then") and contains("let 'datasize = (8 << UInt(size));")
                     and contains("let acquire : bool = A == 0b1 & Rt != 0b11111;")
                     and contains("let release : bool = R == 0b1;") | not)
        then error("Не совпадает декодирование " + $form."путь"[-1]) else . end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rs"],"поляЗаписи":["Rt"],
         "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
         "эффектПамяти":{"направление":"чтение-и-запись",
                         "байтов":({"00":1,"01":2,"10":4,"11":8}[$pattern[0:2]]),
                         "атомарныйОбмен":{"acquireПриRtНеZR":($pattern[8:9]=="1"),"release":($pattern[9:10]=="1"),"сбросРезервирования":"по-адресу-в-разделяемой-памяти"}}}]
    | if length==16 then . else error("Неполный набор форм SWP") end;
