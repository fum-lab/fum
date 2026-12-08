include "эффекты-памяти-simd-sail";
include "эффекты-simd-вещественных-свёрток-sail";
include "эффекты-скалярной-арифметики-fp-sail";
include "эффекты-однооперандных-fp-sail";
include "эффекты-условных-и-слитых-fp-sail";
include "эффекты-масштабированных-fp-sail";
include "эффекты-скалярных-преобразований-fp-sail";
include "эффекты-simd-арифметика-sail";
include "эффекты-simd-сравнения-sail";
include "эффекты-simd-сдвигов-sail";
include "эффекты-simd-произведений-sail";
include "эффекты-simd-попарных-sail";
include "эффекты-simd-перестановок-sail";
include "эффекты-simd-таблиц-sail";
include "эффекты-simd-унарных-sail";
include "эффекты-вещественных-asimdmisc-sail";
include "эффекты-скалярных-asisdmisc-sail";
include "эффекты-скалярных-asisdsame-sail";
include "эффекты-выбранных-элементов-simd-sail";
include "эффекты-непосредственных-сдвигов-simd-sail";
include "эффекты-разноширинной-арифметики-simd-sail";
include "эффекты-двухоперандных-fp-simd-sail";
include "эффекты-скалярных-fp16-sail";
include "эффекты-непосредственных-операндов-simd-sail";
include "эффекты-попарных-операций-и-переносов-simd-sail";
include "эффекты-парной-памяти-simd-sail";
include "эффекты-aes-sha-sail";
include "эффекты-оставшейся-арифметики-simd-sail";
include "эффекты-литеральных-simd-и-ldapr-sail";
include "эффекты-предвыборки-и-ldra-sail";
include "эффекты-системных-подсказок-sail";
include "эффекты-оставшихся-системных-форм-sail";
include "эффекты-simd-ширины-sail";
include "эффекты-simd-знаковых-sail";
include "эффекты-simd-накопления-sail";
include "эффекты-simd-свёрток-sail";
include "эффекты-simd-sail";
include "эффекты-sail";
include "эксклюзивные-эффекты-sail";
include "эффекты-rcpc-sail";
include "эффекты-swp-sail";

def unaryOperation:
    IN("RBIT_int","REV16_int","REV32_int","REV","CLZ_int","CLS_int","CTZ","CNT","ABS");

. as $catalog
| ([($catalog | atomicMemoryResources($sail; $sailBase; "SWP")),
  (("LDADD","LDCLR","LDEOR","LDSET","LDSMAX","LDSMIN","LDUMAX","LDUMIN") as $name | $catalog | atomicMemoryResources($sail; $sailBase; $name))] | add) as $atomicGroups
