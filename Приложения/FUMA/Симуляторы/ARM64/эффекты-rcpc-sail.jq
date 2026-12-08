include "эксклюзивные-эффекты-sail";
include "тела-sail";

def rcpcEffects($source; $form):
    $form."операция" as $operation
    | "aarch64_instrs_memory_single_general_immediate_signed_offset_lda_stl" as $family
    | ("decode_" + ($operation|ascii_downcase) + "_" + $family) as $decoder
    | decoderClause($source; $decoder) as $clause
    | ($source | functionBody($decoder)) as $decode
    | ($form."поляКодировки"|sort_by(-."смещение")|map(."шаблон")|join("")) as $pattern
    | if ($clause.pattern|length)!=32 or any(range(32); . as $i |
         $clause.pattern[$i:$i+1]!="x" and $clause.pattern[$i:$i+1]!=$pattern[$i:$i+1])
      then error("Неверная маска " + $form."путь"[-1]) else . end
    | if ($decode|contains("wback : bool = false;") and contains("let postindex : bool = false;")
         and contains("SignExtend(imm9, 64)") and contains("let 'n = UInt(Rn);")
         and contains("let 't = UInt(Rt);") and contains("let 'datasize = (8 << scale);") | not)
       or ($clause.body|contains("let imm9 = Slice(__opcode, 12, 9);") and
                          contains("let Rt = Slice(__opcode, 0, 5);") and
                          contains("let Rn = Slice(__opcode, 5, 5);") | not)
      then error("Неверное декодирование " + $form."путь"[-1]) else . end
    | ($operation|startswith("LD")) as $load
    | {"поляЧтения": (if $load then ["Rn"] else ["Rn","Rt"] end),
       "поляЗаписи": (if $load then ["Rt"] else [] end),
       "поляСтековогоУказателя":["Rn"],"состояниеЧтения":[],"состояниеЗаписи":[],
       "эффектПамяти":({"направление":(if $load then "чтение" else "запись" end),
                       "байтов":({"00":1,"01":2,"10":4,"11":8}[$pattern[0:2]]),
                       "упорядочение":(if $load then {"вид":"acquire","ограниченное":false,"модель":"RCpc"}
                                      else {"вид":"release","ограниченное":false} end),
                       "полеЗнаковогоСмещения":"imm9"}
                          + (if $load then {"расширение":(if $operation|test("^LDAPURS") then "знаковое" else "нулевое" end)}
                             else {} end))};

def checkRcpcBodies($source; $base):
    ($source | functionBody("execute_aarch64_instrs_memory_single_general_immediate_signed_offset_lda_stl")) as $execute
    | ($base | sub("function CreateAccDescLDAcqPC tagchecked ="; "function CreateAccDescLDAcqPC (tagchecked) =") | functionBody("CreateAccDescLDAcqPC")) as $acquire
    | ($base | functionBody("CreateAccDescAcqRel")) as $release
    | if ($execute |
        contains("if memop == MemOp_LOAD then {\n        accdesc = CreateAccDescLDAcqPC(tagchecked)") and
        contains("else if memop == MemOp_STORE then {\n        accdesc = CreateAccDescAcqRel(memop, tagchecked)") and
        contains("address = address + offset") and
        contains("data = X_read(t, datasize)") and contains("Mem_set(address, DIV(datasize, 8), accdesc) = data") and
        contains("Mem_read(address, DIV(datasize, 8), accdesc)") and
        contains("X_set(t, regsize) = SignExtend(data, regsize)") and
        contains("X_set(t, regsize) = ZeroExtend(data, regsize)") and (contains("PSTATE")|not))
      and ($acquire|contains("accdesc.acqpc = true;") and contains("accdesc.read = true;") and (contains("accdesc.acqsc")|not))
      and ($release|contains("accdesc.relsc = memop == MemOp_STORE;") and contains("accdesc.write = memop == MemOp_STORE;"))
      then . else error("Не совпадают эффекты acquire RCpc или release Sail") end;


def rcpcResourceGroups($sail; $base):
checkRcpcBodies($sail; $base) |
[."формы"[] | select(."тип"=="Instruction.Instruction" and ."путь"[0:3]==["A64","ldst","ldapstl_unscaled"])
 | . as $form | {"формы":[."путь"[-1]]} + rcpcEffects($sail; $form)]
| if length!=13 then error("Неполный набор RCpc2") else . end
| map(."источники" = ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
                       "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]);
