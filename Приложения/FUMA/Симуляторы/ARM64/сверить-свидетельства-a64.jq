# Формы поступают на stdin, каталог регистров и свидетельства — через --slurpfile.
include "кодировка-a64" {search:"./"};
include "поток-графов-a64" {search:"./"};
def simdRegisterMemoryForm:
    ."путь" as $path
    | $path[0:2] == ["A64","ldst"]
      and ($path[-1] | test("^((LDR|STR)_[BHQSD]_ldst_(pos|immpre|immpost)|(LDUR|STUR)_[BHQSD]_ldst_unscaled|(LDR|STR)_(BL|[BHQSD])_ldst_regoff)$"));

def checkSimdRegisterMemoryResources($form; $resources):
    if $form | simdRegisterMemoryForm then
      INDEX($form."поляКодировки"[] | select(."имя" != null); ."имя") as $bits
      | $form."путь"[2] as $mode
      | ($bits.opc."шаблон" | endswith("1")) as $load
      | ($mode | IN("ldst_immpre","ldst_immpost")) as $writeback
      | {"0000":1,"0001":1,"0010":16,"0011":16,"0100":2,"0101":2,
         "1000":4,"1001":4,"1100":8,"1101":8}[$bits.size."шаблон" + $bits.opc."шаблон"] as $width
      | $width != null and $bits.VR."шаблон" == "1"
        and $resources."эффектПамяти" == ({"байтов":$width,"направление":(if $load then "чтение" else "запись" end)}
              + if $writeback then {"индексация":(if $mode == "ldst_immpre" then "до-доступа" else "после-доступа" end)} else {} end)
        and $resources."поляЧтения" == (["Rn"] + (if $mode == "ldst_regoff" then ["Rm"] else [] end) + (if $load then [] else ["Rt"] end))
        and $resources."поляЗаписи" == ((if $load then ["Rt"] else [] end) + (if $writeback then ["Rn"] else [] end))
        and $resources."поляСтековогоУказателя" == ["Rn"]
        and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
    else true end;

def simdPairMemoryForm:
    ."путь" as $path
    | $path[0:2] == ["A64","ldst"]
      and ($path[-1] | test("^(LD|ST)(P_[SDQ]_ldstpair_(off|post|pre)|NP_[SDQ]_ldstnapair_offs)$"));

def checkSimdPairMemoryResources($form; $resources):
    if $form | simdPairMemoryForm then
      INDEX($form."поляКодировки"[] | select(."имя" != null); ."имя") as $bits
      | $form."путь"[2] as $mode
      | ($bits.L."шаблон" == "1") as $load
      | {"00":4,"01":8,"10":16}[$bits.opc."шаблон"] as $width
      | {"ldstpair_pre":"до-доступа","ldstpair_post":"после-доступа"}[$mode] as $index
      | $width != null and $bits.VR."шаблон" == "1"
        and $resources."эффектПамяти" == ({"байтов":$width,"элементов":2,
              "направление":(if $load then "чтение" else "запись" end)}
              + if $index != null then {"индексация":$index} else {} end)
        and $resources."поляЧтения" == (if $load then ["Rn"] else ["Rn","Rt","Rt2"] end)
        and $resources."поляЗаписи" == ((if $load then ["Rt","Rt2"] else [] end)
              + if $index != null then ["Rn"] else [] end)
        and $resources."поляСтековогоУказателя" == ["Rn"]
        and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
    else true end;

def simdLiteralMemoryForm:
    ."путь"[0:3]==["A64","ldst","loadlit"] and (."путь"[-1]|test("^LDR_[SDQ]_loadlit$"));

def baseRcpcMemoryForm:
    ."путь"[0:3]==["A64","ldst","memop"] and (."операция"|IN("LDAPR","LDAPRB","LDAPRH"));