| ($catalog | rcpcResourceGroups($sail; $sailBase)) as $rcpcGroups
| checkMonitorBodies($sail; $sailBase) | $catalog
| [."формы"[] | select(logicalForm)] as $logical
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpimm","log_imm"])] as $logicalImmediate
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpimm","movewide"])] as $moveWide
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpimm","bitfield"])] as $bitfield
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","dpreg"] and (."путь"[2] | IN("dp_2src","dp_3src")) and
     (."операция" | IN("UDIV","SDIV","MADD","MSUB","SMADDL","SMSUBL","UMADDL","UMSUBL","SMULH","UMULH")))] as $multiplyDivide
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","dpreg"] and (."путь"[2] | IN("condsel","condcmp_reg","condcmp_imm")))] as $conditional
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     (."путь"[0:3] | IN(["A64","dpreg","addsub_shift"], ["A64","dpimm","addsub_imm"],
                         ["A64","dpreg","addsub_ext"], ["A64","dpreg","addsub_carry"])))] as $arithmetic
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpreg","dp_1src"] and (."операция" | unaryOperation))] as $unary
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","ldst"] and (."путь"[2] | IN("ldst_pos","ldst_immpre","ldst_immpost")) and
     (."операция" | IN("STRB_imm","LDRB_imm","LDRSB_imm","STRH_imm","LDRH_imm","LDRSH_imm",
                        "STR_imm_gen","LDR_imm_gen","LDRSW_imm")))] as $immediateMemory
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","ldst"] and
     (if ."путь"[2] == "ldst_unscaled" then
         ."операция" | IN("LDURB","LDURH","LDURSB","LDURSH","LDURSW","LDUR_gen","STURB","STURH","STUR_gen")
      elif ."путь"[2] == "ldst_regoff" then
         ."операция" | IN("STRB_reg","LDRB_reg","LDRSB_reg","STRH_reg","LDRH_reg","LDRSH_reg",
                           "STR_reg_gen","LDR_reg_gen","LDRSW_reg")
      elif ."путь"[2] == "ldst_unpriv" then
         ."операция" | IN("LDTR","LDTRB","LDTRH","LDTRSB","LDTRSH","LDTRSW","STTR","STTRB","STTRH")
      else false end))] as $otherMemory
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","ldst","loadlit"] and (."операция" | IN("LDR_lit_gen","LDRSW_lit")))] as $literalMemory
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","ldst"] and (."путь"[2] | IN("ldstnapair_offs","ldstpair_off","ldstpair_pre","ldstpair_post")) and
     (."операция" | IN("LDP_gen","STP_gen","LDPSW","LDNP_gen","STNP_gen")))] as $pairMemory
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","control"] and
     (."операция" | IN("B_uncond","BL","B_cond","BC_cond","CBZ","CBNZ","TBZ","TBNZ")))] as $directBranches
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","control","branch_reg"] and
     (."операция" | IN("BR","BLR","RET","BRA","BLRA","RETA")))] as $registerBranches
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","control","branch_reg"] and
     (."операция" | IN("DRPS","ERET","ERETA")))] as $exceptionReturns
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpimm","pcreladdr"] and
     (."операция" | IN("ADR","ADRP")))] as $pcRelativeAddresses
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpreg","dp_2src"] and
     (."операция" | IN("LSLV","LSRV","ASRV","RORV")))] as $variableShifts
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpreg","dp_2src"] and
     (."операция" | IN("CRC32","CRC32C")))] as $crc
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","dpimm","extract"] and ."операция" == "EXTR")] as $extract
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","dpreg"] and (."путь"[2:3] + [."операция"] | IN(["rmif","RMIF"],["setf","SETF"])))] as $flagManipulation
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:2] == ["A64","dpreg"] and (."путь"[2] | IN("dp_1src","dp_2src")) and
     (."операция" | IN("PACGA","PACIA","PACIB","PACDA","PACDB","AUTIA","AUTIB","AUTDA","AUTDB","XPAC")))] as $pointerAuthentication
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","ldst","ldstord"])] as $orderedMemory
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","ldst","comswap"])] as $compareSwap
| [."формы"[] | select(."тип" == "Instruction.Instruction" and
     ."путь"[0:3] == ["A64","ldst","comswappr"] and ."операция" == "CASP")] as $compareSwapPair
| if ($immediateMemory | group_by(."путь"[2]) | map(length)) != [13,13,13]
    or ($otherMemory | group_by(."путь"[2]) | map(length)) != [17,13,13] or ($literalMemory | length) != 3
    or ($pairMemory | group_by(."путь"[2]) | map(length)) != [4,5,5,5]
    or ($directBranches | group_by(."путь"[2]) | map(length)) != [2,4,2,2] or ($logical | length) != 16 or ($logicalImmediate | length) != 8 or ($moveWide | length) != 6 or ($bitfield | length) != 6
    or ($conditional | group_by(."путь"[2]) | map(length)) != [4,4,8]
    or ($multiplyDivide | length) != 14 or ($unary | length) != 17 or ($arithmetic | group_by(."путь"[2]) | map(length)) != [8,8,8,8]
    or ($registerBranches | group_by(."операция") | map(length)) != [1,4,1,4,1,2]
    or ($exceptionReturns | group_by(."операция") | map(length)) != [1,1,2]
    or ($pcRelativeAddresses | group_by(."операция") | map(length)) != [1,1]
    or ($variableShifts | group_by(."операция") | map(length)) != [2,2,2,2]
    or ($crc | group_by(."операция") | map(length)) != [4,4]
    or ($extract | length) != 2
    or ($orderedMemory | length) != 16
    or ($compareSwap | length) != 16
    or ($compareSwapPair | length) != 8
    or ($pointerAuthentication | group_by(."путь"[2]) | map(length)) != [18,1]
    or ($flagManipulation | group_by(."операция") | map(length)) != [1,2]
    or (($logical + $logicalImmediate + $moveWide + $bitfield + $multiplyDivide + $conditional + $unary + $arithmetic + $immediateMemory + $otherMemory + $pairMemory + $literalMemory + $directBranches + $registerBranches + $exceptionReturns + $pcRelativeAddresses + $variableShifts + $crc + $extract + $flagManipulation + $pointerAuthentication + $orderedMemory + $compareSwap + $compareSwapPair) | map(."путь") | unique | length) != 328
  then error("Неполный набор производных ресурсов Sail") else . end
