include "тела-sail";
include "эксклюзивные-эффекты-sail";

def checkAtomicPrimitive($base; $operation; $value):
    ($base | functionBody("MemAtomic")) as $atomic
    | ($atomic |
        contains("(memstatus, oldvalue) = PhysMemRead(memaddrdesc, bytes, accdesc, None())") and
        contains("cmpfail : bool = false;") and
        contains($operation + " => {\n          newvalue = " + $value + "\n      },") and
        contains("PhysMemWrite(memaddrdesc, bytes, accdesc, None(), newvalue)") and
        contains("return(oldvalue)") and
        contains("if memaddrdesc.memattrs.shareability != Shareability_NSH then {\n        ClearExclusiveByAddress(memaddrdesc.paddress, ProcessorID(), 'size)"));

def atomicMemoryResources($source; $base; $mnemonic):
    {
      SWP: [null, "SWP", "operand"],
      LDADD: ["000", "ADD", "oldvalue + operand"],
      LDCLR: ["001", "BIC", "oldvalue & not_vec(operand)"],
      LDEOR: ["010", "EOR", "EOR(oldvalue, operand)"],
      LDSET: ["011", "ORR", "oldvalue | operand"],
      LDSMAX: ["100", "SMAX", "Max(SInt(oldvalue), SInt(operand))['size - 1 .. 0]"],
      LDSMIN: ["101", "SMIN", "Min(SInt(oldvalue), SInt(operand))['size - 1 .. 0]"],
      LDUMAX: ["110", "UMAX", "Max(UInt(oldvalue), UInt(operand))['size - 1 .. 0]"],
      LDUMIN: ["111", "UMIN", "Min(UInt(oldvalue), UInt(operand))['size - 1 .. 0]"]
    }[$mnemonic] as [$opc, $operator, $value]
    | ($opc == null) as $swap
    | (if $swap then "swp" else "ld" end) as $suffix
    | ("aarch64_instrs_memory_atomicops_" + $suffix) as $family
    | ("MemAtomicOp_" + $operator) as $operation
    | (if $swap then "атомарныйОбмен"
       elif $operator == "ADD" then "атомарноеСложение"
       else "атомарноеПреобразование" end) as $effect
    | ($source | functionBody("execute_" + $family)) as $execute
    | if ($base | functionBody("HaveAtomicExt") | contains("return(IsFeatureImplemented(FEAT_LSE))"))
        and checkAtomicPrimitive($base; $operation; $value)
        and ($execute | contains("CreateAccDescAtomicOp(" + (if $swap then $operation else "op" end) + ", acquire, release, tagchecked)")
          and contains("CheckSPAlignment();") and contains("address = SP_read()")
          and contains("address = X_read(n, 64)") and contains("= X_read(s, datasize);")
          and contains("= MemAtomic(address, comparevalue, " + (if $swap then "store_value" else "value_name" end) + ", accdesc);")
          and ($swap or contains("if t != 31 then"))
          and contains("X_set(t, regsize) = ZeroExtend(data, regsize)") and (contains("PSTATE")|not))
      then . else error("Не совпадают атомарные эффекты Sail: " + $mnemonic) end
    | [."формы"[] | select(."тип"=="Instruction.Instruction" and
         ."путь"[0:3]==["A64","ldst","memop"] and (."путь"[-1]|startswith($mnemonic)))
      | . as $form
      | ("decode_" + ($form."операция"|ascii_downcase) + "_" + $family) as $decoder
      | decoderClause($source; $decoder) as $clause
      | ($source | functionBody($decoder)) as $decode
      | ($form."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $pattern
      | if ($clause.pattern|length)!=32 or ($swap|not) and $pattern[17:20]!=$opc or any(range(32); . as $i |
           $clause.pattern[$i:$i+1]!="x" and $clause.pattern[$i:$i+1]!=$pattern[$i:$i+1]) or
           ($decode | contains("if not_bool(HaveAtomicExt()) then") and contains("let 'datasize = (8 << UInt(size));")
                     and contains("let acquire : bool = A == 0b1 & Rt != 0b11111;")
                     and contains("let release : bool = R == 0b1;")
                     and ($swap or contains("0b" + $opc + " => {\n          op = " + $operation + "\n      }")) | not)
        then error("Не совпадает декодирование " + $form."путь"[-1]) else . end
      | {"формы":[."путь"[-1]],"поляЧтения":["Rn","Rs"],"поляЗаписи":["Rt"],
         "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
         "эффектПамяти":{"направление":"чтение-и-запись",
                         "байтов":({"00":1,"01":2,"10":4,"11":8}[$pattern[0:2]]),
                         ($effect):({"acquireПриRtНеZR":($pattern[8:9]=="1"),"release":($pattern[9:10]=="1"),"сбросРезервирования":"по-адресу-в-разделяемой-памяти"} + (if $effect == "атомарноеПреобразование" then {"операция":$operator} else {} end))} } ]
    | if length==16 then . else error("Неполный набор форм " + $mnemonic) end;