def checkSimdLiteralMemoryResources($form; $resources):
    if $form | simdLiteralMemoryForm then
        INDEX($form."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
        | {"00":4,"01":8,"10":16}[$bits.opc."шаблон"] as $width
        | $width != null and $bits.imm19."смещение"==5 and $bits.imm19."ширина"==19
          and $resources."эффектПамяти" == {"направление":"чтение","байтов":$width}
          and $resources."поляЧтения" == [] and $resources."поляЗаписи" == ["Rt"]
          and $resources."состояниеЧтения" == ["PC"] and $resources."состояниеЗаписи" == []
          and ($resources."поляСтековогоУказателя" // [])==[] and $resources."полеСтековогоУказателя"==null
    else true end;

def checkPrefetchAndAuthenticatedMemoryResources($form; $resources):
    if $form."путь"[0:3]==["A64","ldst","ldst_pac"] and $form."операция"=="LDRA" then
        INDEX($form."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
        | (if $bits.M."шаблон"=="0" then "DA" else "DB" end) as $key
        | ($bits.W."шаблон"=="1") as $writeback
        | ($bits.M."шаблон"|IN("0","1")) and ($bits.W."шаблон"|IN("0","1"))
          and $resources."эффектПамяти"==({"байтов":8,"направление":"чтение"}
                    +(if $writeback then {"индексация":"до-доступа"} else {} end))
          and $resources."поляЧтения"==["Rn"]
          and $resources."поляЗаписи"==(["Rt"]+(if $writeback then ["Rn"] else [] end))
          and $resources."поляСтековогоУказателя"==["Rn"]
          and $resources."состояниеЧтения"==["AP"+$key+"KeyHi_EL1","AP"+$key+"KeyLo_EL1","PSTATE"]
          and $resources."состояниеЗаписи"==[]
    elif $form."путь"[0:2]==["A64","ldst"] and ($form."операция"|IN("PRFM_lit","PRFM_reg","PRFUM","PRFM_imm")) then
        ($form."операция"=="PRFM_lit") as $literal
        | $resources."поляЧтения"==(if $literal then [] elif $form."операция"=="PRFM_reg" then ["Rn","Rm"] else ["Rn"] end)
          and $resources."поляЗаписи"==[] and ($resources|has("эффектПамяти")|not)
          and ($resources."поляСтековогоУказателя" // [])==(if $literal then [] else ["Rn"] end)
          and $resources."полеСтековогоУказателя"==null
          and $resources."состояниеЧтения"==(if $literal then ["PC"] else [] end)
          and $resources."состояниеЗаписи"==[]
    else true end;

def checkSystemHintResources($form; $resources):
    ($form."путь"[-1]|split("_")[0]) as $name
    | if $form."путь"[0:3]==["A64","control","hints"] and
           ($name|test("^(NOP|YIELD|WFE|WFI|SEV|SEVL|ESB|CSDB|HINT|XPACLRI|(PAC|AUT)I[AB](1716|Z|SP))$")) then
        ($name|endswith("1716")) as $pair
        | ($name|endswith("SP")) as $stack
        | ($name|test("^(PAC|AUT)")) as $pointer
        | ("AP"+$form."операция"[-2:]) as $key
        | $resources."эффектПодсказки"==$name and $resources."поляЧтения"==[] and $resources."поляЗаписи"==[]
          and $resources."состояниеЧтения"==(if $pointer then
               (if $pair then ["X17","X16"] else ["X30"]+(if $stack then ["SP"] else [] end) end)
                +["PSTATE",$key+"KeyHi_EL1",$key+"KeyLo_EL1"]
             elif $name=="XPACLRI" then ["X30","PSTATE"]
             elif $name|IN("WFE","WFI","ESB") then ["PSTATE"] else [] end)
          and $resources."состояниеЗаписи"==(if $pair then ["X17"]
             elif $pointer or $name=="XPACLRI" then ["X30"] else [] end)
    else $resources."эффектПодсказки"==null end;

def checkControlResources($form; $resources):
    $form."операция" as $operation
    | $form."путь"[2] as $family
    | if $form."путь"[-1]|test("^(UDF_only_perm_undef|(SVC|HVC|SMC|BRK|HLT)_EX_exception|DCPS[123]_DC_exception|(DSB|DMB)_BO_barriers|ISB_BI_barriers|SB_only_barriers|MSR_SI_pstate|(CFINV|XAFLAG|AXFLAG)_M_pstate|SYS_CR_systeminstrs|SYSL_RC_systeminstrs|MSR_SR_systemmove|MRS_RS_systemmove)$") then
        ($operation|IN("CFINV","XAFLAG","AXFLAG")) as $flags
        | $resources."эффектСистемнойОперации"==$operation
          and $resources."поляЧтения"==(if $operation|IN("SYS","MSR_reg") then ["Rt"] else [] end)
          and $resources."поляЗаписи"==(if $operation|IN("SYSL","MRS") then ["Rt"] else [] end)
          and $resources."состояниеЧтения"==(if $flags then ["NZCV"]
                elif ($family|IN("exception","systeminstrs","systemmove")) or $operation=="MSR_imm" or $operation=="DSB" then ["PSTATE"]
                else [] end)
          and $resources."состояниеЗаписи"==(if $flags then ["NZCV"] elif $operation=="MSR_imm" then ["PSTATE"] else [] end)
    else $resources."эффектСистемнойОперации"==null end;

def one: length == 1;
def accessor:
    {"MRS": "A64.MRS", "MSR_reg": "A64.MSRregister", "MSR_imm": "A64.MSRimmediate"}[."операция"];
def accesses($catalog; $entry; $form):
    $catalog."регистры"[]
    | select(."имя" == $entry."регистр")
    | ."доступ"[]
    | select(."операция" == ($form | accessor))
    | select(($entry | has("имяКодировки") | not)
        or any(."кодировка"[]; .asmvalue == $entry."имяКодировки"));
def matchesRegisterWord($form; $decoded; $entry):
    $decoded."поля" as $fields
    | ($form | accessor) as $operation
    | (if $operation == "A64.MSRimmediate" then
         $fields + {op0:"00", CRn:"0100"}
       elif $operation | IN("A64.MRS", "A64.MSRregister") then
         $fields + {op0:("1" + $fields.o0)}
       else {} end) as $encodingFields
    | any(."кодировка"[];
        . as $encoding
        | (($entry."имяКодировки" == null) or .asmvalue == $entry."имяКодировки")
          and all(["op0","op1","CRn","op2"][]; . as $field
             | $encodingFields[$field] as $bits
             | $bits != null and ($encoding.encodings[$field] | matchesBits($bits) == true))
          and (if $operation == "A64.MSRimmediate" then
              ($entry."операнд" | type == "string" and test("^0x[0-9a-f]$"))
              and ($entry."операнд"[2:] | wordBits(.)) == $fields.CRm
            else $fields.CRm != null and ($encoding.encodings.CRm | matchesBits($fields.CRm) == true)
            end));
def formKey: [."тип", ."путь"] | tojson;
def accessKey($name; $access): [$name, $access] | tojson;
def registerDirection:
    if . == "A64.MRS" or . == "A64.MRRS" then "чтение"
    elif . == "A64.MSRregister" or . == "A64.MSRRregister" or . == "A64.MSRimmediate" then "запись"
    else null end;
def combineGuards($and):
    if any(.[]; . == ($and | not)) then ($and | not)
    elif all(.[]; . == $and) then $and
    else null end;
def levelAtom:
    if ._type == "AST.Identifier" and (.value | IN("EL0", "EL1", "EL2", "EL3"))
    then .value else null end;
def pstateEL:
    ._type == "AST.DotAtom" and .values == [
        {"_type": "AST.Identifier", "value": "PSTATE"},
        {"_type": "AST.Identifier", "value": "EL"}
    ];
def reportedLevel:
    if . == "0" then false
    elif . == "1" or . == "2" then true
    else null end;
def upperLevels:
    .ID_AA64PFR0_EL1
    | if type == "string" and test("^[0-9a-f]{16}$") then
        {"EL2": (.[-3:-2] | reportedLevel), "EL3": (.[-4:-3] | reportedLevel)}
      else {} end;
def controlOperand($control):
    if ._type == "Types.Field" and .value.state == "AArch64"
         and .value.instance == null and .value.slices == null then
        $control[.value.name][.value.field]
    elif ._type == "AST.Concat" and (.values | type == "array" and length > 0) then
        [.values[] | controlOperand($control)]
        | if any(.[]; . == null) then null else join("") end
    else null end;
def gicSreField:
    . == {"_type":"Types.Field",
          "value":{"field":"SRE","instance":null,"name":"ICC_SRE_EL1","slices":null,"state":"AArch64"}};

def unresolvedGicSre:
    ."правилаПоEL".EL1 as $access
    | $access."причина" == "неизвестный-предикат"
      and ($access."предикат"."left" | gicSreField);

def guardValue($context):
    if ._type == "AST.Bool" and (.value | type) == "boolean" then .value
    elif ._type == "AST.UnaryOp" and .op == "!" then
        .expr | guardValue($context) | if . == null then null else not end
    elif ._type == "AST.BinaryOp" and (.op == "&&" or .op == "||") then
        (.op == "&&") as $and
        | [(.left, .right) | guardValue($context)] | combineGuards($and)
    elif . == {"_type":"AST.Function","name":"Halted","arguments":[],"parameters":[]} then
        $context.halted | if type == "boolean" then . else null end
    elif ._type == "AST.Function" and .name == "IsFeatureImplemented" and .parameters == []
         and (.arguments | length) == 1 and .arguments[0]._type == "AST.Identifier" then
        $context.features[.arguments[0].value] | if type == "boolean" then . else null end
    elif $context.level != null and ._type == "AST.Function"
         and (.name | IN("EffectivelyAtEL0InHost", "EffectivelyAtEL0NotInHost"))
         and .arguments == [] and .parameters == [] then
        if $context.level != "EL0" then false
        elif $context.levels.EL2 == false then .name == "EffectivelyAtEL0NotInHost"
        else null end
    elif ._type == "AST.Function" and .name == "HaveEL" and .parameters == []
         and (.arguments | length) == 1 then
        (.arguments[0] | levelAtom) as $target
        | if $target == null then null else $context.levels[$target] end
    elif ._type == "AST.Function" and .name == "IsHighestEL" and .parameters == []
         and (.arguments | length) == 1 then
        (.arguments[0] | pstateEL) as $usesCurrent
        | (if $usesCurrent then $context.level else .arguments[0] | levelAtom end) as $target
        | if $target == null then null
          elif $target == "EL0" then false
          else ($usesCurrent or $target == $context.level or $target == $context.observedLevel) as $knownPresent
          | (if $knownPresent then true else $context.levels[$target] end) as $present
          | ["EL2","EL3"] | map(select(. > $target) | $context.levels[.])
          | if $present == false or any(.[]; . == true) then false
            elif $present == true and all(.[]; . == false) then true
            else null end
          end
    elif $context.canTrapDataCleanPoU == true and ._type == "AST.Function"
         and .name == "AArch64_CanTrapDC" and .parameters == []
         and .arguments == (["CacheType_Data","CacheOp_Clean","CacheOpScope_PoU"]
                             | map({"_type":"AST.Identifier","value":.})) then true
    elif ._type == "AST.Function" and (.name | IN("AArch64_CanTrapDC","AArch64_TreatDCAsNOP"))
         and .parameters == []
         and (.arguments | length) == 3 and all(.arguments[]; ._type == "AST.Identifier")
         and .arguments[0].value == "CacheType_Data"
         and (.arguments[1].value | IN("CacheOp_Clean","CacheOp_CleanInvalidate","CacheOp_Invalidate")) then
        $context.control.CLIDR_EL1 as $cache
        | .arguments[2].value as $scope
        | if (($scope | IN("CacheOpScope_PoC","CacheOpScope_PoP","CacheOpScope_PoDP"))
                 and ($cache.LoC | IN("001","010","011","100","101","110","111")))
              or ($scope == "CacheOpScope_PoU"
                 and any($cache.LoUU, $cache.LoUIS; IN("001","010","011","100","101","110","111")))
          then .name == "AArch64_CanTrapDC" else null end
    elif ._type == "AST.Function" and (.name | IN("AArch64_CanTrapIC","AArch64_TreatICAsNOP"))
         and .parameters == []
         and all(.arguments[]; ._type == "AST.Identifier")
         and [.arguments[].value] == ["CacheType_Instruction","CacheOp_Invalidate","CacheOpScope_PoU"] then
        if $context.control.CTR_EL0.DIC == "0" then .name == "AArch64_CanTrapIC" else null end
    elif ._type == "AST.Function" and .name == "ELIsInHost" and .parameters == []
         and (.arguments | length) == 1 then
        (.arguments[0] | levelAtom) as $target
        | if $target == null then null
          elif ($target | IN("EL1","EL3")) or $context.levels.EL2 == false
               or $context.features.FEAT_VHE == false then false
          else null end
    elif ._type == "AST.Function" and .name == "EL2Enabled" and .parameters == [] and .arguments == [] then
        if $context.levels.EL2 == false then false
        elif $context.levels.EL2 == true and $context.levels.EL3 == false then true
        else null end
    elif $context.features.FEAT_NV == false and ._type == "AST.BinaryOp"
         and .left == {"_type": "AST.Function", "name": "EffectiveHCR_EL2_NVx",
                      "arguments": [], "parameters": []} then compareBitOperand("000")
    elif $context.debugSlot != null and ._type == "AST.BinaryOp" and .op == ">="
         and .left == {"_type":"AST.Identifier","value":"m"}
         and .right == {"_type":"AST.Identifier","value":$context.debugSlot.limit}
    then $context.debugSlot.index >= $context.debugSlot.count
    elif $context.timer != null and ._type == "AST.BinaryOp"
         and (.left | gicSreField)
         then compareBitOperand($context.timer."послеНастройки".ICC_SRE_EL1.SRE)
    elif ._type == "AST.BinaryOp" and (.left._type | IN("Types.Field", "AST.Concat")) then
        compareBitOperand(.left | controlOperand($context.control))
    elif ._type == "AST.BinaryOp" and .left._type == "AST.DotAtom"
         and (.left.values | length) == 2
         and .left.values[1] == {"_type":"AST.Identifier","value":"ENABLE"}
         and (.left.values[0] | ._type == "AST.Function" and .arguments == [] and .parameters == []
              and (.name | IN("CNTP_CTL_EL0","CNTV_CTL_EL0"))) then
        compareBitOperand($context.timerEnable[.left.values[0].name])
    elif ._type == "AST.BinaryOp" and .left == {
           "_type":"AST.DotAtom","values":[{"_type":"AST.Identifier","value":"PSTATE"},
                                         {"_type":"AST.Identifier","value":"SP"}]} then
        compareBitOperand($context.pstateSP)
    elif $context.level != null and ._type == "AST.BinaryOp" and (.op == "==" or .op == "!=") then
        (if .left | pstateEL then .right | levelAtom
         elif .right | pstateEL then .left | levelAtom else null end) as $expected
        | if $expected == null then null else ($context.level == $expected) == (.op == "==") end
    else null end;
def permissionBranches($guards):
    if ._type != "Accessors.Permission.SystemAccess" then
        {"тип": ._type, "имя": (.name // null), "предикаты": $guards}
    else
        ($guards + (if .condition == null then [] else [.condition] end)) as $next
        | .access
        | if type == "array" then .[] | permissionBranches($next)
          else permissionBranches($next) end
    end;
def assignmentDestination:
    if ._type == "AST.Function" and (.name | type) == "string" then .name
    elif ._type == "AST.DotAtom" and (.values | type) == "array"
         and all(.values[]; ._type == "AST.Identifier" and (.value | type) == "string")
    then [.values[].value] | join(".")
    else null end;
def systemTrapDetails:
    if ._type != "AST.Function" or .parameters != [] then {}
    else
      (if .name == "AArch64_SystemAccessTrap" and (.arguments | length) == 2
       then [.arguments[0] | levelAtom]
       elif .name == "AArch64_SystemAccessTraptoEL1orEL2" and (.arguments | length) == 1
       then ["EL1","EL2"]
       else [] end) as $targets
      | .arguments[-1] as $class
      | if ($targets | length) == 0 or any($targets[]; . == null)
           or $class._type != "AST.Integer"
           or ($class.value | type != "number" or . < 0 or . > 63 or floor != .)
        then {} else {"перехват":{"уровни":$targets,"классИсключения":$class.value}} end
    end;
def orderedAccessDecision($context):
    if type == "array" then
        [limit(1; .[] |
            if type != "object" or ._type != "Accessors.Permission.SystemAccess"
            then {"причина":"неизвестный-узел-правила"}
            else (if .condition == null then true
                  else .condition | guardValue($context) end) as $guard
              | if $guard == false then empty
                elif $guard == null then {"причина":"неизвестный-предикат", "предикат":.condition}
                else .access | orderedAccessDecision($context) end
            end)]
        | if length == 0 then {"ветвь":{"тип":"AST.Function", "имя":"Undefined", "поУмолчанию":true}}
          else .[0] end
    elif type != "object" then {"причина":"неизвестный-узел-правила"}
    elif ._type == "Accessors.Permission.SystemAccess" then [.] | orderedAccessDecision($context)
    elif ._type == "AST.Assignment" then
        {"ветвь":{"тип":._type, "имя":null, "назначение":(.var | assignmentDestination)}}
    elif ._type | IN("AST.Return", "AST.Function") then
        {"ветвь":{"тип":._type, "имя":(.name // null)}} + systemTrapDetails
    else {"причина":"неизвестный-узел-правила"} end;
def orderedAccessBranch($context):
    orderedAccessDecision($context) | ."ветвь";
def uniqueAccessBranch:
    if type != "array" or any(.[]; ."предикатыВыполнены" == null) then null
    else map(select(."предикатыВыполнены" == true))
        | if one then .[0] | { "тип": ."тип", "имя": ."имя" } else null end
    end;
def validatedRejections($forms; $records):
    if ($records | type) != "array" then error("Нужен массив свидетельств отказа ARM64") else . end
    | if (length != (unique_by([formKey, ."профиль", ."уровень", ."слово"]) | length))
      then error("Повтор свидетельства отказа ARM64") else . end
    | map(. as $entry
        | if ."тип" != "Instruction.Instruction" or (."профиль" | type != "string" or length == 0)
             or (."уровень" | type != "number" or . < 0 or . > 3 or floor != .)
             or (."классИсключения" | type != "number" or . < 0 or . > 63 or floor != .)
             or (."слово" | type != "string" or (test("^[0-9a-f]{8}$") | not))
             or (."сценарий" | type != "string" or length == 0)
             or (."коммит" | type != "string" or (test("^[0-9a-f]{40}$") | not))
          then error("Неверное свидетельство отказа ARM64")
          else ($forms | decodeA64Word($entry."путь"; $entry."слово")) as $decoded
          | $entry end);
def validTimerReceipt:
    ."схема" == "fum.arm64-vz-timer.1"
    and ."сценарий" == "--журнал-таймера --захват-только-vz"
    and ."уровень" == 1 and ."подменаОтклонена" == true
    and ."послеНастройки" == {"ICC_SRE_EL1":{"SRE":"1"}}
    and ((has("компараторПодтверждён") | not) or ."компараторПодтверждён" == true)
    and ((has("маскаIRQ") | not) or ."маскаIRQ" == {"послеDAIFClr":"0","послеDAIFSet":"1"})
    and (."образSHA256" | type == "string" and test("^[0-9a-f]{64}$"));
def immediateDAIFBranch($name; $context):
    if $name != "DAIF" or ."операция" != "A64.MSRimmediate"
       or (."кодировка" | one | not) then null
    else ."кодировка"[0] as $encoding
       | ({"DAIFSet": "'110'", "DAIFClr": "'111'"}[$encoding.asmvalue]) as $op2
       | if $op2 == null or ($encoding.encodings | map_values(.value)) !=
            {"op0":"'00'", "op1":"'011'", "CRn":"'0100'", "op2":$op2}
         then null
         else $context.control.SCTLR_EL1.UMA as $uma
         | if $context.level == "EL0" and $context.levels.EL2 == false and $uma == "0"
           then {"тип":"AST.Function", "имя":"AArch64_SystemAccessTrap",
                 "назначение":"EL1", "классИсключения":24, "источник":"SCTLR_EL1.UMA"}
           elif $context.level == "EL1" or
                ($context.level == "EL0" and $context.levels.EL2 == false and $uma == "1")
           then {"тип":"AST.Assignment", "имя":$encoding.asmvalue,
                 "назначение":"PSTATE.DAIF", "источник":"MSR-immediate"}
           else null end
         end
    end;
def immediatePstateBranch($name; $context):
    if $name == "DAIF" then immediateDAIFBranch($name; $context)
    elif ."операция" != "A64.MSRimmediate" or (."кодировка" | one | not) then null
    else
      # Sail decode_msr_imm_aarch64_instrs_system_register_cpsr.
      {"DIT":["'011'","'010'","DIT"], "PAN":["'000'","'100'","PAN"],
       "SPSel":["'000'","'101'","SP"], "UAO":["'000'","'011'","UAO"]}[$name] as $rule
      | ."кодировка"[0] as $encoding
      | if $rule == null or $encoding.asmvalue != $name or
            ($encoding.encodings | map_values(.value)) !=
            {"op0":"'00'", "op1":$rule[0], "CRn":"'0100'", "op2":$rule[1]}
        then null
        elif $context.level == "EL0" and $rule[0] == "'000'"
        then {"тип":"AST.Function", "имя":"Undefined", "источник":"MSR-immediate"}
        elif $context.level | IN("EL0","EL1")
        then {"тип":"AST.Assignment", "имя":$name,
              "назначение":("PSTATE."+$rule[2]), "источник":"MSR-immediate"}
        else null end
    end;
def expectedWriteDestination:
    if ."регистр" == "DAIF" and ."операция" == "A64.MSRimmediate" then "PSTATE.DAIF"
    elif ."регистр" == "CNTV_TVAL_EL0" and ."операция" == "A64.MSRregister" then "CNTV_CVAL_EL0"
    else ."регистр" end;
def compareObservedAccess:
    (."ветвьПослеНастройкиGIC" // ."результатПравилДоступа") as $branch
    | if ."условиеНаличия" == false or ($branch."имя" |
           IN("Undefined", "AArch64_SystemAccessTrap", "AArch64_SystemAccessTraptoEL1orEL2"))
      then "расхождение"
      elif ."направление" == "чтение" and
        ($branch."тип" == "AST.Return" or $branch."назначение" == "X") then "согласуется"
      elif ."направление" == "запись" and $branch."назначение" == expectedWriteDestination
      then "согласуется"
      elif ."направление" == "запись" and
        ($branch."тип" == "AST.Return" or $branch."назначение" == "X") then "расхождение"
      else "неопределено" end;
def hasTimerAccess($timer):
    $timer != null
    and any(."свидетельства"[]; ."сценарий" == $timer."сценарий" and ."уровень" == $timer."уровень");
def maskEvidence($timer):
    if $timer."маскаIRQ" == null or ."регистр" != "DAIF" or ."операция" != "A64.MSRimmediate"
       or ."результатПравилДоступа"."назначение" != "PSTATE.DAIF" or (hasTimerAccess($timer) | not)
    then {}
    else ."результатПравилДоступа"."имя" as $name
      | ({"DAIFClr":"послеDAIFClr", "DAIFSet":"послеDAIFSet"}[$name]) as $field
      | if $field == null then {} else
          {"проверкаМаскиIRQ":{"кодировка":$name, "битI":$timer."маскаIRQ"[$field],
                               "образSHA256":$timer."образSHA256"}}
        end
    end;
def comparatorEvidence($timer):
    if $timer."компараторПодтверждён" != true then {}
    elif hasTimerAccess($timer) then
      if ."регистр" == "CNTV_TVAL_EL0" and ."операция" == "A64.MSRregister"
         and ."результатПравилДоступа"."назначение" == "CNTV_CVAL_EL0" then
        {"проверкаКомпаратора":{"роль":"запись", "образSHA256":$timer."образSHA256"}}
      elif ."регистр" == "CNTV_CVAL_EL0" and ."операция" == "A64.MRS"
           and ."результатПравилДоступа"."назначение" == "X" then
        {"проверкаКомпаратора":{"роль":"чтение", "образSHA256":$timer."образSHA256"}}
      else {} end
    else {} end;
def accessRulesByLevel($name; $available; $context; $el0):
    . as $access
    | ["EL0", "EL1", "EL2", "EL3"] | map(. as $level
        | (if $level == "EL0" then $el0
           elif $level == "EL1" then if $context.level == "EL1" then true else null end
           else $context.levels[$level] end) as $present
        | (if $present == false then {"причина":"уровень-отсутствует"}
           elif $present == null then {"причина":"наличие-уровня-неизвестно"}
           elif $available == false then {"причина":"доступ-исключён-условием"}
           elif $available == null then {"причина":"условие-доступа-неизвестно"}
           elif $access."правилаДоступа" == null then
               ($access | immediatePstateBranch($name; $context + {level:$level})) as $branch
               | if $branch == null then {"причина":"нет-правил-доступа"} else {"ветвь":$branch} end
           else $access."правилаДоступа" | orderedAccessDecision($context + {level:$level}) end) as $decision
        | {key: $level, value: ({"наличиеУровня": $present, "ветвь": null} + $decision)})
    | from_entries;
def commonActlrRules($catalog; $context; $el0):
    . as $alternative
    | {"_type":"AST.Function", "name":"ImpDefBool", "parameters":[],
       "arguments":[{"_type":"Types.String", "value":"IMPLEMENTED_ACTLR_ELx accessor behavior"}]} as $choice
    | if $alternative."условие" != $choice or $context.levels.EL2 != false
         or $context.levels.EL3 != false then {}
      else
        [$catalog."регистры"[] | select(."имя" == "ACTLR_EL1")
          | select((."условие" | guardValue($context)) == true)
          | ."доступ"[] | select(."операция" == $alternative."операция"
                               and ."кодировка" == $alternative."кодировка"
                               and (."условие" | guardValue($context)) == true)] as $direct
        | if ($direct | length) != 1 then {}
          else
            ($direct[0] | accessRulesByLevel("ACTLR_EL1"; true; $context; $el0)) as $without
            | ($alternative | walk(if . == $choice then {"_type":"AST.Bool", "value":true} else . end)
                | accessRulesByLevel("ACTLR_EL2"; true; $context; $el0)) as $with
            | if $with == $without and $with.EL1."ветвь" != null
                 and ($el0 != true or $with.EL0."ветвь" != null)
              then {"правилаОбщейКодировки":$with} else {} end
          end
      end;
def observedControl($source; $live; $profiles; $features):
    if ($profiles | length) == 0 then {}
    elif ($profiles | one | not) or $profiles[0]."схема" != "fum.arm64-register-profile.1"
        or $profiles[0]."источник" != $source or $live.CurrentEL != "0000000000000004"
    then error("Неверный профиль управляющих регистров ARM64")
    else $profiles[0]."регистры" as $registers
      | if any($registers | to_entries[];
            (.key | IN("CNTKCTL_EL1","CPACR_EL1","SCTLR_EL1","CLIDR_EL1","CTR_EL0") | not) and $live[.key] != .value."слово")
           or $registers.CurrentEL."слово" != $live.CurrentEL
           or $registers.ID_AA64PFR0_EL1."слово" != $live.ID_AA64PFR0_EL1
           or $registers.MIDR_EL1."слово" != $live.MIDR_EL1
        then error("Снимок управляющих регистров не совпадает с профилем Apple VM")
        else {"CNTKCTL_EL1":{"EL0PTEN":1,"EL0VTEN":1,"EL0PCTEN":1,"EL0VCTEN":1},"CPACR_EL1":{"FPEN":2},"SCTLR_EL1":{"UMA":1,"UCT":1,"DZE":1,"UCI":1}}
          | if $registers | has("CLIDR_EL1") then
              if ($registers.CLIDR_EL1."слово" | type != "string" or (test("^[0-9a-f]{16}$") | not))
              then error("Неверное слово CLIDR_EL1")
              else . + {"CLIDR_EL1":{"LoC":3,"LoUU":3,"LoUIS":3}} end
            else . end
          | if $registers | has("CTR_EL0") then
              if ($registers.CTR_EL0."слово" | type != "string" or (test("^[0-9a-f]{16}$") | not))
              then error("Неверное слово CTR_EL0")
              else . + {"CTR_EL0":{"DIC":1,"IDC":1}} end
            else . end
          | with_entries(.key as $name | .value |= with_entries(.key as $field | .value as $width
              | [$registers[$name]."поля"[]? | select(."имя" == $field) | ."части"] as $parts
              | if ($parts | length) != 1 or ($parts[0] | length) != 1
                   or $parts[0][0]."ширина" != $width
                   or ($parts[0][0]."биты" | type != "string" or length != $width or (test("^[01]+$") | not))
                then error("Неверное управляющее поле " + $name + "." + $field)
                else .value = $parts[0][0]."биты" end))
          # Read SCTLR_EL1.TIDCP[63] only for recognized ID_AA64MMFR1_EL1.TIDCP1[55:52].
          | ($live.ID_AA64MMFR1_EL1 // "") as $mmfr1
          | if ($mmfr1 | test("^[0-9a-f]{16}$")) and ($mmfr1[2:3] | IN("0","1")) then
              $registers.SCTLR_EL1."слово" as $word
              | if ($word | type != "string" or (test("^[0-9a-f]{16}$") | not))
                then error("Неверное слово SCTLR_EL1 для TIDCP")
                else (if $word[0:1] | test("^[89a-f]$") then "1" else "0" end) as $tidcp
                  | if $mmfr1[2:3] == "0" and $tidcp != "0"
                    then error("SCTLR_EL1.TIDCP не равен RES0 при отсутствии FEAT_TIDCP1")
                    else .SCTLR_EL1.TIDCP = $tidcp end
                end
            else . end
          # AARCHMRS omits SCTLR_EL1.EnRCTX (bit 10) from these fieldsets.
          | if $features.FEAT_SPECRES == true then
              $registers.SCTLR_EL1."слово" as $word
              | if ($word | type != "string" or (test("^[0-9a-f]{16}$") | not))
                then error("Неверное слово SCTLR_EL1 для EnRCTX")
                else ($word[-3:-2]) as $nibble
                  | .SCTLR_EL1.EnRCTX = (("0123456789abcdef" | index($nibble)) / 4 | floor | . % 2 | tostring)
                end
            else . end
        end
    end;
def debugSlotLimit($name; $dfr):
    if ($dfr | type != "string" or (test("^[0-9a-f]{16}$") | not)) then null
    elif ($name | IN("DBGBCR<n>_EL1","DBGBVR<n>_EL1")) then
        ("0123456789abcdef" | index($dfr[12:13])) as $field
        | {limit:"NUM_BREAKPOINTS",count:($field+1)}
    elif ($name | IN("DBGWCR<n>_EL1","DBGWVR<n>_EL1")) then
        ("0123456789abcdef" | index($dfr[10:11])) as $field
        | {limit:"NUM_WATCHPOINTS",count:($field+1)}
    else null end;

def attach($forms; $catalog; $witnesses; $rejections; $profile; $level; $levels; $el0; $timer; $control; $dfr):



    if $profile."схема" != "fum.a64-form-conditions.1" or $profile."источник" != $forms."источник"
        or any($profile."формы"[]; has("условие") | not)
        or any($profile."формы"[]."условие"; . != null and type != "boolean")
    then error("Неверный отчёт условий форм ARM64") else . end
    | ($profile."признаки" // {} | if $level == null then .
        elif .FEAT_AA64 == false then error("Снимок AArch64 противоречит профилю признаков")
        else .FEAT_AA64 = true end) as $accessFeatures
    | {features: $accessFeatures, level: $level, observedLevel: $level, levels: $levels, control: $control} as $accessContext
    | INDEX($profile."формы"[]; formKey) as $conditions
    | if ($conditions | length) != ($profile."формы" | length)
         or ($conditions | length) != ($forms."формы" | length)
         or any($forms."формы"[]; formKey as $key | $conditions | has($key) | not)
      then error("Отчёт условий не совпадает с перечнем форм ARM64") else . end
    | if any($forms."формы"[]; ."операция" | type != "string" or length == 0)
      then error("У формы ARM64 отсутствует идентификатор операции AARCHMRS") else . end
    | INDEX($forms."формы"[]; formKey) as $catalogByForm
    | INDEX($witnesses | group_by(formKey)[]; .[0] | formKey) as $byForm
    | INDEX($rejections | group_by(formKey)[]; .[0] | formKey) as $rejectedByForm
    | ([$witnesses[] | select(has("регистр")) | . as $entry
        | [$entry, accesses($catalog; $entry; $catalogByForm[$entry | formKey])]]
       | group_by(accessKey(.[0]."регистр"; .[1]))
       | INDEX(.[]; .[0] | accessKey(.[0]."регистр"; .[1]))) as $byAccess
    | if $control == {} then . else . + {"наблюдаемыеУправляющиеПоля": $control} end
    | . + {
        "деталиФорм": [$forms."формы"[] | formKey as $key | {
          "тип": ."тип", "путь": ."путь", "операция": ."операция",
          "условиеПрофиля": $conditions[$key]."условие",
          "свидетельства": ($byForm[$key] // []),
          "свидетельстваОтказа": ($rejectedByForm[$key] // [])
        } + ($conditions[$key] | with_entries(select(.key == "областьОперандов" or .key == "неизвестныеУсловия" or .key == "словоПроверки" or .key == "основнаяФорма" or .key == "предпочтениеАлиаса")))],
        "деталиСистемныхДоступов": [$catalog."регистры"[] | . as $register
          | ."имя" as $name | ."доступ" | to_entries[]
          | ($register."условие" | guardValue($accessContext)) as $registerCondition
          | (.value."условие" | guardValue($accessContext)) as $accessCondition
          | ([$registerCondition, $accessCondition] | combineGuards(true)) as $available
          | ({
              "регистр": $name, "номерЗаписи": .key, "операция": .value."операция",
              "направление": (.value."операция" | registerDirection),
              "ветвиДоступа": (if .value."правилаДоступа" == null then null
                              else [.value."правилаДоступа" | permissionBranches([])
                                | . + {"предикатыВыполнены": ([."предикаты"[]
                                    | guardValue($accessContext)] | combineGuards(true))}]
                              end),
              "условиеРегистра": $registerCondition,
              "условиеКодировки": $accessCondition,
              "условиеНаличия": $available,
              "правилаПоEL": (.value | accessRulesByLevel($name; $available; $accessContext; $el0)),
              "правилаВнеРежимаОтладки": (if $name | IN("DLR_EL0","DSPSR_EL0","DBGDTR_EL0","DBGDTRRX_EL0","DBGDTRTX_EL0",
                    "MDCCINT_EL1","MDCCSR_EL0","OSDTRRX_EL1","OSDTRTX_EL1")
                 then .value | accessRulesByLevel($name; $available; $accessContext + {halted:false}; $el0)
                   | {EL0,EL1}
                 else null end),
              "выбраннаяВетвь": (if .value."правилаДоступа" == null then .value | immediatePstateBranch($name; $accessContext)
                                 else .value."правилаДоступа" | orderedAccessBranch($accessContext) end),
              "именаКодировок": [.value."кодировка"[].asmvalue],
              "свидетельства": (($byAccess[accessKey($name; .value)] // []) | map(.[0]))
            } | if ."правилаВнеРежимаОтладки" == null then del(."правилаВнеРежимаОтладки") else . end) + (if $registerCondition == null then {"неизвестноеУсловиеРегистра":$register."условие"} else {} end)
              + (if $accessCondition == null then {"неизвестноеУсловиеКодировки":.value."условие"} else {} end)
              + (if $name == "ACTLR_EL2" and $registerCondition == true and $accessCondition == null
                 then .value | commonActlrRules($catalog; $accessContext; $el0) else {} end)
              | . + {"однозначнаяВетвь": (."ветвиДоступа" | uniqueAccessBranch),
                     "результатПравилДоступа": (if $available == true then ."выбраннаяВетвь" else null end)}
              | if $available == true and unresolvedGicSre
                then ."номерЗаписи" as $accessIndex | . + {"правилаEL1ПриSRE":
                     (["0","1"] | map(. as $sre
                       | {key:$sre, value:($register."доступ"[$accessIndex]."правилаДоступа"
                         | orderedAccessDecision($accessContext + {level:"EL1", control:($control | .ICC_SRE_EL1.SRE = $sre)}))})
                       | from_entries)}
                else . end
              | if $el0 == true and $available == true and ."регистр" == "DC CVAU"
                   and ."операция" == "A64.DC" and $control.SCTLR_EL1.UCI == "0"
                then ."номерЗаписи" as $accessIndex | . + {"правилоEL0ПриПерехватеPoU":
                     ($register."доступ"[$accessIndex]."правилаДоступа"
                      | orderedAccessDecision($accessContext + {level:"EL0", canTrapDataCleanPoU:true}))}
                else . end
              | if ($timer != null and unresolvedGicSre) or
                   (hasTimerAccess($timer) and
                    (."регистр" | IN("ICC_PMR_EL1", "ICC_CTLR_EL1", "ICC_IGRPEN1_EL1", "ICC_IAR1_EL1", "ICC_EOIR1_EL1")))
                then . + {"ветвьПослеНастройкиGIC": (if $available == true
                       then $register."доступ"[."номерЗаписи"]."правилаДоступа"
                         | orderedAccessBranch($accessContext + {timer:$timer})
                       else null end)}
                else . end
              | if $level == "EL1" and $available == true and $accessFeatures.FEAT_Debugv8p9 == false
                   and (."операция" | IN("A64.MRS","A64.MSRregister"))
                then debugSlotLimit($name; $dfr) as $limit
                  | if $limit == null or $limit.count == 16 then .
                    else ."номерЗаписи" as $accessIndex | . + {"правилаEL1ПоСлотуОтладки":
                      (reduce range(0;16) as $index ({};
                        .[$index|tostring] = ($register."доступ"[$accessIndex]."правилаДоступа"
                          | orderedAccessDecision($accessContext + {debugSlot:($limit + {index:$index})}))))}
                    end
                else . end
              | if $level == "EL1" and $available == true and ."регистр" == "SP_EL0"
                   and (."операция" | IN("A64.MRS","A64.MSRregister"))
                then ."номерЗаписи" as $accessIndex | . + {"правилаEL1ПриSPSel":
                     (["0","1"] | map(. as $selection
                       | {key:$selection, value:($register."доступ"[$accessIndex]."правилаДоступа"
                           | orderedAccessBranch($accessContext + {pstateSP:$selection}))}) | from_entries)}
                else . end
              | if $level == "EL1" and $available == true and ."регистр" == "OSECCR_EL1"
                   and (."операция" | IN("A64.MRS","A64.MSRregister"))
                then ."номерЗаписи" as $accessIndex | . + {"правилаEL1ПриOSLK":
                     (["0","1"] | map(. as $lock
                       | {key:$lock, value:($register."доступ"[$accessIndex]."правилаДоступа"
                          | orderedAccessBranch($accessContext + {control:($control + {OSLSR_EL1:{OSLK:$lock}})}))})
                       | from_entries)}
                else . end
              | if $el0 == true and $available == true
                   and ([."регистр", ."операция"] | IN(
                     ["S1_<op1>_<Cn>_<Cm>_<op2>","A64.SYS"],
                     ["S1_<op1>_<Cn>_<Cm>_<op2>","A64.SYSL"],
                     ["S3_<op1>_<Cn>_<Cm>_<op2>","A64.MRS"],
                     ["S3_<op1>_<Cn>_<Cm>_<op2>","A64.MSRregister"]))
                then ."номерЗаписи" as $accessIndex | . + {"правилаEL0ПриTIDCP":
                     (["0","1"] | map(. as $tidcp
                       | {key:$tidcp, value:($register."доступ"[$accessIndex]."правилаДоступа"
                         | orderedAccessDecision($accessContext + {level:"EL0", control:($control | .SCTLR_EL1.TIDCP = $tidcp)}))})
                       | from_entries)}
                else . end
              | if $level == "EL1" and $available == true and ."операция"=="A64.MRS"
                   and (."регистр" | IN("CNTP_TVAL_EL0","CNTV_TVAL_EL0"))
                then ."номерЗаписи" as $accessIndex
                  | (."регистр" | sub("_TVAL_";"_CTL_")) as $timerControl
                  | . + {"правилаEL1ПриEnable":
                     (["0","1"] | map(. as $enable
                       | {key:$enable, value:($register."доступ"[$accessIndex]."правилаДоступа"
                         | orderedAccessBranch($accessContext + {timerEnable:{($timerControl):$enable}}))})
                     | from_entries)}
                else . end | . + comparatorEvidence($timer) + maskEvidence($timer)]
        } + (if $timer == null then {} else {"таймерVZ": $timer} end)
    | if $timer."компараторПодтверждён" == true and
         ([."деталиСистемныхДоступов"[]."проверкаКомпаратора"."роль" | select(. != null)] | sort) != ["запись","чтение"]
      then error("Квитанция компаратора не соответствует паре системных доступов") else . end
    | if $timer."маскаIRQ" != null and
         ([."деталиСистемныхДоступов"[]."проверкаМаскиIRQ"."кодировка" | select(. != null)] | sort) != ["DAIFClr","DAIFSet"]
      then error("Квитанция маски IRQ не соответствует обеим кодировкам DAIF") else . end
    | if $level == "EL1" then
        ."деталиСистемныхДоступов" |= map(
          if any(."свидетельства"[]; ."профиль" == "VZ-ARM64-EL1" and ."уровень" == 1)
          then . + {"сверкаНаблюдения": compareObservedAccess} else . end)
        | . + {"сверкаСистемныхНаблюдений": ([."деталиСистемныхДоступов"[]."сверкаНаблюдения" | select(. != null)]
            | group_by(.) | map({key: .[0], value: length}) | from_entries)}
      else . end;
def wordsFromTranslation($report):
    if $report."схема" != "fuma.arm64.1"
       or ($report."переводчикSHA256" | type != "string" or (test("^[0-9a-f]{64}$") | not))
       or ($report."машинныйКод"."графы" | type != "array" or length == 0)
    then error("Нужен отчёт прогона графов FUMA с машинными словами") else . end
    | $report."машинныйКод"."графы" as $graphs
    | if any($graphs[]; (."граф" | type != "string" or length == 0)
                              or (."слова" | type != "array" or length == 0))
         or ($graphs | length != (unique_by(."граф") | length))
         or ([$graphs[]."граф"] | sort) != ([$report."прогоны"[]."граф"] | sort)
      then error("Машинные слова не соответствуют списку прогнанных графов") else . end
    | [$graphs[]."слова"[] | if type == "string" then ascii_downcase else . end] | unique;
def attachTranslationDetails($forms; $report):
    wordsFromTranslation($report) as $words
    | ($forms | matchA64Words($words)) as $matches
    | INDEX($matches[]; ."слово") as $byWord
    | ([$report."машинныйКод"."графы"[] | ."граф" as $graph
        | (."слова" | map(ascii_downcase) | unique)[] as $word
        | $byWord[$word]."совпадения"[]
        | {"путь": ."путь", "граф": $graph, "слово": $word}]
       | group_by(."путь") | INDEX(.[]; .[0]."путь" | tojson)) as $byPath
    | . + {"переводчикSHA256": $report."переводчикSHA256",
           "словаБезФорм": [$matches[] | select(."совпадения" == []) | ."слово"]}
    | ."формы"."сМашиннымиСловами" = ($byPath | length)
    | ."деталиФорм" |= map(
        if ."тип" == "Instruction.Instruction"
        then . + {"машинныеСловаГрафов": ($byPath[."путь" | tojson] // [] | map(del(."путь")))}
        else . end);
def stackFields:
    if has("поляСтековогоУказателя") then ."поляСтековогоУказателя"
    elif ."полеСтековогоУказателя" != null then [."полеСтековогоУказателя"]
    else [] end;
def encodedRegister($fields; $stackFields):
    . as $field | $fields[$field] as $bits
    | if ($bits | type != "string" or (test("^[01]{5}$") | not))
      then error("Неверное кодированное поле регистра " + $field)
      else reduce ($bits | explode[]) as $bit (0; 2 * . + $bit - 48)
        | if . < 31 then "x" + tostring
          elif ($stackFields | index($field)) != null then "sp"
          else "xzr"
          end
      end;
def signedBits:
    reduce (.[1:] | explode[]) as $bit
      ((if .[0:1] == "1" then -1 else 0 end); 2 * . + $bit - 48);

def checkRcpcResources($form; $resources):
    $resources."эффектПамяти" as $memory
    | if $form."путь"[0:3]==["A64","ldst","ldapstl_unscaled"] then
        INDEX($form."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
        | ($form."операция"|startswith("LD")) as $load
        | ({"00":1,"01":2,"10":4,"11":8}[$bits.size."шаблон"]) as $width
        | ($width != null and $bits.imm9."ширина"==9 and $bits.imm9."смещение"==12)
        and $resources."поляЧтения" == (if $load then ["Rn"] else ["Rn","Rt"] end)
        and $resources."поляЗаписи" == (if $load then ["Rt"] else [] end)
        and $resources."поляСтековогоУказателя" == ["Rn"]
        and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
        and $memory == ({"байтов":$width,"направление":(if $load then "чтение" else "запись" end),
            "полеЗнаковогоСмещения":"imm9",
            "упорядочение":(if $load then {"вид":"acquire","ограниченное":false,"модель":"RCpc"}
                           else {"вид":"release","ограниченное":false} end)}
            + (if $load then {"расширение":(if $bits.opc."шаблон"|startswith("1") then "знаковое" else "нулевое" end)}
               else {} end))
      elif $form | baseRcpcMemoryForm then
        INDEX($form."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
        | {"00":1,"01":2,"10":4,"11":8}[$bits.size."шаблон"] as $width
        | $width!=null and $bits.Rs."шаблон"=="11111"
          and $resources."поляЧтения"==["Rn"] and $resources."поляЗаписи"==["Rt"]
          and $resources."поляСтековогоУказателя"==["Rn"]
          and $resources."состояниеЧтения"==[] and $resources."состояниеЗаписи"==[]
          and $memory=={"байтов":$width,"направление":"чтение","расширение":"нулевое",
                       "упорядочение":{"вид":"acquire","ограниченное":false,"модель":"RCpc"}}
      else ($memory."полеЗнаковогоСмещения"==null and $memory."расширение"==null) end;

def checkAtomicMemoryResources($form; $resources):
    $resources."эффектПамяти" as $memory
    | ($form."путь"[-1]|startswith("SWP")) as $swap
    | ($form."путь"[-1] | split("_")[0] | sub("(AL|A|L)?[BH]?$"; "")) as $mnemonic
    | ({LDADD:"ADD",LDCLR:"BIC",LDEOR:"EOR",LDSET:"ORR",LDSMAX:"SMAX",LDSMIN:"SMIN",LDUMAX:"UMAX",LDUMIN:"UMIN"}[$mnemonic]) as $operator
    | if $form."путь"[0:3]==["A64","ldst","memop"] and ($swap or $operator != null) then
        (if $swap then "атомарныйОбмен" elif $operator=="ADD" then "атомарноеСложение" else "атомарноеПреобразование" end) as $effect
        | INDEX($form."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
        | ({"00":1,"01":2,"10":4,"11":8}[$bits.size."шаблон"]) as $width
        | ([$form."поляКодировки"[] | select(."смещение"==12 and ."ширина"==3) | ."шаблон"]) as $opc
        | ($swap or ($opc | length==1 and {"000":"ADD","001":"BIC","010":"EOR","011":"ORR","100":"SMAX","101":"SMIN","110":"UMAX","111":"UMIN"}[.[0]]==$operator))
        and $width != null and ($bits.A."шаблон"|IN("0","1")) and ($bits.R."шаблон"|IN("0","1"))
        and $resources."поляЧтения" == ["Rn","Rs"] and $resources."поляЗаписи" == ["Rt"]
        and $resources."поляСтековогоУказателя" == ["Rn"]
        and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
        and $memory == {"направление":"чтение-и-запись","байтов":$width,
            ($effect):({"acquireПриRtНеZR":($bits.A."шаблон"=="1"),"release":($bits.R."шаблон"=="1"),"сбросРезервирования":"по-адресу-в-разделяемой-памяти"}
                + if $effect=="атомарноеПреобразование" then {"операция":$operator} else {} end)}
      else $memory."атомарныйОбмен"==null and $memory."атомарноеСложение"==null and $memory."атомарноеПреобразование"==null end;

def checkExclusiveResources($form; $resources):
    $resources."эксклюзивныйМонитор" as $monitor
    | if $form."путь" == ["A64","control","barriers","CLREX_BN_barriers"] then
        $monitor == {"действие":"сбросить-локальное"}
        and $resources."поляЧтения" == [] and $resources."поляЗаписи" == []
        and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
        and ($resources | has("эффектПамяти") | not)
      elif ($form."путь"[2] | IN("ldstexclr","ldstexclp")) then
        ($form."путь"[2]=="ldstexclp") as $pair
        | INDEX($form."поляКодировки"[] | select(."имя"!=null); ."имя") as $bits
        | ($bits.L."шаблон"=="1") as $load
        | (if $pair then {"0":4,"1":8}[$bits.sz."шаблон"]
           else {"00":1,"01":2,"10":4,"11":8}[$bits.size."шаблон"] end) as $bytes
        | (if $load then "чтение" else "запись" end) as $direction
        | (["Rt"] + (if $pair then ["Rt2"] else [] end)) as $data
        | $bytes != null and ($bits.L."шаблон" | IN("0","1")) and ($bits.o0."шаблон" | IN("0","1"))
        and $resources."эффектПамяти" == ({"байтов":$bytes,"направление":$direction}
                      + (if $pair then {"элементов":2} else {} end))
        and $resources."поляЧтения" == (["Rn"] + (if $load then [] else $data end))
        and $resources."поляЗаписи" == (if $load then $data else ["Rs"] end)
        and $resources."поляСтековогоУказателя" == ["Rn"]
        and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
        and $monitor == ({"действие":(if $load then "установить" else "проверить" end),
                          "байтов":($bytes * ($data|length)),
                          "упорядочение":(if $bits.o0."шаблон"=="0" then null
                                         elif $load then "acquire" else "release" end)}
                         + (if $load then {} else {"полеСтатуса":"Rs","записьУсловна":true} end))
      else $monitor == null end;

def checkGraphWordRegisters($form; $resources; $abi):
    if $resources."эксклюзивныйМонитор" != null then
      error("Граф использует эксклюзивный монитор вне соглашения доступа")
    elif $resources | has("эффектПамяти") then
      error("Граф " + ."граф" + " использует слово " + ."слово" + " с эффектом памяти без соглашения доступа")
    elif $resources."эффектСистемнойОперации" != null and
         ($resources."эффектСистемнойОперации"|IN("CFINV","XAFLAG","AXFLAG")|not) then
      error("Граф использует системную операцию вне соглашения графов")
    elif $resources."эффектПодсказки" != null and $resources."эффектПодсказки" != "NOP" then
      error("Граф использует системную подсказку вне соглашения графов")
    elif $resources."условиеКонтекста" != null then
      error("Граф " + ."граф" + " использует операцию вне контекста исполнения графа")
    elif $resources."аутентификацияПерехода" != null then
      error("Граф " + ."граф" + " использует аутентификацию перехода вне соглашения о потоке")
    elif $resources."видПерехода" == "вызов" then
      error("Граф " + ."граф" + " использует вызов вне регистрового соглашения")
    elif $resources."полеКосвенногоПерехода" != null then
      error("Граф " + ."граф" + " использует косвенный переход вне соглашения о потоке")
    else . end
    | ."слово" as $word
    | ($form | decodedForm(wordBits($word)) | ."поля") as $fields
    | if ($form | encodedForm($fields) | ."слово") != $word
      then error("Обратная сборка не совпала со словом " + $word + " графа " + ."граф")
      else . end
    | ($resources | stackFields) as $stack
    | [$resources."поляЧтения"[] | encodedRegister($fields; $stack)] as $reads
    | [$resources."поляЗаписи"[] | encodedRegister($fields; $stack)] as $writes
    | ($abi."результат" + $abi."временные" + ["xzr"]) as $working
    | ($abi."аргументы" + $working) as $allowedReads
    | if (($reads - ($allowedReads + (if $resources."полеВозврата" != null then [$abi."возврат"] else [] end))) != [])
         or ($writes - $working) != []
         or ($resources."формированиеАдреса" != null and $writes == ["xzr"])
         or ($resources."полеВозврата" != null and
             ($resources."полеВозврата" | encodedRegister($fields; $stack)) != $abi."возврат")
      then error("Регистры слова " + $word + " графа " + ."граф" +
             " выходят за соглашение FUMA: " + ([$reads, $writes] | tojson))
      else . + {"регистрыЧтения": $reads, "регистрыЗаписи": $writes, "кодировкаСверена": true,
                "возврат": ($resources."полеВозврата" != null)}
         + (if $resources."полеПерехода" == null then {} else
             ($fields[$resources."полеПерехода"]) as $bits
             | if ($bits | type != "string" or (test("^(?:[01]{14}|[01]{19}|[01]{26})$") | not))
               then error("Неверное поле прямого перехода слова " + $word)
               else {"смещениеПереходаСлов": ($bits | signedBits)}
               end
           end)
         + (if $resources."формированиеАдреса" != null then
              (($fields.immhi + $fields.immlo) | signedBits) as $offset
              | if $resources."формированиеАдреса"."сдвиг" == 12 then {"смещениеАдресаСтраниц":$offset}
                else {"смещениеАдресаБайт":$offset} end
            elif $form."путь"[-1] == "SUB_64_addsub_shift" and $fields.shift == "00" and $fields.imm6 == "000000" then
              {"разностьАдресов":true}
            else {} end)
         + (if $resources."видПерехода" != null then {"видПерехода":$resources."видПерехода"} else {} end)
      end;
def simdMultipleForm:
    ."путь"[0:2]==["A64","ldst"] and (."путь"[2]|IN("asisdlse","asisdlsep"));

def checkSimdMultipleResources($form; $resources):
    if $form | simdMultipleForm then
        ($form."путь"[-1]|capture("^(?<operation>LD|ST)(?<interleave>[1-4])_asisdlsep?_(?<mode>[RI])(?<count>[1-4])(?:_.*)?$")) as $name
        | ($name.operation=="LD") as $load
        | ($name.count|tonumber) as $count
        | ($name.interleave|tonumber) as $interleave
        | ($form."путь"[2]=="asisdlsep") as $writeback
        | ($writeback and $name.mode=="R") as $register
        | $resources."эффектСтруктурыSIMD" == (
             {"направление":(if $load then "чтение" else "запись" end),
              "первыйРегистр":"Rt","регистров":$count,"поМодулю":32,
              "элемент":"вектор","повторов":($count/$interleave),"чередование":$interleave,
              "полеШирины":"Q","байтовНаРегистрПоШирине":[8,16],
              "полеРазмера":"size","байтовПоРазмеру":[1,2,4,8]}
              + if $writeback then {"индексация":"после-доступа",
                  "смещение":(if $register then "Rm" else "размер-структуры" end)} else {} end)
        and $resources."поляСтековогоУказателя"==["Rn"]
        and $resources."поляЧтения"==(["Rn"]+(if $register then ["Rm"] else [] end)+["Rt"])
        and $resources."поляЗаписи"==((if $load then ["Rt"] else [] end)+(if $writeback then ["Rn"] else [] end))
        and $resources."состояниеЧтения"==[] and $resources."состояниеЗаписи"==[]
    else true end;

def checkSimdLaneResources($form; $resources):
    ($form."путь"[0:2]==["A64","ldst"] and
      ($form."путь"[2]|IN("asisdlso","asisdlsop")) and ($form."путь"[-1]|test("^(LD|ST)[1-4]"))) as $lane
    | if $lane | not then (($form | simdMultipleForm) or ($resources | has("эффектСтруктурыSIMD") | not))
      else
        ($form."путь"[-1]|capture("^(?<name>(LD|ST)[1-4]R?)_asisdlsop?_(?<kind>[BHSDR])X?(?<count>[1-4])(?:_(?<mode>[ri]?).*)?$")) as $name
        | ($name.name|startswith("LD")) as $load
        | ($name.kind=="R") as $replicate
        | ($form."путь"[2]=="asisdlsop") as $writeback
        | ($writeback and $name.mode=="r") as $register
        | $resources."эффектСтруктурыSIMD" == (
            {"направление":(if $load then "чтение" else "запись" end),
             "регистров":($name.count|tonumber),"первыйРегистр":"Rt","поМодулю":32,
             "элемент":(if $replicate then "репликация" else "полоса" end)}
            + (if $writeback then {"индексация":"после-доступа",
                 "смещение":(if $register then "Rm" else "размер-структуры" end)} else {} end)
            + if $replicate then {"полеРазмера":"size","байтовПоРазмеру":[1,2,4,8]}
              else {"байтовНаРегистр":{"B":1,"H":2,"S":4,"D":8}[$name.kind]} end)
        and $resources."поляСтековогоУказателя"==["Rn"]
        and $resources."поляЧтения"==(["Rn"] + (if $register then ["Rm"] else [] end)
             + (if $replicate then [] else ["Rt"] end))
        and $resources."поляЗаписи"==((if $load then ["Rt"] else [] end)+(if $writeback then ["Rn"] else [] end))
        and $resources."состояниеЧтения"==[] and $resources."состояниеЗаписи"==[]
      end;

def checkVectorElementResources($form; $resources):
    ($form."путь"[-1]|split("_")[0]) as $name
    | {"номерРегистра":["Rm"],"номерЭлемента":["H","L","M"]} as $short
    | {"номерРегистра":["M","Rm"],"номерЭлемента":["H","L"]} as $full
    | {"номерРегистра":["M","Rm"],"номерЭлемента":["H"]} as $wide
    | ($form."путь"[-1]) as $formName
    | ($name|test("^(SMLAL|SQDMLAL|SMLSL|SQDMLSL|SDOT|FML(A|S)(L2?)?|MLA|MLS|UMLAL|UMLSL|SQRDMLAH|SQRDMLSH|UDOT|FCMLA)$")
       ) as $accumulates
    | $resources."выборЭлементаSIMD" == (
        if $name|IN("SDOT","UDOT") then $full
        elif $name=="FCMLA" then {"полеРазмера":"size","варианты":{"01":$full,"10":$wide}}
        elif $formName|endswith("_R_SD") then {"полеРазмера":"sz","варианты":{"0":$full,"1":$wide}}
        elif $name|startswith("F") then $short
        else {"полеРазмера":"size","варианты":{"01":$short,"10":$full}} end)
    and $resources."поляЧтения" == (["Rn","Rm"]+(if $accumulates then ["Rd"] else [] end))
    and $resources."поляЗаписи" == ["Rd"]
    and all(["H","L","M"][]; . as $bit | any($form."поляКодировки"[]; ."имя"==$bit and ."ширина"==1));

def attachEqualAliasReads($forms):
    INDEX($forms."формы"[]
          | select(."тип"=="Instruction.InstructionAlias")
          | ."предпочтение" as $rule
          | select($rule._type=="AST.BinaryOp" and $rule.op=="==" and
                   $rule.left._type=="AST.Identifier" and $rule.right._type=="AST.Identifier")
          | {"путь", fields:([$rule.left.value,$rule.right.value]|unique)};
          ."путь"|@json) as $aliases
    | INDEX(."деталиФорм"[] | select(."тип"=="Instruction.Instruction" and has("ресурсыИнструкции"));
            ."путь"|@json) as $encodings
    | ."деталиФорм" |= map(
        if ."тип" != "Instruction.InstructionAlias" then .
        else
          $aliases[."путь"|@json].fields as $pair
          | $encodings[."путь"[0:-1]|@json]."ресурсыИнструкции"."поляЧтения" as $reads
          | if ($pair|length)==2 and all($pair[]; IN($reads[]?)) then
              . + {"равныеПоляЧтенияПсевдонима":$pair}
            else . end
        end);

def attachFormResources($forms; $manifest; $conditions):

    if $manifest."схема" != "fum.a64-form-resources.1" or $manifest."источник" != $forms."источник"
    then error("Ресурсы форм ARM64 относятся к другому выпуску") else . end
    | $manifest."соглашениеГрафов" as $abi
    | if ($abi | type != "object" or .["возврат"] != "x30"
          or any(["аргументы", "результат", "временные"][]; . as $key
             | ($abi[$key] | type != "array" or length == 0
                 or any(.[]; type != "string" or (test("^x([0-9]|[12][0-9])$") | not)))))
      then error("Неверное регистровое соглашение графов FUMA") else . end
    | ($forms."формы"
        | map(select(."тип" == "Instruction.Instruction" and (."операция" | type) == "string"))
        | group_by(."операция") | INDEX(.[]; .[0]."операция")) as $byOperation
    | [$manifest."группы"[] | . as $group
        | (if has("формы") and (has("операции") | not) then ."формы"[]
           elif has("операции") and (has("формы") | not) then
               ."операции" | to_entries[]
               | ($byOperation[.key] // []) as $matches
               | if ($matches | length) == .value and .value > 0 then $matches[]."путь"[-1]
                 else error("Не совпал состав форм операции ARM64 " + .key) end
           else error("Укажите формы или операции для группы ресурсов ARM64") end)
        | {"имя": ., "ресурсы": ($group | del(."формы", ."операции"))}] as $entries
    | if ($entries | length == 0 or length != (unique_by(."имя") | length))
      then error("Ресурсы формы ARM64 должны объявляться один раз") else . end
    | ($forms."формы" | map(select(."тип" == "Instruction.Instruction")) | group_by(."путь"[-1])
       | INDEX(.[]; .[0]."путь"[-1])) as $base
    | reduce $entries[] as $entry (.;
        ($base[$entry."имя"] // []) as $matches
        | ($matches[0]."путь"[0:3]|IN(["A64","simd_dp","asimdelem"],["A64","simd_dp","asisdelem"])) as $vectorElement
        | [$matches[0]."поляКодировки"[]? | select(."ширина"==5 or
             ($vectorElement and ."имя"=="Rm" and ."ширина"==4)) | ."имя" | strings] as $fields
        | $entry."ресурсы" as $resources
        | $resources."аутентификацияПерехода" as $auth
        | $resources."возвратИзИсключения" as $eret
        | ($matches[0]."путь"[-1] // "" |test("^F(MUL|DIV|ADD|SUB|MAX|MIN|MAXNM|MINNM|NMUL)_[HSD]_floatdp2$")) as $scalarFP
        | ($matches[0]."путь"[-1] // "") as $name
        | ($name | test("^FN?M(ADD|SUB)_[HSD]_floatdp3$")) as $fusedFP
        | ($name | test("^FCMP(E)?_[HSD]Z?_floatcmp$")) as $compareFP
        | ($name | test("^FCCMP(E)?_[HSD]_floatccmp$")) as $conditionalFP
        | ($name | test("^FCSEL_[HSD]_floatsel$")) as $selectFP
        | ($name | test("^(SCVTF|UCVTF|FCVTZS|FCVTZU)_[HSD0-9]+_float2fix$")) as $scaledFP
        | ($name | endswith("_float2int")) as $conversionFP
        | ($name | endswith("_floatdp1") and (startswith("BFCVT_")|not)) as $unaryFP
        | ($name | test("^(F(CVT[NL]|CVTXN|RINT[AIMNPXZ]|RINT(32|64)[XZ]|CVT[NMAPZ][SU]|CM(GT|EQ|LT|GE|LE)|ABS|NEG|RECPE|RSQRTE|SQRT)|[SU]CVTF|URECPE|URSQRTE)_asimdmisc_(R|N|L|FZ)$")) as $vectorFPMisc
        | ($matches[0]."путь"[0:3]==["A64","simd_dp","asimdmiscfp16"]) as $vectorHalfMisc
        | ($matches[0]."путь"[0:3]|IN(["A64","simd_dp","asisdmisc"],["A64","simd_dp","asisdmiscfp16"])) as $scalarMisc
        | ($scalarMisc and ($name|startswith("F") or test("^[SU]CVTF_"))) as $scalarMiscFP
        | ($scalarMisc and ($name|test("^(SUQADD|USQADD|SQABS|SQNEG|SQXTN|SQXTUN|UQXTN)_"))) as $scalarMiscQC
        | ($matches[0]."путь"[0:3]|IN(["A64","simd_dp","asisdsame"],["A64","simd_dp","asisdsamefp16"])) as $scalarSame
        | ($scalarSame and ($name|startswith("F"))) as $scalarSameFP
        | ($scalarSame and ($name|test("^([SU]Q(ADD|SUB|R?SHL)|SQR?DMULH)_"))) as $scalarSameQC
        | ($vectorElement and ($name|startswith("F"))) as $vectorElementFP
        | ($vectorElement and ($name|test("^SQ"))) as $vectorElementQC
        | ($matches[0]."путь"[0:3]==["A64","simd_dp","asimdshf"]) as $vectorShift
        | ($matches[0]."путь"[0:3]==["A64","simd_dp","asisdshf"]) as $scalarShift
        | ($vectorShift or $scalarShift) as $immediateShift
        | ($immediateShift and ($name|endswith("_C"))) as $immediateShiftFP
        | ($immediateShift and ($name|test("^([SU]Q|SQR|UQR)"))) as $immediateShiftQC
        | ($matches[0]."путь"[0:3]==["A64","simd_dp","asimddiff"]) as $vectorDiff
        | ($vectorDiff and ($name|test("^SQDM"))) as $vectorDiffQC
        | (($matches[0]."путь"[0:3]|IN(["A64","simd_dp","asimdsame"],["A64","simd_dp","asimdsamefp16"]))
           and ($name|test("^F") and (test("^(FAMAX|FAMIN|FSCALE)_")|not))) as $vectorBinaryFP
        | ($matches[0]."путь"[0:3]==["A64","simd_dp","asisdpair"] and ($name|startswith("F"))) as $scalarPairFP
        | (($matches[0]."путь"[2]|IN("asisdone","asisdsame2","asisddiff","asimdsame2","floatimm"))
           and ($name|test("^(DUP|SQRDMLAH|SQRDMLSH|SQDML[AS]L|SQDMULL|[SU]DOT|FCMLA|FCADD|FMOV)_"))) as $remainingSIMD
        | ($remainingSIMD and ($name|test("^FC(ADD|MLA)_"))) as $remainingSIMDFP
        | ($remainingSIMD and ($name|startswith("SQ"))) as $remainingSIMDQC
        | if ($matches | one)
             and all(["поляЧтения", "поляЗаписи"][]; . as $key
                 | ($resources[$key] | type == "array" and length == (unique | length)
                   and (. - $fields) == []))
             and all(["состояниеЧтения", "состояниеЗаписи"][]; . as $key
                 | ($resources[$key] | type == "array" and length == (unique | length)
                   and (. - (["NZCV", "PC", "BTypeNext", "X30", "SP", "ELR", "SPSR", "PSTATE", "DLR_EL0", "DSPSR_EL0", "EDSCR"]
                       + (if $matches[0]."путь"[0:3]==["A64","control","hints"] then ["X16","X17"] else [] end)
                       + (if $key == "состояниеЧтения" then
                            [("IA","IB","DA","DB","GA") as $keyKind | ("Hi","Lo") as $half
                             | "AP" + $keyKind + "Key" + $half + "_EL1"]
                          else [] end)
                       + (if $key == "состояниеЗаписи" and
                             ($matches[0]."путь"[-1]|test("^(([SU]Q(ADD|SUB|R?SHL)|SQR?DMULH)_asimdsame_only|(SQXTN|SQXTUN|UQXTN)_asimdmisc_N|(SQABS|SQNEG|SUQADD|USQADD)_asimdmisc_R)$"))
                          then ["FPSR.QC"] else [] end)
                       + (if $key=="состояниеЗаписи" and ($scalarMiscQC or $scalarSameQC or $vectorElementQC or $immediateShiftQC or $vectorDiffQC or $remainingSIMDQC) then ["FPSR.QC"] else [] end)
                       + (if ($matches[0]."путь"[-1]|test("^F(MIN|MAX)(NM)?V_asimdall_only_(H|SD)$")) then
                            if $key == "состояниеЧтения" then ["FPCR"]
                            elif ($matches[0]."путь"[-1]|endswith("_SD")) then ["FPSR.IOC","FPSR.IDC"]
                            else ["FPSR.IOC"] end
                          else [] end)
                       + (if $scalarFP or $fusedFP or $compareFP or $conditionalFP or $scaledFP or $conversionFP or $unaryFP or $vectorFPMisc or $vectorHalfMisc or $scalarMiscFP or $scalarSameFP or $vectorElementFP or $immediateShiftFP or $vectorBinaryFP or $scalarPairFP or $remainingSIMDFP then
                            if $key == "состояниеЧтения" then ["FPCR"] else ["FPSR"] end
                          else [] end))) == []))
             and ($resources."источники" | type == "array" and length > 0
                  and all(.[]; type == "string" and startswith("https://")))
             and (if ($matches[0]."путь"[-1]|test("^F(MIN|MAX)(NM)?V_asimdall_only_(H|SD)$")) then
                  $resources."поляЧтения" == ["Rn"] and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == ["FPCR"]
                  and $resources."состояниеЗаписи" ==
                      (if ($matches[0]."путь"[-1]|endswith("_SD")) then ["FPSR.IOC","FPSR.IDC"] else ["FPSR.IOC"] end)
                else true end)
             and (if $scalarFP then
                  $resources."поляЧтения" == ["Rn","Rm"] and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == ["FPCR"] and $resources."состояниеЗаписи" == ["FPSR"]
                else true end)
             and (if $fusedFP or $compareFP or $conditionalFP or $selectFP then
                  $resources."поляЧтения" ==
                    (if $fusedFP then ["Rn","Rm","Ra"] elif ($name|endswith("Z_floatcmp")) then ["Rn"] else ["Rn","Rm"] end)
                  and $resources."поляЗаписи" == (if $fusedFP or $selectFP then ["Rd"] else [] end)
                  and $resources."состояниеЧтения" ==
                    (if $selectFP then ["NZCV"] elif $conditionalFP then ["NZCV","FPCR"] else ["FPCR"] end)
                  and $resources."состояниеЗаписи" ==
                    (if $selectFP then [] elif $fusedFP then ["FPSR"] else ["NZCV","FPSR"] end)
                else true end)
             and (if $scaledFP then
                  $resources."поляЧтения" == (if ($name|test("^[SU]CVTF_")) then ["Rn","Rd"] else ["Rn"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == ["FPCR"] and $resources."состояниеЗаписи" == ["FPSR"]
                else true end)
             and (if $conversionFP then
                  ($name | startswith("FMOV_")) as $move
                  | $resources."поляЧтения" ==
                     (if $name == "FMOV_V64I_float2int" or ($name|test("^[SU]CVTF_")) then ["Rn","Rd"] else ["Rn"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $move then [] else ["FPCR"] end)
                  and $resources."состояниеЗаписи" ==
                     (if $move then [] elif $name|startswith("FJCVTZS_") then ["NZCV","FPSR"] else ["FPSR"] end)
                else true end)
             and (if $unaryFP then
                  ($name | startswith("FMOV_")) as $move
                  | $resources."поляЧтения" == (if $move then ["Rn"] else ["Rn","Rd"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $move then [] else ["FPCR"] end)
                  and $resources."состояниеЗаписи" ==
                     (if $name|test("^(FMOV|FABS|FNEG)_") then [] else ["FPSR"] end)
                else true end)
             and (if $vectorFPMisc then
                  ($name|test("^(URECPE|URSQRTE)_")) as $integer
                  | ($name|test("^(FABS|FNEG)_")) as $sign
                  | $resources."поляЧтения" ==
                     (if $name|test("^(FCVT[NMAPZ][SU]|FCVTN|FCVTXN|[SU]CVTF|FRECPE|FRSQRTE)_")
                      then ["Rn","Rd"] else ["Rn"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $integer then [] else ["FPCR"] end)
                  and $resources."состояниеЗаписи" == (if $integer or $sign then [] else ["FPSR"] end)
                else true end)
             and (if $vectorHalfMisc then
                  $resources."поляЧтения" == ["Rn"] and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == ["FPCR"]
                  and $resources."состояниеЗаписи" ==
                     (if $name|test("^(FABS|FNEG)_") then [] else ["FPSR"] end)
                else true end)
             and (if $scalarMisc then
                  $resources."поляЧтения" ==
                     (if $name|test("^(SUQADD|USQADD|FCVT[NMAPZ][SU]|FCVTXN|[SU]CVTF|FRECPE|FRECPX|FRSQRTE)_")
                      then ["Rn","Rd"] else ["Rn"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $scalarMiscFP then ["FPCR"] else [] end)
                  and $resources."состояниеЗаписи" ==
                     (if $scalarMiscQC then ["FPSR.QC"] elif $scalarMiscFP then ["FPSR"] else [] end)
                else true end)
             and (if $scalarSame then
                  $resources."поляЧтения" == ["Rn","Rm"]
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $scalarSameFP then ["FPCR"] else [] end)
                  and $resources."состояниеЗаписи" ==
                     (if $scalarSameQC then ["FPSR.QC"] elif $scalarSameFP then ["FPSR"] else [] end)
                else true end)
             and (if $vectorElement then
                  checkVectorElementResources($matches[0]; $resources)
                  and $resources."состояниеЧтения" == (if $vectorElementFP then ["FPCR"] else [] end)
                  and $resources."состояниеЗаписи" ==
                     (if $vectorElementQC then ["FPSR.QC"] elif $vectorElementFP then ["FPSR"] else [] end)
                else ($resources|has("выборЭлементаSIMD")|not) end)
             and (if $immediateShift then
                  $resources."поляЧтения" ==
                     (if ($vectorShift and ($name|endswith("_N"))) or ($scalarShift and $immediateShiftFP)
                         or ($name|test("^(SSRA|SRSRA|USRA|URSRA|SRI|SLI)_"))
                      then ["Rn","Rd"] else ["Rn"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $immediateShiftFP then ["FPCR"] else [] end)
                  and $resources."состояниеЗаписи" ==
                     (if $immediateShiftQC then ["FPSR.QC"] elif $immediateShiftFP then ["FPSR"] else [] end)
                else true end)
             and (if $vectorDiff then
                  $resources."поляЧтения" == (["Rn","Rm"] +
                     (if ($name|test("(_N$|^([SU]ABAL|[SU]ML[AS]L|SQDML[AS]L)_)"))
                      then ["Rd"] else [] end))
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == []
                  and $resources."состояниеЗаписи" == (if $vectorDiffQC then ["FPSR.QC"] else [] end)
                else true end)
             and (if $vectorBinaryFP then
                  $resources."поляЧтения" == (["Rn","Rm"] +
                     (if ($name|test("^FML[AS][L2]*_")) then ["Rd"] else [] end))
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == ["FPCR"]
                  and $resources."состояниеЗаписи" == ["FPSR"]
                else true end)
             and (if $matches[0]."путь"[0:3]==["A64","simd_dp","asimdimm"] then
                  $resources."поляЧтения" == (if ($name|test("^(BIC|ORR)_")) then ["Rd"] else [] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
                else true end)
             and (if ($matches[0]."путь"[0:3]|IN(["A64","simd_dp","asisdpair"],["A64","simd_dp","asimdins"])) then
                  $resources."поляЧтения" == (if ($name|startswith("INS_")) then ["Rn","Rd"] else ["Rn"] end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $scalarPairFP then ["FPCR"] else [] end)
                  and $resources."состояниеЗаписи" == (if $scalarPairFP then ["FPSR"] else [] end)
                else true end)
             and checkSimdPairMemoryResources($matches[0]; $resources)
             and (if ($matches[0]."путь"[2]|startswith("crypto")) and
                        ($name|test("^(AES(E|D|MC|IMC)|SHA(1|256|512)[A-Z0-9]+|RAX1|EOR3|BCAX|XAR)_")) then
                  $resources."поляЧтения" == (["Rn"] +
                    (if "Rm"|IN($fields[]) then ["Rm"] else [] end) +
                    (if $name|test("^(BCAX|EOR3)_") then ["Ra"] else [] end) +
                    (if $name|test("^(AESE|AESD|SHA1(C|P|M|SU[01])|SHA(256|512)(H2?|SU[01]))_") then ["Rd"] else [] end))
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == [] and $resources."состояниеЗаписи" == []
                else true end)
             and (if $remainingSIMD then
                  $resources."поляЧтения" == (if ($name|startswith("FMOV_")) then []
                     elif ($name|startswith("DUP_")) then ["Rn"]
                     else ["Rn","Rm"] + (if ($name|test("^(SQ(RDML[AS]H|DML[AS]L)|[SU]DOT|FCMLA)_"))
                          then ["Rd"] else [] end) end)
                  and $resources."поляЗаписи" == ["Rd"]
                  and $resources."состояниеЧтения" == (if $remainingSIMDFP then ["FPCR"] else [] end)
                  and $resources."состояниеЗаписи" == (if $remainingSIMDFP then ["FPSR"]
                      elif $remainingSIMDQC then ["FPSR.QC"] else [] end)
                else true end)
             and checkSimdLiteralMemoryResources($matches[0]; $resources)
             and checkPrefetchAndAuthenticatedMemoryResources($matches[0]; $resources)
             and checkControlResources($matches[0]; $resources)
             and checkSystemHintResources($matches[0]; $resources)
             and checkRcpcResources($matches[0]; $resources)
             and checkAtomicMemoryResources($matches[0]; $resources)
             and checkExclusiveResources($matches[0]; $resources)
             and checkSimdRegisterMemoryResources($matches[0]; $resources)
             and checkSimdLaneResources($matches[0]; $resources)
             and checkSimdMultipleResources($matches[0]; $resources)
             and ($resources | if has("эффектПамяти") then
                    ."эффектПамяти" as $memory
                    | ($memory | type == "object"
                      and (keys - ["байтов","индексация","направление","правилоПривилегий","элементов","упорядочение","сравнениеИЗамена","полеЗнаковогоСмещения","расширение","атомарныйОбмен","атомарноеСложение","атомарноеПреобразование"]) == []
                      and (."байтов" | IN(1,2,4,8,16)) and (."направление" | IN("чтение","запись","чтение-и-запись")))
                    and (if $memory | has("правилоПривилегий") then
                          $memory."правилоПривилегий" == "AArch64_IsUnprivAccessPriv"
                          and ($memory | has("индексация") or has("элементов") | not)
                         else true end)
                    and (if $matches[0]."путь"[0:3] == ["A64","ldst","ldstord"] then
                          ($matches[0]."операция" | startswith("LD")) as $load
                          | ($memory | has("индексация") or has("элементов") or has("правилоПривилегий") | not)
                          and $memory."направление" == (if $load then "чтение" else "запись" end)
                          and $memory."упорядочение" == {
                              "вид":(if $load then "acquire" else "release" end),
                              "ограниченное":($matches[0]."операция" | test("^(LDLAR|STLLR)"))}
                         elif $matches[0]."путь"[2] == "ldapstl_unscaled" or ($matches[0] | baseRcpcMemoryForm) then true else $memory | has("упорядочение") | not end)
                    and ($memory."байтов" != 16 or $matches[0]."путь"[0:3] == ["A64","ldst","comswappr"] or ($matches[0] | simdRegisterMemoryForm or simdPairMemoryForm or simdLiteralMemoryForm))
                    and (if $matches[0]."путь"[0:3] == ["A64","ldst","comswap"] or
                            $matches[0]."путь"[0:3] == ["A64","ldst","comswappr"] then
                          ($matches[0]."путь"[2] == "comswappr") as $pair
                          |
                            ($matches[0]."поляКодировки" | map({key:."имя",value:."шаблон"} | select(.key != null)) | from_entries) as $bits
                          | ($memory | keys) == ["байтов","направление","сравнениеИЗамена"]
                          and $memory."направление" == "чтение-и-запись"
                          and $memory."байтов" == (if $pair then {"0":8,"1":16}[$bits.sz]
                                                else {"00":1,"01":2,"10":4,"11":8}[$bits.size] end)
                          and $memory."сравнениеИЗамена" == ({
                              "acquireПриRsНеZR":($bits.L == "1"),"releaseПриЗаписи":($bits.o0 == "1")}
                              + (if $pair then {"парныеПоля":["Rs","Rt"]} else {} end))
                          and $resources."поляЧтения" == ["Rn","Rs","Rt"] and $resources."поляЗаписи" == ["Rs"]
                          and $resources."поляСтековогоУказателя" == ["Rn"]
                         else ($memory | has("сравнениеИЗамена") | not) and ($memory."направление" != "чтение-и-запись" or $memory."атомарныйОбмен" != null or $memory."атомарноеСложение" != null or $memory."атомарноеПреобразование" != null) end)
                    and (if $memory | has("элементов") then
                          $memory."элементов" == 2 and (($memory."байтов" | IN(4,8)) or
                            ($memory."байтов" == 16 and ($matches[0] | simdPairMemoryForm)))
                          and (if $memory."направление" == "чтение" then ."поляЗаписи" else ."поляЧтения" end
                               | (["Rt","Rt2"] - .) == [])
                         else true end)
                    and (if $memory | has("индексация") then
                          ($memory."индексация" | IN("до-доступа","после-доступа"))
                          and (."поляЗаписи" | index("Rn")) != null
                         else true end)
                  else true end)
             and (if $resources."формированиеАдреса" == null then true else
                    $matches[0]."операция" as $operation
                    | ($operation | IN("ADR","ADRP"))
                    and $resources."формированиеАдреса" == {"поляСмещения":["immhi","immlo"],"битСмещения":21,
                        "сдвиг":(if $operation == "ADRP" then 12 else 0 end)}
                    and $resources."поляЧтения" == [] and $resources."поляЗаписи" == ["Rd"]
                    and $resources."состояниеЧтения" == ["PC"] and $resources."состояниеЗаписи" == []
                    and any($matches[0]."поляКодировки"[]; ."имя" == "immhi" and ."ширина" == 19 and ."смещение" == 5)
                    and any($matches[0]."поляКодировки"[]; ."имя" == "immlo" and ."ширина" == 2 and ."смещение" == 29)
                  end)
             and ($resources."условныйЭффект" == null or $resources."условныйЭффект" == "GCS")
             and ($resources | (has("поляСтековогоУказателя") and has("полеСтековогоУказателя")) | not)
             and ($resources | stackFields | type == "array" and length == (unique | length)
                   and (. - ($resources."поляЧтения" + $resources."поляЗаписи")) == [])
             and ($resources."полеВозврата" == null or
                  ($resources."поляЧтения" | index($resources."полеВозврата")) != null)
             and ($resources."полеКосвенногоПерехода" as $target
                  | $target == null or ($resources."поляЧтения" | index($target)) != null)
             and (if $auth == null then true else
                    ($auth | type == "object" and keys == ["ключ","модификатор","цель"] and (."ключ" | IN("IA","IB")))
                    and (if $resources."видПерехода" == "возврат" then
                           $auth."цель" == "X30" and $auth."модификатор" == "SP"
                           and ("X30" | IN($resources."состояниеЧтения"[]))
                           and ("SP" | IN($resources."состояниеЧтения"[]))
                         else $auth."цель" == "Rn" and ("Rn" | IN($resources."поляЧтения"[]))
                           and ($auth."модификатор" | IN("ноль","Rm"))
                           and (if $auth."модификатор" == "Rm" then ($resources | stackFields | index("Rm")) != null
                                else true end)
                         end) end)
             and (if $eret != null then
                    $resources."условиеКонтекста" == "вне-EL0"
                    and ($eret | type == "object" and (keys - ["адрес","аутентификация","состояние"]) == []
                         and ."адрес" == "ELR" and ."состояние" == "SPSR")
                    and ($eret."аутентификация" == null or ($eret."аутентификация"
                         | type == "object" and keys == ["ключ","модификатор"]
                         and (."ключ" | IN("IA","IB")) and ."модификатор" == "SP"))
                    and $resources."состояниеЧтения" == (["ELR","SPSR"] +
                         (if $eret."аутентификация" == null then [] else ["SP"] end))
                    and $resources."состояниеЗаписи" == ["PC","PSTATE"]
                  elif $resources."условиеКонтекста" != null then
                    $resources."условиеКонтекста" == "остановленная-отладка-вне-EL0"
                    and $resources."состояниеЧтения" == ["SPSR"]
                    and $resources."состояниеЗаписи" == ["PSTATE","DLR_EL0","DSPSR_EL0","EDSCR"]
                  else true end)
             and (([$resources."полеВозврата", $resources."полеПерехода", $resources."полеКосвенногоПерехода", $auth, $eret]
                    | map(select(. != null)) | length) ==
                  (if ($resources."состояниеЗаписи" | index("PC")) == null then 0 else 1 end))
             and (if $resources | has("видПерехода") then
                    (if $auth != null then ($resources."видПерехода" | IN("безусловный","вызов","возврат"))
                     else ($resources."видПерехода" | IN("безусловный","вызов"))
                       and ($resources."полеПерехода" == "imm26" or $resources."полеКосвенногоПерехода" == "Rn") end)
                    and (($resources."состояниеЗаписи" | index("X30")) != null) == ($resources."видПерехода" == "вызов")
                  else ($resources."состояниеЗаписи" | index("X30")) == null
                         or ($matches[0]."путь"[0:3]==["A64","control","hints"]) end)
             and ($resources."полеПерехода" == null or
                  any($matches[0]."поляКодировки"[]?;
                      ."имя" == $resources."полеПерехода" and (."ширина" | IN(14,19,26))))
          then .
          else error("Неверные ресурсы формы ARM64 " + $entry."имя")
          end)
    | INDEX($entries[]; ."имя") as $byName
    | ."деталиФорм" |= map(
        (if ."тип" == "Instruction.Instruction" then $byName[."путь"[-1]]."ресурсы" else null end) as $resources
        | if $resources == null and (."машинныеСловаГрафов" // [] | length) == 0 then .
          elif $resources == null
            then error("Нет объявления ресурсов для выданной формы ARM64 " + (."путь" | join("/")))
            else $base[."путь"[-1]][0] as $form
              | ."машинныеСловаГрафов" |= map(checkGraphWordRegisters($form; $resources; $abi))
              | . + {"ресурсыИнструкции": ($resources
                  + (if $resources."условныйЭффект" == "GCS"
                     then {"применимостьGCS": (if $conditions."признаки".FEAT_GCS == false
                           then "исключена-профилем" else "зависит-от-режима" end)}
                     else {} end))}
        end)
    | attachEqualAliasReads($forms)
    | . + {"соглашениеГрафов": $abi}
    | ."формы"."сРесурсамиИнструкции" =
        ([."деталиФорм"[] | select(has("ресурсыИнструкции"))] | length)
    | . + {"свереноМашинныхСлов":
        ([."деталиФорм"[]."машинныеСловаГрафов"[]? | select(."кодировкаСверена" == true) | ."слово"] | unique | length)};
def coverage($total; $observed):
    {"всего": $total, "соСвидетельством": $observed, "безСвидетельства": ($total - $observed)};
. as $forms
| $registers[0] as $registerCatalog
| $evidence[0] as $snapshot
| ($ARGS.named.snapshotMode // "base") as $snapshotMode
| ["--vz-процессор", "--vz-процессор-расширенный",
   "--vz-процессор-расширенный --дополнительные-id"] as $snapshotScenarios
| ({"base": 1, "extended": 2, "extra-id": 3}[$snapshotMode]
   // error("Неизвестный режим снимка VZ")) as $snapshotGroups
| ($snapshotScenarios[:$snapshotGroups]) as $profileScenarios
| ($snapshot."проверки" | map(."сценарий" as $scenario
    | select(any($profileScenarios[]; . == $scenario)) | ."регистр")) as $profileRegisters
| ($ARGS.named.live // []) as $live
| ($ARGS.named.timer // []) as $timer
| if ($timer | length) == 0 then .
  elif (($timer | one) and ($timer[0] | validTimerReceipt)) | not
  then error("Неверная квитанция таймера Apple VM")
  elif $live[0].CurrentEL == "0000000000000004" and ($ARGS.named.conditions | one)
       and $ARGS.named.conditions[0]."признаки".FEAT_GICv3 == true then .
  else error("Квитанция таймера требует наблюдаемого профиля EL1 с GICv3") end
| if ($snapshot."источник" == $forms."источник"
   and $snapshot."источник" == $registerCatalog."источник"
   and ([$snapshot."проверки"[] | select(."регистр" == "CurrentEL"
      and ."уровень" == 1 and ."проверкаУровня0" == "синхронное-исключение")] | one)
   and all($snapshot."проверки"[];
       . as $entry
       | [$forms."формы"[] | select(."тип" == $entry."тип" and ."путь" == $entry."путь")] as $matches
       | ($matches | one)
         and (if $entry | has("регистр") then
             [accesses($registerCatalog; $entry; $matches[0])] as $accesses
             | ($accesses | one)
               and (if $entry | has("слово") then
                 ($forms | decodeA64Word($entry."путь"; $entry."слово")) as $decoded
                 | if $accesses[0] | matchesRegisterWord($matches[0]; $decoded; $entry)
                   then true else error("Поля слова не соответствуют системному доступу: " + $entry."регистр")
                 end
               else true end)
           elif $entry | has("слово") then
             ($forms | decodeA64Word($entry."путь"; $entry."слово") | type == "object")
           else true end)))
then
    (($snapshot."проверкиОтказа" // []) | validatedRejections($forms; .)) as $rejections
    | ($snapshot."проверки" | unique_by([."тип", ."путь"]) | length) as $observedForms
    | ($snapshot."проверки" | map(select(has("регистр")))
       | map(. as $entry
           | ($forms."формы"[] | select(."тип" == $entry."тип" and ."путь" == $entry."путь")) as $form
           | [$entry."регистр", accesses($registerCatalog; $entry; $form)])
       | unique | length) as $observedAccesses
    | {
        "источник": $snapshot."источник",
        "формы": (coverage(($forms."формы" | length); $observedForms)
          + {"сПодтверждённымОтказом": ($rejections | unique_by(formKey) | length)}),
        "системныеДоступы": coverage(
            ([$registerCatalog."регистры"[]."доступ"[]] | length);
            $observedAccesses)
      }
    | if ($ARGS.named | has("conditions") | not) then .
      elif ($ARGS.named.conditions | one)
      then attach($forms; $registerCatalog; $snapshot."проверки"; $rejections; $ARGS.named.conditions[0];
                  if $live[0].CurrentEL == "0000000000000004" then "EL1" else null end;
                  ($live[0] | upperLevels);
                  ($live[0].ID_AA64PFR0_EL1 | if type == "string" and test("^[0-9a-f]{16}$")
                                             then .[-1:] | reportedLevel else null end); $timer[0];
                  observedControl($forms."источник"; $live[0]; $ARGS.named.control // [];
                                  $ARGS.named.conditions[0]."признаки"); $live[0].ID_AA64DFR0_EL1)
      else error("Ожидался один отчёт условий форм ARM64")
      end
    | if ($ARGS.named | has("translation") | not) then .
      elif ($ARGS.named.translation | one) and has("деталиФорм")
      then attachTranslationDetails($forms; $ARGS.named.translation[0])
      else error("Ожидался один отчёт трансляции вместе с отчётом условий")
      end
    | if ($ARGS.named | has("formResources") | not) then .
      elif ($ARGS.named.formResources | one) and ($ARGS.named | has("translation"))
      then attachFormResources($forms; $ARGS.named.formResources[0]; $ARGS.named.conditions[0])
           | attachGraphFlows($ARGS.named.translation[0])
      else error("Нужно одно описание ресурсов ARM64 вместе с отчётом трансляции")
      end
    | if ($ARGS.named | has("live") | not) then .
      elif ($live | one) and ($profileRegisters | length == (6 * $snapshotGroups - 1)) and
           ($live[0] | type == "object" and keys == (["CurrentEL"] + $profileRegisters | unique)
            and .CurrentEL == "0000000000000004"
            and all(.[]; type == "string" and test("^[0-9a-f]{16}$")))
      then . + {"наблюдаемыеРегистры": $live[0], "уровниГостя": ($live[0] | upperLevels)}
      else error("Свежий снимок VZ не соответствует составу регистров или уровню EL1")
      end
else error("Свидетельства не соответствуют каталогам ARM64")
end
| if $ARGS.named.requireObserved == true then
    ."сверкаСистемныхНаблюдений" as $summary
    | ."системныеДоступы"."соСвидетельством" as $expected
    | if $expected > 0 and $summary == {"согласуется": $expected} then .
      else error("Неполная сверка системных доступов EL1. Ожидалось подтверждений: " +
          ($expected | tostring) + ", сводка: " + ($summary | tojson) +
          ", спорные доступы: " + ([."деталиСистемныхДоступов"[]?
            | select(."сверкаНаблюдения" != null and ."сверкаНаблюдения" != "согласуется")] | tojson))
      end
  else . end