| [
    ($unary | group_by(."операция")[] | .[0]."операция" as $operation
     | {operation:$operation, count:length, effects:(unaryEffects($sail; $operation) | del(."требуетCSSC"))}),
    ($logical[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:logicalEffects($sail; ."операция"; $pattern)}),
    ($logicalImmediate[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:logicalImmediateEffects($sail; ."операция"; $pattern)}),
    ($moveWide[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:moveWideEffects($sail; ."операция"; $pattern)}),
    ($bitfield[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:bitfieldEffects($sail; ."операция"; $pattern)}),
    ($conditional[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:conditionalEffects($sail; $sailBase; ."операция"; $pattern; ."путь"[2]), shared:true}),
    ($multiplyDivide[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:multiplyDivideEffects($sail; ."операция"; $pattern)}),
    (($immediateMemory + $otherMemory)[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:scalarMemoryEffects($sail; $sailBase; ."операция"; $pattern; ."путь"[2]), shared:(."путь"[2] | IN("ldst_regoff","ldst_unpriv"))}),
    ($literalMemory[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:literalMemoryEffects($sail; ."операция"; $pattern)}),
    ($pairMemory[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:pairMemoryEffects($sail; ."операция"; $pattern; ."путь"[2])}),
    ($directBranches[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:directBranchEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($registerBranches[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:registerBranchEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($exceptionReturns[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:exceptionReturnEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($pcRelativeAddresses[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:pcRelativeAddressEffects($sail; ."операция"; $pattern)}),
    ($variableShifts[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:variableShiftEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($compareSwapPair[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:compareSwapPairEffects($sail; $sailBase; $pattern), shared:true}),
    ($compareSwap[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:compareSwapEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($orderedMemory[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:orderedMemoryEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($pointerAuthentication[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:pointerAuthenticationEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($flagManipulation[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:flagManipulationEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($extract[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:extractEffects($sail; $pattern)}),
    ($crc[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {form:."путь"[-1], effects:crcEffects($sail; $sailBase; ."операция"; $pattern), shared:true}),
    ($arithmetic[] | (."поляКодировки" | sort_by(-."смещение") | map(."шаблон") | join("")) as $pattern
     | {operation:."операция", count:1, effects:addSubEffects($sail; ."операция"; $pattern; ."путь"[2])})
  ]
| group_by([.effects, (.shared == true), has("form")])
| map(.[0].effects + (if .[0] | has("form") then {"формы": (map(.form) | sort)} else {
    "операции": (group_by(.operation) | map({key:.[0].operation,value:(map(.count)|add)}) | from_entries)
  } end) + {
    "источники": (["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]
      + (if any(.[]; .shared == true) then
           ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]
         else [] end))
  })
| . + ($catalog | exclusiveResourceGroups($sail))
| . + $rcpcGroups
| . + ($atomicGroups | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorLogicalResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorArithmeticResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]))
| . + ($catalog | vectorComparisonResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]))
| . + ($catalog | vectorShiftResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorProductResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorPairResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorPermuteResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorTableResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorUnaryResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorWidthChangeResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorSignedUnaryResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorAccumulateResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorReduceResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorFPReduceResources($sail; $sailBase) | map(."источники" = ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail", "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarFPBinaryResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarFPUnaryResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorFPMiscResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarMiscResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarSameResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | [elementResources($sail)[]] | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | [immediateShiftResources($sail)[]] | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorDisparateResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorBinaryFPResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | [scalarHalfResources($sail)[]] | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorImmediateResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | [pairAndTransferResources($sail; $sailBase)[]] | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | simdPairMemoryResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | vectorCryptoResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | remainingArithmeticResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | literalSIMDAndBaseRcpcResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | prefetchAndAuthenticatedMemoryResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | systemHintResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | controlResources($sail) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarFPControlResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarScaledFPResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | scalarConversionResources($sail; $sailBase) | map(."источники" = [
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail",
  "https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/v8_base.sail"]))
| . + ($catalog | simdRegisterMemoryResources($sail) | map(."источники" = ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]))
| . + ($catalog | simdLaneResources($sail) | map(."источники" = ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]))
| . + ($catalog | simdMultipleResources($sail) | map(."источники" = ["https://github.com/rems-project/sail-arm/blob/329d5009fe33afcf6fa2cda0e52c1c1ed3d8a1d8/arm-v9.4-a/src/instrs64.sail"]))
| {"схема":"fum.a64-form-resources.1","источник":$catalog."источник","группы":.}
