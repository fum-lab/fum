include "эффекты-sail";

def unaryOperation:
    IN("RBIT_int","REV16_int","REV32_int","REV","CLZ_int","CLS_int","CTZ","CNT","ABS");

. as $catalog
| [."формы"[] | select(logicalForm)] as $logical
| [."формы"[] | select(."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","dpreg","addsub_shift"])] as $addSub
| [."формы"[] | select(."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","dpimm","addsub_imm"])] as $immediate
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpreg","dp_1src"] and (."операция" | unaryOperation))] as $unary
| if ($logical | length) != 16 or ($unary | length) != 17 or ($addSub | length) != 8 or ($immediate | length) != 8
    or (($logical + $unary + $addSub + $immediate) | map(."путь") | unique | length) != 49
  then error("Неполный набор производных ресурсов Sail") else . end
| [
    ($unary | group_by(."операция")[] | .[0]."операция" as $operation
     | {operation:$operation, count:length, effects:(unaryEffects($sail; $operation) | del(."требуетCSSC"))}),
    ($logical[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:logicalEffects($sail; ."операция"; $pattern)}),
    ($addSub[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:addSubShiftEffects($sail; ."операция"; $pattern)}),
    ($immediate[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:addSubImmediateEffects($sail; ."операция"; $pattern)})
  ]
| group_by(.effects)
| map(.[0].effects + {
    "операции": (group_by(.operation) | map({key:.[0].operation,value:(map(.count)|add)}) | from_entries),
    "источники": ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]
  })
| {"схема":"fum.a64-form-resources.1","источник":$catalog."источник","группы":.}
