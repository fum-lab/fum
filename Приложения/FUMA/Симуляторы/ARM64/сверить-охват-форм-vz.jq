include "кодировка-a64" {search:"./"};
include "слоты-отладки-a64" {search:"./"};
def formKey: [."тип", ."путь"] | @json;
def wordKey($graph; $word): [$graph, $word] | @json;
def guestWords:
    [."исполнениеГрафовVZ"[]?
        | ."граф" as $graph
        | (."уровеньВычисления" // ."уровни"[-1]) as $level
        | ."слова"[]
        | {"ключ": wordKey($graph; .), "уровень": $level}]
    | group_by(."ключ")
    | map({key: .[0]."ключ", value: [.[]."уровень" | numbers] | unique})
    | from_entries;

# Квитанции прошли адресные проверки в сверке CRC32 и привилегий.
def lseStoreAliases:
    ["ADD","CLR","EOR","SET","SMAX","SMIN","UMAX","UMIN"] as $operations
    | [
        ["38","32","B"], ["78","32","H"], ["b8","32",""], ["f8","64",""]
        | . as [$prefix,$width,$suffix]
        | ["","L"][] as $release
        | $operations | to_entries[]
        | ("LD" + .value) as $base
        | ("ST" + .value) as $alias
        | {path:["A64","ldst","memop",($base + $release + $suffix + "_" + $width + "_memop"),
                 ($alias + $release + $suffix)],
           operation:($alias + $suffix + "_" + $base + $suffix),
           operandDependent:true,
           word:($prefix + (if $release == "" then "22" else "62" end) + (.key|tostring) + "01f"),
           receipt:"проверкаПсевдонимовЗаписиLSEEL1VZ", scenario:"--vz-lse-псевдонимы-записи-ram"}
      ];

def systemAliases:
    [["DC","ZVA","d50b7423","AArch64_MemZero"],
     ["IC","IVAU","d50b7523",null],
     ["TLBI","VMALLE1","d508871f","AArch64_TLBI_VMALL"],
     ["AT","S1E1R","d5087803","AArch64_AT"],
     ["CFP","RCTX","d50b7383","AArch64_RestrictPrediction"],
     ["DVP","RCTX","d50b73a3","AArch64_RestrictPrediction"],
     ["CPP","RCTX","d50b73e3","AArch64_RestrictPrediction"]]
    | map(. as [$alias,$encoding,$word,$branch]
          | {path:["A64","control","systeminstrs","SYS_CR_systeminstrs",$alias],
             operation:($alias + "_SYS"), operandDependent:true, word:$word,
             accessOperation:("A64." + $alias), register:($alias + " " + $encoding),
             encoding:$encoding, branch:$branch,
             receipt:"проверкаСистемныхПсевдонимовEL1VZ", scenario:"--vz-системные-псевдонимы-el1"});

def systemAccessKey:
    [."операция", ."регистр", ."именаКодировок"] | @json;

def attachSystemAliasAccesses:
    ."проверкаСистемныхПсевдонимовEL1VZ" as $receipt
    | if $receipt == null then .
      else
        systemAliases as $aliases
        | INDEX($aliases[]; [.accessOperation,.register,[.encoding]] | @json) as $index
        | [."деталиСистемныхДоступов"[] | select($index[systemAccessKey] != null)] as $matched
        | if ($matched | length) != ($aliases | length)
             or ($matched | map(systemAccessKey) | unique | length) != ($aliases | length)
             or any($matched[]; $index[systemAccessKey] as $alias | ."правилаПоEL".EL1 as $rule
                    | $rule."наличиеУровня" != true
                      or (if $alias.branch != null then
                            $rule."ветвь" != {"тип":"AST.Function","имя":$alias.branch}
                          elif $alias.encoding == "IVAU" and $rule."ветвь" != null then
      $rule."ветвь" != {"тип":"AST.Function","имя":"AArch64_IC"}
    else $rule."ветвь" != null or $rule."причина" != "неизвестный-предикат"
                          end))
          then error("Системные псевдонимы EL1 не совпадают с адресами и правилами доступов")
          else
            ."деталиСистемныхДоступов" |= map(
              $index[systemAccessKey] as $alias
              | if $alias == null then .
                else . + {"гостевоеИсполнение":
                  ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256","слово":$alias.word})}
                end)
            | ."сверкаСистемныхПсевдонимовEL1" = {
                "доступов": ($matched | length),
                "сОпределённойВетвью": [$matched[] | select(."правилаПоEL".EL1."ветвь" != null) | ."регистр"],
                "безОпределённойВетви": [$matched[] | select(."правилаПоEL".EL1."ветвь" == null) | ."регистр"]}
          end
      end;

def liveLevels($forms):
    ."источник" as $source
    | ."наблюдаемыеРегистры".ID_AA64PFR0_EL1 as $pfr0
    | INDEX($forms[] | select(."тип" == "Instruction.Instruction"); ."путь" | @json) as $catalog
    | [
        (."проверкаОтказовКомандОтладкиEL1VZ" | select(. != null) as $probe
         | [["exception","DCPS1_DC_exception","d4a00a21"],
            ["exception","DCPS2_DC_exception","d4a00a22"],
            ["exception","DCPS3_DC_exception","d4a00a23"],
            ["branch_reg","DRPS_64E_branch_reg","d6bf03e0"],
            ["exception","HLT_EX_exception","d4400a20"],
            ["systeminstrs","SYSL_RC_systeminstrs","d5280009"]]
         | (if ($probe."слова" | length) == 4 then .[:4] else . end) as $cases
         | if ($pfr0 // "")[-4:-2] != "00"
              or $probe."сценарий" != "--vz-отказы-команд-отладки-el1"
              or $probe."уровеньОтказа" != 1 or $probe."уровеньОбработчика" != 1
              or $probe."классИсключения" != 0 or $probe."подменаОтклонена" != true
              or $probe."образSHA256" == $probe."контрольSHA256"
              or any([$probe."образSHA256",$probe."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
              or $probe."слова" != [$cases[][2]]
              or [$probe."кодировки"[] | [."путь",."слово"]] !=
                 [$cases[] | [["A64","control",.[0],.[1]],.[2]]]
           then error("Неверная квитанция отказов команд отладки на EL1") else $probe end
         | ."кодировки"[] as $encoding
         | {receipt: ($probe | del(."кодировки") | . + {"кодировка":$encoding,"слово":$encoding."слово"}),
            success:null, failure:1}),
        (."проверкаSMCНаEL1VZ" | select(. != null)
         | if ($pfr0 // "")[-4:-2] != "00"
              or ."сценарий" != "--vz-smc-el1" or ."уровень" != 1
              or ."слово" != "d4000a23" or ."доX0" != "00000000ffffffff" or ."послеX0" != ."доX0"
              or ."подменаОтклонена" != true or ."образSHA256" == ."контрольSHA256"
              or any([."образSHA256",."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
              or (."кодировки" | length) != 1
              or ."кодировки"[0]."путь" != ["A64","control","exception","SMC_EX_exception"]
              or ."кодировки"[0]."поля" != {op0:"110",opc:"000",imm16:"0000000001010001",op2:"000",LL:"11"}
           then error("Неверная квитанция SMC на EL1") else . end
         | {receipt: (. + {"кодировка": ."кодировки"[0]}), success: 1, failure: null,
            wordExecution: (del(."кодировки") + {"поляКодировки": ."кодировки"[0]."поля"})}),
        (."проверкаCRC32VZ" | select(. != null)
         | {receipt: ., success: ."уровень", failure: null}),
        (."проверкаАтомиковVZ" | select(. != null) | . as $atomics
         | ."кодировки"[] | {receipt: {"кодировка": ., "слово": ."слово"},
                            success: $atomics."уровень",
                            failure: (if ."слово" == $atomics."словоОтказа"
                                      then $atomics."уровень" else null end)}),
        (."проверкаLDADDVZ" | select(. != null)
         | if ."сценарий" != "--vz-ldadd-ram" or ."уровень" != 1
              or ."до" != 41 or ."после" != 42
              or ."кодировка"."путь" != ["A64","ldst","memop","LDADD_64_memop"]
              or ."кодировка"."слово" != "f8220001"
              or ([."образSHA256", ."контрольSHA256"] | unique | length) != 2
              or any([."образSHA256", ."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
           then error("Неверная квитанция LDADD на EL1") else . end
         | {receipt: {"кодировка": ."кодировка", "слово": ."кодировка"."слово"},
            success: 1, failure: null}),
        (."проверкаBFMVZ" | select(. != null) | ."уровень" as $level
         | ."кодировки"[] | {receipt: {"кодировка": ., "слово": ."слово"},
                            success: $level, failure: null}),
        (({probe: ."проверка32БитныхФормVZ", scenario: "--vz-32-битные-формы-el0", count: 19},
          {probe: ."проверкаЛогическихФормVZ", scenario: "--vz-логические-формы-el0", count: 12},
          {probe: ."проверкаОднооперандныхФормVZ", scenario: "--vz-однооперандные-формы-el0", count: 11},
          {probe: ."проверкаФормСПереносомVZ", scenario: "--vz-формы-с-переносом-el0", count: 8},
          {probe: ."проверкаФормСоСтекомVZ", scenario: "--vz-формы-со-стеком-el0", count: 24},
          {probe: ."проверкаАрифметикиСоСдвигомVZ", scenario: "--vz-арифметика-со-сдвигом-el0", count: 8},
          {probe: ."проверкаБитовыхПолейVZ", scenario: "--vz-битовые-поля-el0", count: 12},
          {probe: ."проверкаУсловныхФормVZ", scenario: "--vz-условные-формы-el0", count: 16},
          {probe: ."проверкаЛогикиSIMDEL0VZ", scenario: "--vz-логика-simd-el0", count: 16, formCount: 8, simdLogical: true},
          {probe: ."проверкаАрифметикиSIMDEL0VZ", scenario: "--vz-арифметика-simd-el0", count: 42, formCount: 6, simdArithmetic: true},
          {probe: ."проверкаСравненийSIMDEL0VZ", scenario: "--vz-сравнения-simd-el0", count: 66, formCount: 10, simdCompare: true},
          {probe: ."проверкаСдвиговSIMDEL0VZ", scenario: "--vz-сдвиги-simd-el0", count: 56, formCount: 8, simdShift: true},
          {probe: ."проверкаПроизведенийSIMDEL0VZ", scenario: "--vz-произведения-simd-el0", count: 52, formCount: 10, simdProduct: true},
          {probe: ."проверкаПопарныхSIMDEL0VZ", scenario: "--vz-попарные-simd-el0", count: 67, formCount: 11, simdPair: true},
          {probe: ."проверкаПерестановокSIMDEL0VZ", scenario: "--vz-перестановки-simd-el0", count: 66, formCount: 7, simdPermute: true},
          {probe: ."проверкаТаблицSIMDEL0VZ", scenario: "--vz-таблицы-simd-el0", count: 16, formCount: 8, simdTable: true},
          {probe: ."проверкаУнарныхSIMDEL0VZ", scenario: "--vz-унарные-simd-el0", count: 30, formCount: 8, simdUnary: true},
          {probe: ."проверкаШириныSIMDEL0VZ", scenario: "--vz-ширина-simd-el0", count: 30, formCount: 5, simdWidth: true},
          {probe: ."проверкаЗнаковыхSIMDEL0VZ", scenario: "--vz-знаковые-simd-el0", count: 63, formCount: 9, simdSigned: true},
          {probe: ."проверкаНакопленияSIMDEL0VZ", scenario: "--vz-накопление-simd-el0", count: 38, formCount: 6, simdAccumulate: true},
          {probe: ."проверкаСлитойАрифметикиFPEL0VZ", scenario: "--vz-слитая-арифметика-fp-el0", count: 12, formCount: 12, scalarFPFused: true},
          {probe: ."проверкаПамятиSIMDEL0VZ", scenario: "--vz-память-simd-el0", count: 50, formCount: 50, simdRegisterMemory: true},
          {probe: ."проверкаСтруктурнойПамятиSIMDEL0VZ", scenario: "--vz-структурная-память-simd-el0", count: 28, formCount: 28, simdStructureMemory: true},
          {probe: ."проверкаПоэлементнойПамятиSIMDEL0VZ", scenario: "--vz-поэлементная-память-simd-el0", count: 72, formCount: 72, simdSingleMemory: true},
          {probe: ."проверкаПарнойПамятиSIMDEL0VZ", scenario: "--vz-парная-память-simd-el0", count: 24, formCount: 24, simdPairMemory: true},
          {probe: ."проверкаОставшейсяПамятиEL0VZ", scenario: "--vz-оставшаяся-память-el0", count: 18, formCount: 14, remainingMemory: true},
          {probe: ."проверкаНепосредственныхSIMDEL0VZ", scenario: "--vz-непосредственные-simd-el0", count: 16, formCount: 16, simdImmediate: true},
          {probe: ."проверкаПереносовSIMDEL0VZ", scenario: "--vz-переносы-simd-el0", count: 8, formCount: 8, simdInsert: true},
          {probe: ."проверкаСкалярныхСдвиговSIMDEL0VZ", scenario: "--vz-скалярные-сдвиги-simd-el0", count: 33, formCount: 11, simdScalarShift: true},
          {probe: ."проверкаСкалярныхПопарныхSIMDEL0VZ", scenario: "--vz-скалярные-попарные-simd-el0", count: 16, formCount: 11, simdScalarPair: true},
          {probe: ."проверкаСкалярногоНасыщенияSIMDEL0VZ", scenario: "--vz-скалярное-насыщение-simd-el0", count: 5, formCount: 5, simdScalarSaturation: true},
          {probe: ."проверкаСкалярногоFMOVEL0VZ", scenario: "--vz-скалярный-fmov-el0", count: 6, formCount: 3, scalarFmovImmediate: true},
          {probe: ."проверкаСкалярногоDUPEL0VZ", scenario: "--vz-скалярный-dup-el0", count: 4, formCount: 1, scalarDup: true},
          {probe: ."проверкаСкалярныхОперацийFP16EL0VZ", scenario: "--vz-скалярные-операции-fp16-el0", count: 9, formCount: 9, scalarSameFP16: true},
          {probe: ."проверкаВекторныхУнарныхFP16EL0VZ", scenario: "--vz-векторные-унарные-fp16-el0", count: 29, formCount: 29, vectorUnaryFP16: true},
          {probe: ."проверкаВекторныхДвухоперандныхFP16EL0VZ", scenario: "--vz-векторные-двухоперандные-fp16-el0", count: 24, formCount: 24, vectorBinaryFP16: true},
          {probe: ."проверкаAESEL0VZ", scenario: "--vz-aes-el0", count: 4, formCount: 4, cryptoAES: true},
          {probe: ."проверкаРасписанияSHAEL0VZ", scenario: "--vz-расписание-sha-el0", count: 3, formCount: 3, cryptoSHASchedule: true},
          {probe: ."проверкаПобитовыхОперацийSHA3EL0VZ", scenario: "--vz-побитовые-операции-sha3-el0", count: 4, formCount: 4, cryptoSHA3Bits: true},
          {probe: ."проверкаSHA512EL0VZ", scenario: "--vz-sha512-el0", count: 4, formCount: 4, cryptoSHA512: true},
          {probe: ."проверкаРаундовSHAEL0VZ", scenario: "--vz-раунды-sha-el0", count: 7, formCount: 7, cryptoSHARounds: true},
          {probe: ."проверкаСкалярныхУнарныхFP16EL0VZ", scenario: "--vz-скалярные-унарные-fp16-el0", count: 20, formCount: 20, scalarUnaryFP16: true},
          {probe: ."проверкаСкалярныхДвухоперандныхSIMDEL0VZ", scenario: "--vz-скалярные-двухоперандные-simd-el0", count: 40, formCount: 31, scalarBinarySIMD: true},
          {probe: ."проверкаСкалярныхУнарныхSIMDEL0VZ", scenario: "--vz-скалярные-унарные-simd-el0", count: 35, formCount: 35, scalarUnarySIMD: true},
          {probe: ."проверкаВекторныхДвухоперандныхFP32EL0VZ", scenario: "--vz-векторные-двухоперандные-fp32-el0", count: 29, formCount: 29, vectorBinaryFP32: true},
          {probe: ."проверкаВекторныхУнарныхSIMDEL0VZ", scenario: "--vz-векторные-унарные-simd-el0", count: 39, formCount: 39, vectorUnarySIMD: true},
          {probe: ."проверкаNZCVEL0VZ", scenario: "--vz-nzcv-el0", count: 3, formCount: 3, nzcv: true},
          {probe: ."проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario: "--vz-непосредственные-и-расширенные-псевдонимы-el0", count: 10},
          {probe: ."проверкаЛогическихПсевдонимовEL0VZ", scenario: "--vz-логические-псевдонимы-el0", count: 10},
          {probe: ."проверкаАрифметическихПсевдонимовEL0VZ", scenario: "--vz-арифметические-псевдонимы-el0", count: 12, formCount: 10},
          {probe: ."проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario: "--vz-операндные-псевдонимы-битовых-полей-el0", count: 15, formCount: 6},
          {probe: ."проверкаПсевдонимовУмноженияEL0VZ", scenario: "--vz-псевдонимы-умножения-el0", count: 8},
          {probe: ."проверкаНепосредственныхСдвиговВекторовEL0VZ", scenario: "--vz-непосредственные-сдвиги-векторов-el0", count: 30, formCount: 28, vectorImmediateShifts: true},
          {probe: ."проверкаСкалярныхСдвиговСНасыщениемEL0VZ", scenario: "--vz-скалярные-сдвиги-с-насыщением-el0", count: 13, scalarSaturatingShifts: true},
          {probe: ."проверкаЭлементовSIMDСПостиндексациейEL0VZ", scenario: "--vz-элементы-simd-с-постиндексацией-el0", count: 72, formCount: 36, simdLanePost: true},
          {probe: ."проверкаСтруктурSIMDСПостиндексациейEL0VZ", scenario: "--vz-структуры-simd-с-постиндексацией-el0", count: 14, simdStructuresPost: true},
          {probe: ."проверкаБайтовогоРегистровогоСмещенияEL0VZ", scenario: "--vz-регистровое-смещение-байта-simd-el0", count: 3, formCount: 3, simdByteRegoff: true},
          {probe: ."проверкаПсевдонимовБарьеровEL0VZ", scenario: "--vz-псевдонимы-барьеров-el0", count: 2, formCount: 1, barrierAliases: true},
          {probe: ."проверкаWFIEL1VZ", scenario: "--vz-wfi-el1", level: 1, count: 1, wfi: true},
          {probe: ."проверкаУсловныхПсевдонимовEL0VZ", scenario: "--vz-условные-псевдонимы-el0", count: 10, formCount: 6, condselAliases: true},
          {probe: ."проверкаESBИHINTEL0VZ", scenario: "--vz-esb-и-hint-el0", count: 2, esbHint: true},
          {probe: ."проверкаОтказовSYSИSYSLEL0VZ", scenario: "--vz-отказы-sys-и-sysl-el0", count: 2, rejection: true, sysRejections: true},
          {probe: ."проверкаОтказовИсключенийEL0VZ", scenario: "--vz-отказы-исключений-el0", count: 6, rejection: true, exceptionRejections: true},
          {probe: ."проверкаПодсказокPAuthEL0VZ", scenario: "--vz-подсказки-pauth-el0", count: 13, formCount: 13, pauthHints: true},
          {probe: ."проверкаБарьеровИПодсказокEL0VZ", scenario: "--vz-барьеры-и-подсказки-el0", count: 10, formCount: 10, barriersAndHints: true},
          {probe: ."проверкаИсключенийEL0VZ", scenario: "--vz-исключения-el0", count: 3, formCount: 3, guestExceptions: true},
          {probe: ."проверкаРасширеннойВекторнойАрифметикиEL0VZ", scenario: "--vz-расширенная-векторная-арифметика-el0", count: 6, formCount: 6, vectorSame2: true},
          {probe: ."проверкаРазношириннойАрифметикиSIMDEL0VZ", scenario: "--vz-разноширинная-арифметика-simd-el0", count: 26, formCount: 26, simdDiff: true},
          {probe: ."проверкаАрифметикиПоЭлементуSIMDEL0VZ", scenario: "--vz-арифметика-по-элементу-simd-el0", count: 16, formCount: 16, simdElement: true},
          {probe: ."проверкаСкалярнойАрифметикиПоЭлементуSIMDEL0VZ", scenario: "--vz-скалярная-арифметика-по-элементу-simd-el0", count: 7, formCount: 7, simdScalarElement: true},
          {probe: ."проверкаFPПоЭлементуSIMDEL0VZ", scenario: "--vz-fp-по-элементу-simd-el0", count: 24, formCount: 16, simdFPElement: true},
          {probe: ."проверкаСмешаннойАрифметикиПоЭлементуSIMDEL0VZ", scenario: "--vz-смешанная-арифметика-по-элементу-simd-el0", count: 7, formCount: 7, simdMixedElement: true},
          {probe: ."проверкаМасштабированныхFPEL0VZ", scenario: "--vz-масштабированные-fp-el0", count: 48, formCount: 24, scalarFPScaled: true},
          {probe: ."проверкаУсловныхFPEL0VZ", scenario: "--vz-условные-fp-el0", count: 23, formCount: 21, scalarFPConditional: true},
          {probe: ."проверкаОднооперандныхFPEL0VZ", scenario: "--vz-однооперандные-fp-el0", count: 47, formCount: 47, scalarFPUnary: true},
          {probe: ."проверкаСкалярнойАрифметикиFPEL0VZ", scenario: "--vz-скалярная-арифметика-fp-el0", count: 27, formCount: 27, scalarFPBinary: true},
          {probe: ."проверкаВещественныхСвёртокSIMDEL0VZ", scenario: "--vz-вещественные-свёртки-simd-el0", count: 12, formCount: 8, simdFPReduce: true},
          {probe: ."проверкаСвёртокSIMDEL0VZ", scenario: "--vz-свёртки-simd-el0", count: 35, formCount: 7, simdReduce: true},
          {probe: ."проверкаПреобразованийFPEL0VZ", scenario: "--vz-float2int-el0", count: 83, float2int: true},
          {probe: ."проверкаУмноженияИДеленияVZ", scenario: "--vz-умножение-и-деление-el0", count: 14},
          {probe: ."проверкаПамятиVZ", scenario: "--vz-память-el0", count: 13, family: ["A64","ldst","ldst_pos"]},
          {probe: ."проверкаИндексацииVZ", scenario: "--vz-индексация-el0", count: 26, memory: ["ldst_immpre","ldst_immpost"]},
          {probe: ."проверкаСмещенийVZ", scenario: "--vz-смещения-el0", count: 30, memory: ["ldst_unscaled","ldst_regoff"]},
          {probe: ."проверкаПарнойПамятиVZ", scenario: "--vz-пары-el0", count: 19,
           memory: ["ldstnapair_offs","ldstpair_off","ldstpair_pre","ldstpair_post"], elements: 2},
          {probe: ."проверкаЛитераловИLDTRVZ", scenario: "--vz-литералы-и-ldtr-el0", count: 16,
           memory: ["loadlit","ldst_unpriv"]},
          {probe: ."проверкаПрямыхПереходовVZ", scenario: "--vz-переходы-el0", count: 9, branches: true},
          {probe: ."проверкаPAuthДанныхEL0VZ", scenario: "--vz-pauth-данные-el0", count: 19, pauthData: true},
          {probe: ."проверкаFlagMнаEL0VZ", scenario: "--vz-flagm-el0", count: 5, formCount: 3, flagm: true},
          {probe: ."проверкаCASPнаEL1VZ", scenario: "--vz-casp-ram", level: 1, count: 8, compareSwapPair: true},
          {probe: ."проверкаRCpc2наEL1VZ", scenario: "--vz-rcpc2-ram", level: 1, count: 13, rcpc2: true},
          {probe: ."проверкаПарнойЭксклюзивнойПамятиEL1VZ", scenario: "--vz-exclusive-pair-ram", level: 1, count: 9, exclusivePair: true},
          {probe: ."проверкаЭксклюзивнойПамятиEL1VZ", scenario: "--vz-exclusive-ram", level: 1, count: 17, exclusive: true},
          {probe: ."проверкаSWPнаEL1VZ", scenario: "--vz-swp-ram", level: 1, count: 16, swap: true},
          {probe: ."проверкаLDADDФормНаEL1VZ", scenario: "--vz-ldadd-формы-ram", level: 1, count: 16, add: true},
          {probe: ."проверкаСистемныхПсевдонимовEL1VZ", scenario: "--vz-системные-псевдонимы-el1", level: 1, count: 7, formCount: 1, systemAliases: true},
          {probe: ."проверкаПсевдонимовЗаписиLSEEL1VZ", scenario: "--vz-lse-псевдонимы-записи-ram", level: 1, count: 64, lseStores: true},
          {probe: ."проверкаАтомарныхПреобразованийEL1VZ", scenario: "--vz-lse-преобразования-ram", level: 1, count: 112, transform: true},
          {probe: ."проверкаCASнаEL1VZ", scenario: "--vz-cas-ram", level: 1, count: 16, compareSwap: true},
          {probe: ."проверкаУпорядоченнойПамятиEL0VZ", scenario: "--vz-упорядоченная-память-el0", count: 8, limitedOrder: false},
          {probe: ."проверкаLORнаEL0VZ", scenario: "--vz-lor-el0", count: 8, limitedOrder: true},
          {probe: ."проверкаEXTRнаEL0VZ", scenario: "--vz-extr-el0", count: 4, formCount: 2, extract: true},
          {probe: ."проверкаCRCнаEL0VZ", scenario: "--vz-crc-el0", count: 8, crc: true},
          {probe: ."проверкаПеременныхСдвиговVZ", scenario: "--vz-переменные-сдвиги-el0", count: 8, variableShifts: true},
          {probe: ."проверкаАдресовPCVZ", scenario: "--vz-адреса-pc-el0", count: 4, pcAddresses: true},
          {probe: ."проверкаРегистровыхПереходовVZ", scenario: "--vz-регистровые-переходы-el0", count: 3, registerBranches: true},
          {probe: ."проверкаPACПереходовVZ", scenario: "--vz-pac-переходы-el0", count: 10, pacBranches: true},
          {probe: ."проверкаВозвратаEL1VZ", scenario: "--vz-возвраты-исключений-el1", level: 1, count: 3, exceptionReturnsEL1: true},
          {probe: ."проверкаОтказовВозвратаVZ", scenario: "--vz-возвраты-исключений-el0", count: 4, rejection: true, exceptionReturns: true},
          {probe: ."проверкаОтказовPAuthLRVZ", scenario: "--vz-pauth-lr-отказы-el0", count: 2, rejection: true, pauthLR: true},
          {probe: ."проверкаОтказаTEVVZ", scenario: "--vz-tev-отказ-el0", count: 1, rejection: true, tev: true},
          {probe: ."проверкаОтказаHBCVZ", scenario: "--vz-hbc-отказ-el0", count: 1, rejection: true, hbc: true},
          {probe: ."проверкаОтказовCSSCVZ", scenario: "--vz-cssc-отказы-el0", count: 6, rejection: true}) as $expected
         | $expected.probe | select(. != null)
         | if ."сценарий" != $expected.scenario or ."уровень" != ($expected.level // 0)
             or ($expected.family != null and any(."кодировки"[]; ."путь"[0:3] != $expected.family))
             or ($expected.memory != null and
                 ([."кодировки"[]."путь"] | sort) !=
                 ([$forms[] | select(."путь"[0:2] == ["A64","ldst"]
                    and (."путь"[2] as $family | ($expected.memory | index($family)) != null)
                    and (."операция" | endswith("_fpsimd") | not)
                    and ."ресурсыИнструкции"."эффектПамяти" != null
                    and (."ресурсыИнструкции"."эффектПамяти"."элементов" // 1) == ($expected.elements // 1))
                    | ."путь"] | sort))
             or ($expected.branches == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."путь"[0:2] == ["A64","control"]
                    and (."путь"[2] | IN("branch_imm","compbranch","condbranch","testbranch"))
                    and ."путь"[-1] != "BC_only_condbranch"
                    and ."ресурсыИнструкции"."полеПерехода" != null) | ."путь"] | sort)
                  or ."значения" != {"условныхФорм":7,"исходовНаФорму":2,"BLВозвращаетсяКСледующемуСлову":true}))
             or ($expected.pauthData == true and
                 (."слова" != ["dac103e9","dac113e9","dac10549","dac11549","dac10be9","dac11be9","dac10d49","dac11d49",
                                "dac123e9","dac133e9","dac127e9","dac137e9","dac12be9","dac13be9","dac12fe9","dac13fe9",
                                "dac143e9","dac147e9","9adf3149"]
                  or [."кодировки"[]."путь"] !=
                     ([("IA","IB","DA","DB","IZA","IZB","DZA","DZB") as $suffix | ("PAC","AUT") as $op
                        | ["A64","dpreg","dp_1src",($op + $suffix + (if ($suffix|length)==2 then "_64P" else "_64Z" end) + "_dp_1src")]]
                      + [["A64","dpreg","dp_1src","XPACI_64Z_dp_1src"],["A64","dpreg","dp_1src","XPACD_64Z_dp_1src"],
                         ["A64","dpreg","dp_2src","PACGA_64P_dp_2src"]])
                  or ."значения" != {"NZCV":"a0000000","парPACиAUT":8,"подписьИзменилаАдрес":true,"XPACВосстановилАдрес":true,"PACGAМладшие32Нулевые":true}))
             or ($expected.flagm == true and
                 (."слова" != ["ba1f8545","ba1f8540","ba1f854f","3a00094d","3a00494d"]
                  or [."кодировки"[]."путь"] !=
                     ([range(3) | ["A64","dpreg","rmif","RMIF_only_rmif"]]
                      + (["SETF8_only_setf","SETF16_only_setf"] | map(["A64","dpreg","setf",.])))
                  or ."значения" != {"RMIF":{"Rn":"8000000000000006","сдвиг":63,"маски":[5,0,15],"до":"a","после":["f","a","d"]},"SETF":{"Wn":["00000180","00010000"],"до":"2","после":["a","7"]}}))
             or ($expected.compareSwapPair == true and
                 (."слова" != ["08287d4c", "0828fd4c", "08687d4c", "0868fd4c", "48287fec", "4828ffec", "48687fec", "4868ffec"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."путь"[0:3] == ["A64","ldst","comswappr"]
                        and ."условиеПрофиля" == true
                        and ."ресурсыИнструкции"."эффектПамяти"."сравнениеИЗамена"."парныеПоля" == ["Rs","Rt"]) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[8,16],"база":["X10","SP"],"совпадениеПары":true,"несовпадениеКаждойПоловины":true,"соседняяПамятьСохранена":true}))
             or ($expected.rcpc2 == true and
                 (."слова" != ["191f8001","195f8001","199f8001","19df8001","591f8001","595f8001",
                                "599f8001","59df8001","991f8001","995f8001","999f8001","d91f8001","d95f8001"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and
                         ."путь"[0:3] == ["A64","ldst","ldapstl_unscaled"] and ."условиеПрофиля"==true) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "смещение":-8,"знаковоеРасширение":true,"нулевоеРасширение":true,"соседняяПамятьСохранена":true}))
             or ($expected.exclusivePair == true and
                 (."слова" != ["88230801","88238801","887f0801","887f8801",
                                "c8230801","c8238801","c87f0801","c87f8801","d5033f5f"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and
                         (."путь"[0:3] == ["A64","ldst","ldstexclp"] or
                          ."путь" == ["A64","control","barriers","CLREX_BN_barriers"])) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[8,16],"база":["X0"],
                     "статусЗаписи":0,"статусПослеCLREX":1,"соседняяПамятьСохранена":true}))
             or ($expected.exclusive == true and
                 (."слова" != ["08027c01","0802fc01","085f7c01","085ffc01",
                                "48027c01","4802fc01","485f7c01","485ffc01",
                                "88027c01","8802fc01","885f7c01","885ffc01",
                                "c8027c01","c802fc01","c85f7c01","c85ffc01","d5033f5f"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and
                         (."путь"[0:3] == ["A64","ldst","ldstexclr"] or
                          ."путь" == ["A64","control","barriers","CLREX_BN_barriers"])) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "статусЗаписи":0,"статусПослеCLREX":1,"соседняяПамятьСохранена":true}))
             or ($expected.simdLogical == true and
                 (([."кодировки"[]."путь"] | unique) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                    (."путь"[-1]|test("^(AND|BIC|ORR|ORN|EOR|BSL|BIT|BIF)_asimdsame_only$")) and
                    ."условиеПрофиля"==true) | ."путь"] | unique)
                  or any($forms[] | select(."тип"=="Instruction.Instruction" and
                      ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                      (."путь"[-1]|test("^(AND|BIC|ORR|ORN|EOR|BSL|BIT|BIF)_asimdsame_only$")));
                    (."путь"[-1]|test("^(BSL|BIT|BIF)_")) as $oldDestination |
                    (."ресурсыИнструкции"."поляЧтения"|sort) !=
                      (if $oldDestination then ["Rd","Rm","Rn"] else ["Rm","Rn"] end)
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"])
                  or (."кодировки" | group_by(."путь") | any(.[]; length!=2 or (map(."поля".Q)|sort)!=["0","1"]))
                  or (."слова"|unique|length)!=16
                  or ."значения" != {"форм":8,"шириныБайт":[8,16],"старшаяПоловина8BОбнулена":true}))
             or ($expected.simdArithmetic == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                    (."путь"[-1]|test("^(ADD|SUB|SQADD|SQSUB|UQADD|UQSUB)_asimdsame_only$")) and
                    ."условиеПрофиля"==true)] as $arithmetic |
                  ([."кодировки"[]."путь"]|unique) != ([$arithmetic[]."путь"]|unique)
                  or any($arithmetic[];
                    (."путь"[-1]|test("^[SU]Q")) as $saturation |
                    (."ресурсыИнструкции"."поляЧтения"|sort) != ["Rm","Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                       (if $saturation then ["FPSR.QC"] else [] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (map(."поля" | .Q + .size)|sort) != ["000","001","010","100","101","110","111"]))
                  or (."слова"|unique|length)!=42
                  or ."значения" != {"форм":6,"насыщениеУстанавливаетQC":true,"безНасыщенияQCСохранён":true}))
             or ($expected.simdShift == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                    (."путь"[-1]|test("^[SU]Q?R?SHL_asimdsame_only$")) and
                    ."условиеПрофиля"==true)] as $shifts |
                  ([."кодировки"[]."путь"]|unique) != ([$shifts[]."путь"]|unique)
                  or any($shifts[];
                    (."путь"[-1]|test("^[SU]Q")) as $saturation |
                    (."ресурсыИнструкции"."поляЧтения"|sort) != ["Rm","Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                       (if $saturation then ["FPSR.QC"] else [] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (map(."поля" | .Q + .size)|sort) != ["000","001","010","100","101","110","111"]))
                  or (."слова"|unique|length)!=56
                  or ."значения" != {"форм":8,"случаев":224,"битовСчётчика":8,"насыщениеУстанавливаетQC":true,"безНасыщенияQCСохранён":true}))
             or ($expected.simdCompare == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                    (."путь"[-1]|test("^(SMAX|SMIN|UMAX|UMIN|CMGT|CMGE|CMHI|CMHS|CMEQ|CMTST)_asimdsame_only$")) and
                    ."условиеПрофиля"==true)] as $comparisons |
                  ([."кодировки"[]."путь"]|unique) != ([$comparisons[]."путь"]|unique)
                  or any($comparisons[];
                    (."ресурсыИнструкции"."поляЧтения"|sort) != ["Rm","Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" != [])
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (if .[0]."путь"[-1]|startswith("CM") then ["000","001","010","100","101","110","111"]
                     else ["000","001","010","100","101","110"] end) as $grid |
                    (map(."поля" | .Q + .size)|sort) != $grid))
                  or (."слова"|unique|length)!=66
                  or ."значения" != {"форм":10,"минимумМаксимум":4,"сравнения":6,"старшаяПоловинаПриQ0Обнулена":true}))
             or ($expected.simdProduct == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                    (."путь"[-1]|test("^(MUL|MLA|MLS|PMUL|SABD|UABD|SABA|UABA|SQDMULH|SQRDMULH)_asimdsame_only$")) and
                    ."условиеПрофиля"==true)] as $products |
                  ([."кодировки"[]."путь"]|unique) != ([$products[]."путь"]|unique)
                  or any($products[];
                    (."путь"[-1]|test("^(MLA|MLS|SABA|UABA)_")) as $accumulate |
                    (."путь"[-1]|test("^SQR?DMULH_")) as $saturation |
                    (."ресурсыИнструкции"."поляЧтения"|sort) !=
                      (if $accumulate then ["Rd","Rm","Rn"] else ["Rm","Rn"] end)
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                      (if $saturation then ["FPSR.QC"] else [] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (.[0]."путь"[-1] | if startswith("PMUL_") then ["000","100"]
                     elif test("^SQR?DMULH_") then ["001","010","101","110"]
                     else ["000","001","010","100","101","110"] end) as $grid |
                    (map(."поля" | .Q + .size)|sort) != $grid))
                  or (."слова"|unique|length)!=52
                  or ."значения" != {"форм":10,"случаев":104,"накоплениеЧитаетRd":true,"насыщениеУстанавливаетQC":true}))
             or ($expected.simdPair == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdsame"] and
                    (."путь"[-1]|test("^(SHADD|SRHADD|SHSUB|UHADD|URHADD|UHSUB|ADDP|SMAXP|SMINP|UMAXP|UMINP)_asimdsame_only$")) and
                    ."условиеПрофиля"==true)] as $pair |
                  ([."кодировки"[]."путь"]|unique) != ([$pair[]."путь"]|unique)
                  or any($pair[];
                    (."ресурсыИнструкции"."поляЧтения"|sort) != ["Rm","Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" != [])
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (if .[0]."путь"[-1]=="ADDP_asimdsame_only" then ["000","001","010","100","101","110","111"]
                     else ["000","001","010","100","101","110"] end) as $grid |
                    (map(."поля" | .Q + .size)|sort) != $grid))
                  or (."слова"|unique|length)!=67
                  or ."значения" != {"форм":11,"случаев":134,"попарныхФорм":5,"половинныхФорм":6}))
             or ($expected.simdPermute == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ((."путь"[0:3]==["A64","simd_dp","asimdperm"] and (."путь"[-1]|test("^(UZP1|UZP2|TRN1|TRN2|ZIP1|ZIP2)_asimdperm_only$")))
                     or ."путь"==["A64","simd_dp","asimdext","EXT_asimdext_only"]) and
                    ."условиеПрофиля"==true)] as $permute |
                  ([."кодировки"[]."путь"]|unique) != ([$permute[]."путь"]|unique)
                  or any($permute[];
                    (."ресурсыИнструкции"."поляЧтения"|sort) != ["Rm","Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" != [])
                  or (."кодировки"|group_by(."путь")|any(.[];
                    if .[0]."путь"[-1]=="EXT_asimdext_only" then
                      (map(."поля" | .Q + .imm4)|sort) !=
                      ([range(8) | "0" + ([range(3;-1;-1) as $bit | (. / pow(2;$bit) | floor % 2 | tostring)]|join(""))]
                       + [range(16) | "1" + ([range(3;-1;-1) as $bit | (. / pow(2;$bit) | floor % 2 | tostring)]|join(""))])
                    else (map(."поля" | .Q + .size)|sort) != ["000","001","010","100","101","110","111"] end))
                  or (."слова"|unique|length)!=66
                  or ."значения" != {"форм":7,"перестановок":42,"смещенийEXT":24}))
             or ($expected.simdTable == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdtbl"] and ."условиеПрофиля"==true)] as $tables |
                  ([."кодировки"[]."путь"]|unique) != ([$tables[]."путь"]|unique)
                  or any($tables[];
                    (."путь"[-1]|startswith("TBX_")) as $preserve |
                    (."ресурсыИнструкции"."поляЧтения"|sort) !=
                      (if $preserve then ["Rd","Rm","Rn"] else ["Rm","Rn"] end)
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" != [])
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (.[0]."путь"[-1]|split("_")[-1]|tonumber) as $length |
                    (["00","01","10","11"][$length-1]) as $field |
                    (map(."поля" | .Q + .len)|sort) != ["0"+$field,"1"+$field]
                    or any(.[]; ."поля".Rn!="11110")))
                  or (."слова"|unique|length)!=16
                  or ."значения" != {"форм":8,"случаев":76,"переходЧерезV31":true,"TBXСохраняетБайты":true}))
             or ($expected.simdUnary == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
                    (."путь"[-1]|test("^(REV16|REV32|REV64|CNT|RBIT|NOT|CLS|CLZ)_asimdmisc_R$")) and ."условиеПрофиля"==true)] as $unary |
                  ([."кодировки"[]."путь"]|unique) != ([$unary[]."путь"]|unique)
                  or any($unary[];
                    ."ресурсыИнструкции"."поляЧтения" != ["Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" != [])
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (.[0]."путь"[-1] | split("_")[0] |
                      if IN("REV64","CLS","CLZ") then ["000","001","010","100","101","110"]
                      elif .=="REV32" then ["000","001","100","101"]
                      elif .=="RBIT" then ["001","101"] else ["000","100"] end) as $grid |
                    (map(."поля" | .Q + .size)|sort) != $grid))
                  or (."слова"|unique|length)!=30
                  or ."значения" != {"форм":8,"случаев":60,"FPSRСохранён":true}))
             or ($expected.simdWidth == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
                    (."путь"[-1]|test("^(XTN|SQXTN|SQXTUN|UQXTN|SHLL)_asimdmisc_[NS]$")) and ."условиеПрофиля"==true)] as $width |
                  ([."кодировки"[]."путь"]|unique) != ([$width[]."путь"]|unique)
                  or any($width[];
                    (."путь"[-1]|startswith("SHLL_")) as $widen |
                    (."путь"[-1]|test("^(SQXTN|SQXTUN|UQXTN)_")) as $saturation |
                    (."ресурсыИнструкции"."поляЧтения"|sort) !=
                      (if $widen then ["Rn"] else ["Rd","Rn"] end)
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                      (if $saturation then ["FPSR.QC"] else [] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (map(."поля" | .Q + .size)|sort) != ["000","001","010","100","101","110"]))
                  or (."слова"|unique|length)!=30
                  or ."значения" != {"форм":5,"случаев":60,"половиныПоQ":true,"насыщениеУстанавливаетQC":true}))
             or ($expected.simdSigned == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
                    (."путь"[-1]|test("^(ABS|NEG|SQABS|SQNEG|CMGT|CMGE|CMEQ|CMLE|CMLT)_asimdmisc_[RZ]$")) and ."условиеПрофиля"==true)] as $signed |
                  ([."кодировки"[]."путь"]|unique) != ([$signed[]."путь"]|unique)
                  or any($signed[];
                    (."путь"[-1]|test("^(SQABS|SQNEG)_")) as $saturation |
                    ."ресурсыИнструкции"."поляЧтения" != ["Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                      (if $saturation then ["FPSR.QC"] else [] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (map(."поля" | .Q + .size)|sort) != ["000","001","010","100","101","110","111"]))
                  or (."слова"|unique|length)!=63
                  or ."значения" != {"форм":9,"случаев":126,"сравненийСНулём":5,"насыщениеУстанавливаетQC":true}))
             or ($expected.simdAccumulate == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdmisc"] and
                    (."путь"[-1]|test("^(SADDLP|UADDLP|SADALP|UADALP|SUQADD|USQADD)_asimdmisc_[PR]$")) and ."условиеПрофиля"==true)] as $accumulate |
                  ([."кодировки"[]."путь"]|unique) != ([$accumulate[]."путь"]|unique)
                  or any($accumulate[];
                    (."путь"[-1]|test("^(SUQADD|USQADD)_")) as $saturation |
                    (."путь"[-1]|test("^(SADALP|UADALP|SUQADD|USQADD)_")) as $readsDestination |
                    (."ресурсыИнструкции"."поляЧтения"|sort) !=
                      (if $readsDestination then ["Rd","Rn"] else ["Rn"] end)
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                      (if $saturation then ["FPSR.QC"] else [] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (if .[0]."путь"[-1]|test("^(SUQADD|USQADD)_") then ["000","001","010","100","101","110","111"]
                     else ["000","001","010","100","101","110"] end) as $grid |
                    (map(."поля" | .Q + .size)|sort) != $grid))
                  or (."слова"|unique|length)!=38
                  or ."значения" != {"форм":6,"случаев":76,"попарныхФорм":4,"насыщаемыхФорм":2}))
             or ($expected.simdReduce == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdall"] and
                    (."путь"[-1]|test("^(ADDV|SADDLV|UADDLV|SMAXV|SMINV|UMAXV|UMINV)_asimdall_only$")) and ."условиеПрофиля"==true)] as $reductions |
                  ([."кодировки"[]."путь"]|unique) != ([$reductions[]."путь"]|unique)
                  or any($reductions[];
                    ."ресурсыИнструкции"."поляЧтения" != ["Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != []
                    or ."ресурсыИнструкции"."состояниеЗаписи" != [])
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (map(."поля" | .Q + .size)|sort) != ["000","001","100","101","110"]))
                  or (."слова"|unique|length)!=35
                  or ."значения" != {"форм":7,"случаев":70,"расширяющихФорм":2,"скалярныйРезультат":true}))
             or ($expected.simdFPReduce == true and
                 ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","asimdall"] and
                    (."путь"[-1]|test("^F(MIN|MAX)(NM)?V_asimdall_only_(H|SD)$")) and ."условиеПрофиля"==true)] as $reductions |
                  ([."кодировки"[]."путь"]|unique) != ([$reductions[]."путь"]|unique)
                  or any($reductions[];
                    ."ресурсыИнструкции"."поляЧтения" != ["Rn"]
                    or ."ресурсыИнструкции"."поляЗаписи" != ["Rd"]
                    or ."ресурсыИнструкции"."состояниеЧтения" != ["FPCR"]
                    or ."ресурсыИнструкции"."состояниеЗаписи" !=
                      (if ."путь"[-1]|endswith("_H") then ["FPSR.IOC"] else ["FPSR.IOC","FPSR.IDC"] end))
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (if .[0]."путь"[-1]|endswith("_H") then [["0",null],["1",null]] else [["1","0"]] end) as $grid |
                    (map(."поля" | [.Q,.sz])|sort) != $grid))
                  or (."слова"|unique|length)!=12
                  or ."значения" != {"форм":8,"случаев":84,"сигнальныхNaN":12,"денормалейFP16":8,"денормалейFP32":4}))
             or ($expected.scalarFPBinary == true and
                 (([."кодировки"[]."путь"]|sort) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","floatdp2"] and
                    (."путь"[-1]|test("^F(MUL|DIV|ADD|SUB|MAX|MIN|MAXNM|MINNM|NMUL)_[HSD]_floatdp2$")) and ."условиеПрофиля"==true) | ."путь"]|sort)
                  or any(."кодировки"[]; ."поля".ftype != ({"H":"11","S":"00","D":"01"}[."путь"[-1]|split("_")[1]]))
                  or (."слова"|unique|length)!=27
                  or ."значения" != {"форм":27,"случаев":54,"невернаяОперация":3,"делениеНаНоль":3,"сравненияNaN":12,"округление":9}))
             or ($expected.scalarFPUnary == true and
                 (([."кодировки"[]."путь"]|sort) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","floatdp1"] and ."условиеПрофиля"==true) | ."путь"]|sort)
                  or (."слова"|unique|length)!=47
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and
                       ."путь"[0:3]==["A64","simd_dp","floatdp1"] and ."условиеПрофиля"==true)
                       | ."ресурсыИнструкции"."состояниеЗаписи"] | group_by(.) | map([.[0],length]))
                     != [[[],9],[["FPSR"],38]]
                  or ."значения" != {"форм":47,"случаев":47,"преобразованийШирины":6,"округлений":29}))
             or ($expected.scalarFPFused == true and
                 (([."кодировки"[]."путь"]|sort) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","floatdp3"] and ."условиеПрофиля"==true) | ."путь"]|sort)
                  or (."слова"|unique|length)!=12
                  or ."значения" != {"форм":12,"случаев":24,"одноОкругление":12}))
             or ($expected.scalarFPConditional == true and
                 (([."кодировки"[]."путь"]|unique) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:2]==["A64","simd_dp"] and (."путь"[2]|IN("floatcmp","floatccmp","floatsel"))
                    and ."условиеПрофиля"==true) | ."путь"]|unique)
                  or ([."кодировки"[] | select(."путь"[-1]=="FCSEL_S_floatsel") | ."поля".cond]|sort) != ["0000","1110","1111"]
                  or (."слова"|unique|length)!=23
                  or ."значения" != {"форм":21,"случаев":50,"всегда":2}))
             or ($expected.scalarFPScaled == true and
                 (([."кодировки"[]."путь"]|unique) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","float2fix"] and ."условиеПрофиля"==true) | ."путь"]|unique)
                  or (."кодировки"|group_by(."путь")|any(.[];
                    (if .[0]."поля".sf=="0" then ["100000","111110"] else ["000000","111110"] end) as $grid |
                    (map(."поля".scale)|sort) != $grid))
                  or (."слова"|unique|length)!=48
                  or ."значения" != {"форм":24,"случаев":48,"предельныхМасштабов":24}))
             or ($expected.simdStructureMemory == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:2] == ["A64","ldst"]
                    and (."путь"[2] | IN("asisdlse","asisdlsep"))) | ."путь"] | sort)
                  or (."слова" | unique | length) != 28
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and
                       ."путь"[0:2]==["A64","ldst"] and (."путь"[2]|IN("asisdlse","asisdlsep")))
                       | ."ресурсыИнструкции"."эффектСтруктурыSIMD"."чередование"] | group_by(.) | map([.[0],length]))
                     != [[1,24],[2,6],[3,6],[4,6]]
                  or ."значения" != {"форм":28,"случаев":28,"способовАдресации":2}))
             or ($expected.simdSingleMemory == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:2] == ["A64","ldst"]
                    and (."путь"[2] | IN("asisdlso","asisdlsop"))) | ."путь"] | sort)
                  or (."слова" | unique | length) != 72
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and
                       ."путь"[0:3]==["A64","ldst","asisdlso"] and ."условиеПрофиля"==true)
                       | ."ресурсыИнструкции"."эффектСтруктурыSIMD"."элемент"] | group_by(.) | map([.[0],length]))
                     != [["полоса",32],["репликация",4]]
                  or ."значения" != {"форм":72,"случаев":72,"способовАдресации":2}))
             or ($expected.simdImmediate == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asimdimm"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 16
                  or ."значения" != {"форм":16,"случаев":16,"битРезультата":128}))
             or ($expected.vectorSame2 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asimdsame2"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 6
                  or any(."кодировки"[]; ."поля".Q != "1")
                  or ."значения" != {"форм":6,"случаев":6,"битВектора":128}))
             or ($expected.vectorUnaryFP16 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asimdmiscfp16"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 29
                  or any(."кодировки"[]; ."поля".Q != "1")
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and ."условиеПрофиля"==true
                       and ."путь"[0:3]==["A64","simd_dp","asimdmiscfp16"])
                       | [."ресурсыИнструкции"."поляЧтения",."ресурсыИнструкции"."состояниеЗаписи"]]
                      | group_by(.) | map([.[0],length]))
                     != [[[["Rn"],[]],2],[[["Rn"],["FPSR"]],27]]
                  or ."значения" != {"форм":29,"случаев":29,"битВектора":128}))
             or ($expected.vectorBinaryFP16 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asimdsamefp16"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 24
                  or any(."кодировки"[]; ."поля".Q != "1")
                  or ."значения" != {"форм":24,"случаев":24,"битВектора":128}))
             or ($expected.cryptoAES == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","cryptoaes"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 4
                  or ."значения" != {"форм":4,"случаев":4,"битВектора":128}))
             or ($expected.cryptoSHARounds == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","cryptosha3"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 7
                  or ."значения" != {"форм":7,"случаев":7,"битВектора":128}))
             or ($expected.guestExceptions == true and
                 (."слова" != ["d4224680","00000314","d4006421"]
                  or [."кодировки"[]."путь"] != [
                     ["A64","control","exception","BRK_EX_exception"],
                     ["A64","reserved","perm_undef","UDF_only_perm_undef"],
                     ["A64","control","exception","SVC_EX_exception"]]
                  or ."значения" != {"форм":3,"случаев":3}))
             or ($expected.barriersAndHints == true and
                 (."слова" != ["d503201f","d503203f","d503209f","d50320bf","d503205f","d5033bbf","d5033b9f","d5033fdf","d50330ff","d503229f"]
                  or [."кодировки"[]."путь"] != [
                     ["A64","control","hints","NOP_HI_hints"],
                     ["A64","control","hints","YIELD_HI_hints"],
                     ["A64","control","hints","SEV_HI_hints"],
                     ["A64","control","hints","SEVL_HI_hints"],
                     ["A64","control","hints","WFE_HI_hints"],
                     ["A64","control","barriers","DMB_BO_barriers"],
                     ["A64","control","barriers","DSB_BO_barriers"],
                     ["A64","control","barriers","ISB_BI_barriers"],
                     ["A64","control","barriers","SB_only_barriers"],
                     ["A64","control","hints","CSDB_HI_hints"]]
                  or ."значения" != {"форм":10,"случаев":1,"значениеПамяти":42}))
             or ($expected.pauthHints == true and
                 (."слова" != ["d503211f","d503219f","d503215f","d50321df","d503231f","d503239f","d503235f","d50323df","d503233f","d50323bf","d503237f","d50323ff","d50320ff"]
                  or [."кодировки"[]."путь"] != [
                     ["A64","control","hints","PACIA1716_HI_hints"],
                     ["A64","control","hints","AUTIA1716_HI_hints"],
                     ["A64","control","hints","PACIB1716_HI_hints"],
                     ["A64","control","hints","AUTIB1716_HI_hints"],
                     ["A64","control","hints","PACIAZ_HI_hints"],
                     ["A64","control","hints","AUTIAZ_HI_hints"],
                     ["A64","control","hints","PACIBZ_HI_hints"],
                     ["A64","control","hints","AUTIBZ_HI_hints"],
                     ["A64","control","hints","PACIASP_HI_hints"],
                     ["A64","control","hints","AUTIASP_HI_hints"],
                     ["A64","control","hints","PACIBSP_HI_hints"],
                     ["A64","control","hints","AUTIBSP_HI_hints"],
                     ["A64","control","hints","XPACLRI_HI_hints"]]
                  or ."значения" != {"форм":13,"случаев":7}))
             or ($expected.esbHint == true and
                 (."слова" != ["d503221f","d5032fff"]
                  or [."кодировки"[]."путь"] != [["A64","control","hints","ESB_HI_hints"],["A64","control","hints","HINT_HM_hints"]]
                  or ."значения" != {"форм":2,"случаев":2}))
             or ($expected.sysRejections == true and
                 (."слова" != ["d508001f","d5280009"]
                  or [."кодировки"[]."путь"] != [["A64","control","systeminstrs","SYS_CR_systeminstrs"],["A64","control","systeminstrs","SYSL_RC_systeminstrs"]]
                  or ."значения" != {"форм":2,"случаев":2}))
             or ($expected.condselAliases == true and
                 (."слова" != ["1a9f17fe","1a82145e","5a9f13fe","5a82105e","5a82145e","9a9f17fe","9a82145e","da9f13fe","da82105e","da82145e"]
                  or [."кодировки"[]."путь"] != [
                     ["A64","dpreg","condsel","CSINC_32_condsel"],
                     ["A64","dpreg","condsel","CSINC_32_condsel"],
                     ["A64","dpreg","condsel","CSINV_32_condsel"],
                     ["A64","dpreg","condsel","CSINV_32_condsel"],
                     ["A64","dpreg","condsel","CSNEG_32_condsel"],
                     ["A64","dpreg","condsel","CSINC_64_condsel"],
                     ["A64","dpreg","condsel","CSINC_64_condsel"],
                     ["A64","dpreg","condsel","CSINV_64_condsel"],
                     ["A64","dpreg","condsel","CSINV_64_condsel"],
                     ["A64","dpreg","condsel","CSNEG_64_condsel"]]
                  or any(."кодировки"[]; ."поля".cond != "0001" or ."поля".Rd != "11110"
                     or ."поля".Rn != ."поля".Rm
                     or (if (."слово" | IN("1a9f17fe","5a9f13fe","9a9f17fe","da9f13fe"))
                         then ."поля".Rn != "11111" else ."поля".Rn != "00010" end))
                  or ."значения" != {"форм":10,"случаев":20}))
             or ($expected.wfi == true and
                 (."слова" != ["d503207f"]
                  or [."кодировки"[]."путь"] != [["A64","control","hints","WFI_HI_hints"]]
                  or ."значения" != {"форм":1,"случаев":1,"irq":27,"возвратПослеWFI":true}
                  or has("классИсключения")))
             or ($expected.barrierAliases == true and
                 (."слова" != ["d503309f","d503349f"]
                  or any(."кодировки"[]; ."путь" != ["A64","control","barriers","DSB_BO_barriers"])
                  or [."кодировки"[]."поля".CRm] != ["0000","0100"]
                  or ."значения" != {"форм":2,"случаев":2,"чтения":[42,77]}))
             or ($expected.simdByteRegoff == true and
                 (."слова" != ["3c62681e","3c22681e","f8a27800"]
                  or [."кодировки"[]."путь"] != [
                     ["A64","ldst","ldst_regoff","LDR_B_ldst_regoff"],
                     ["A64","ldst","ldst_regoff","STR_B_ldst_regoff"],
                     ["A64","ldst","ldst_regoff","PRFM_P_ldst_regoff"]]
                  or any(."кодировки"[]; ."поля".option != "011" or ."поля".Rn != "00000" or ."поля".Rm != "00010")
                  or [."кодировки"[]."поля" | [.S,.Rt]] != [["0","11110"],["0","11110"],["1","00000"]]
                  or ."значения" != {"форм":3,"случаев":1,"байтЗагрузки":68,"словоПослеЗаписи":"8877a55544332211"}))
             or ($expected.simdStructuresPost == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","ldst","asisdlsep"]
                     and has("областьОперандов")) | ."путь"] | sort)
                  or any(."кодировки"[]; ."поля".Rn != "00000" or ."поля".Rt != "10100" or ."поля".Rm != "11111" or ."поля".Q != "1" or ."поля".size != "00")
                  or ."значения" != {"форм":14,"случаев":14}))
             or ($expected.simdLanePost == true and
                 (([."кодировки"[:36][]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","ldst","asisdlsop"]
                     and has("областьОперандов")) | ."путь"] | sort)
                  or ([."кодировки"[:36][]."путь"] != [."кодировки"[36:][]."путь"])
                  or any(."кодировки"[]; ."поля".Rn != "00000" or ."поля".Rt != "10100")
                  or any(."кодировки"[:36][]; ."поля".Rm != "11111")
                  or any(."кодировки"[36:][]; ."поля".Rm != "00110")
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and
                       ."путь"[0:3]==["A64","ldst","asisdlsop"])
                       | ."ресурсыИнструкции"."эффектСтруктурыSIMD"."элемент"] | group_by(.) | map([.[0],length]))
                     != [["полоса",64],["репликация",8]]
                  or ."значения" != {"форм":72,"случаев":72,"непосредственных":36,"регистровых":36,"добавкаШага":16}))
             or ($expected.scalarSaturatingShifts == true and
                 (."слова" != ["5f4177be","5f3f97be","5f3f9fbe","5f3ee7be","5f3effbe","7f4167be","7f4177be","7f3f87be","7f3f8fbe","7f3f97be","7f3f9fbe","7f3ee7be","7f3effbe"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","simd_dp","asisdshf"]
                         and has("областьОперандов")) | ."путь"] | sort)
                  or any(."кодировки"[]; ."поля".Rn != "11101" or ."поля".Rd != "11110"
                     or (if (."путь"[-1]|endswith("_R")) then [."поля".immh,."поля".immb] != ["1000","001"]
                         elif (."путь"[-1]|endswith("_N")) then [."поля".immh,."поля".immb] != ["0111","111"]
                         else [."поля".immh,."поля".immb] != ["0111","110"] end))
                  or ."значения" != {"форм":13,"случаев":13,"проверкаFPSR":true}))
             or ($expected.vectorImmediateShifts == true and
                 (."слова" != ["4f7f07be","4f7f17be","4f7f27be","4f7f37be","4f4157be","4f4177be","0f3f87be","0f3f8fbe","0f3f97be","0f3f9fbe","0f21a7be","0f3ee7be","0f3effbe","6f7f07be","6f7f17be","6f7f27be","6f7f37be","6f7f47be","6f4157be","6f4167be","6f4177be","2f3f87be","2f3f8fbe","2f3f97be","2f3f9fbe","2f21a7be","2f3ee7be","2f3effbe","0f20a7be","2f20a7be"]
                  or ([."кодировки"[]."путь"] | unique) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and ."путь"[0:3] == ["A64","simd_dp","asimdshf"]
                         and has("областьОперандов")) | ."путь"] | sort)
                  or any(."кодировки"[]; ."поля".Rn != "11101" or ."поля".Rd != "11110"
                     or (if (."путь"[-1]|endswith("_L")) then [."поля".Q,."поля".immh,."поля".immb] !=
                             ["0","0100",(if ."слово" | IN("0f20a7be","2f20a7be") then "000" else "001" end)]
                         elif (."путь"[-1]|endswith("_N")) then [."поля".Q,."поля".immh,."поля".immb] != ["0","0111","111"]
                         elif (."путь"[-1]|endswith("_C")) then [."поля".Q,."поля".immh,."поля".immb] != ["0","0111","110"]
                         elif (."путь"[-1]|test("^(SHL|SLI|[SU]QSHL|SQSHLU)_")) then [."поля".Q,."поля".immh,."поля".immb] != ["1","1000","001"]
                         else [."поля".Q,."поля".immh,."поля".immb] != ["1","1111","111"] end))
                  or ."значения" != {"форм":28,"случаев":30,"проверкаFPSR":true}))
             or ($expected.nzcv == true and
                 (."слова" != ["d500401f","d500405f","d500403f"]
                  or [."кодировки"[]."путь"] != [
                     ["A64","control","pstate","CFINV_M_pstate"],
                     ["A64","control","pstate","AXFLAG_M_pstate"],
                     ["A64","control","pstate","XAFLAG_M_pstate"]]
                  or ."значения" != {"форм":3,"случаев":48}))
             or ($expected.vectorUnarySIMD == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction" and ."условиеПрофиля" == true
                    and ."путь"[0:3] == ["A64","simd_dp","asimdmisc"]
                    and (."путь"[-1]|test("^(F|SCVTF_|UCVTF_|URECPE_|URSQRTE_|NOT_)"))) | ."путь"] | sort)
                  or (."слова" | unique | length) != 39
                  or any(."кодировки"[]; ."поля".Q != "0")
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and ."условиеПрофиля"==true
                       and ."путь"[0:3]==["A64","simd_dp","asimdmisc"]
                       and (."путь"[-1]|test("^(F|SCVTF_|UCVTF_|URECPE_|URSQRTE_)")))
                       | ."ресурсыИнструкции"."состояниеЗаписи"] | group_by(.) | map([.[0],length]))
                     != [[[],4],[["FPSR"],34]]
                  or ."значения" != {"форм":39,"случаев":39}))
             or ($expected.vectorBinaryFP32 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction" and ."условиеПрофиля" == true
                    and ."путь"[0:3] == ["A64","simd_dp","asimdsame"]
                    and (."путь"[-1]|test("^(F|ORR_)"))) | ."путь"] | sort)
                  or (."слова" | unique | length) != 29
                  or any(."кодировки"[]; ."поля".Q != "1")
                  or ."значения" != {"форм":29,"случаев":29,"битВектора":128}))
             or ($expected.scalarUnarySIMD == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asisdmisc"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 35
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and ."условиеПрофиля"==true
                       and ."путь"[0:3]==["A64","simd_dp","asisdmisc"])
                       | ."ресурсыИнструкции"."состояниеЗаписи"] | group_by(.) | map([.[0],length]))
                     != [[[],7],[["FPSR"],21],[["FPSR.QC"],7]]
                  or ."значения" != {"форм":35,"случаев":35}))
             or ($expected.scalarBinarySIMD == true and
                 (([."кодировки"[]."путь"] | unique) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asisdsame"]) | ."путь"] | unique)
                  or (."слова" | unique | length) != 40
                  or any(."кодировки" | group_by(."путь")[] | select(.[0]."путь"[-1]|startswith("F"));
                         (map(."поля".sz) | sort) != ["0","1"])
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and ."условиеПрофиля"==true
                       and ."путь"[0:3]==["A64","simd_dp","asisdsame"])
                       | ."ресурсыИнструкции"."состояниеЗаписи"] | group_by(.) | map([.[0],length]))
                     != [[[],12],[["FPSR"],9],[["FPSR.QC"],10]]
                  or ."значения" != {"форм":31,"случаев":46,"кодировок":40}))
             or ($expected.scalarUnaryFP16 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asisdmiscfp16"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 20
                  or ."значения" != {"форм":20,"случаев":20,"ширина":16}))
             or ($expected.cryptoSHA512 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  [["A64","simd_dp","cryptosha512_2","SHA512SU0_VV2_cryptosha512_2"],
                   ["A64","simd_dp","cryptosha512_3","SHA512H2_QQV_cryptosha512_3"],
                   ["A64","simd_dp","cryptosha512_3","SHA512H_QQV_cryptosha512_3"],
                   ["A64","simd_dp","cryptosha512_3","SHA512SU1_VVV2_cryptosha512_3"]]
                  or (."слова" | unique | length) != 4
                  or ."значения" != {"форм":4,"случаев":4,"битВектора":128}))
             or ($expected.cryptoSHA3Bits == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  [["A64","simd_dp","crypto3_imm6","XAR_VVV2_crypto3_imm6"],
                   ["A64","simd_dp","crypto4","BCAX_VVV16_crypto4"],
                   ["A64","simd_dp","crypto4","EOR3_VVV16_crypto4"],
                   ["A64","simd_dp","cryptosha512_3","RAX1_VVV2_cryptosha512_3"]]
                  or (."слова" | unique | length) != 4
                  or [."кодировки"[] | select(."путь"[-1]=="XAR_VVV2_crypto3_imm6") | ."поля".imm6] != ["000011"]
                  or ."значения" != {"форм":4,"случаев":4,"битВектора":128}))
             or ($expected.cryptoSHASchedule == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","cryptosha2"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 3
                  or ."значения" != {"форм":3,"случаев":3,"битВектора":128}))
             or ($expected.scalarSameFP16 == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asisdsamefp16"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 9
                  or ."значения" != {"форм":9,"случаев":9,"ширина":16}))
             or ($expected.scalarDup == true and
                 (([."кодировки"[]."путь"] | unique) != [["A64","simd_dp","asisdone","DUP_asisdone_only"]]
                  or (."слова" | unique | length) != 4
                  or ([."кодировки"[]."поля".imm5] | sort) != ["11000","11100","11110","11111"]
                  or ."значения" != {"форм":1,"случаев":4,"ширины":[8,16,32,64]}))
             or ($expected.scalarFmovImmediate == true and
                 (([."кодировки"[]."путь"] | unique) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","floatimm"]) | ."путь"] | unique)
                  or (."слова" | unique | length) != 6
                  or any(."кодировки" | group_by(."путь")[]; (map(."поля".imm8) | sort) != ["01110000","10000000"])
                  or ."значения" != {"форм":3,"случаев":6,"ширины":[16,32,64]}))
             or ($expected.simdScalarSaturation == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:2] == ["A64","simd_dp"]
                    and (."путь"[2] | IN("asisddiff","asisdsame2"))) | ."путь"] | sort)
                  or (."слова" | unique | length) != 5
                  or ."значения" != {"форм":5,"случаев":10,"насыщений":5}))
             or ($expected.simdScalarPair == true and
                 (([."кодировки"[]."путь"] | unique) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asisdpair"]) | ."путь"] | unique)
                  or (."слова" | unique | length) != 16
                  or any(."кодировки" | group_by(."путь")[] | select(.[0]."путь"[-1] | endswith("_SD"));
                         (map(."поля".sz) | sort) != ["0","1"])
                  or ."значения" != {"форм":11,"случаев":16,"ширины":[16,32,64]}))
             or ($expected.simdScalarShift == true and
                 (([."кодировки"[]."путь"] | unique) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asisdshf"]) | ."путь"] | unique)
                  or (."слова" | unique | length) != 33
                  or any(."кодировки" | group_by(."путь")[];
                       (if .[0]."путь"[-1] | test("^(SHL|SLI)_") then ["1000000","1000111","1111111"]
                        else ["1000000","1111001","1111111"] end) as $grid
                       | (map(."поля".immh + ."поля".immb) | sort) != $grid)
                  or ."значения" != {"форм":11,"случаев":33,"влево":[0,7,63],"вправо":[1,7,64]}))
             or ($expected.simdInsert == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:3] == ["A64","simd_dp","asimdins"]) | ."путь"] | sort)
                  or (."слова" | unique | length) != 8
                  or ."значения" != {"форм":8,"случаев":8}))
             or ($expected.remainingMemory == true and
                 (([."кодировки"[]."путь"[-1]] | sort) !=
                  (["LDR_S_loadlit","LDR_S_loadlit","LDR_D_loadlit","LDR_D_loadlit","LDR_Q_loadlit","LDR_Q_loadlit",
                    "PRFM_P_loadlit","PRFM_P_loadlit","LDAPRB_32L_memop","LDAPRH_32L_memop","LDAPR_32L_memop","LDAPR_64L_memop",
                    "PRFUM_P_ldst_unscaled","PRFM_P_ldst_pos","LDRAA_64_ldst_pac","LDRAA_64W_ldst_pac","LDRAB_64_ldst_pac","LDRAB_64W_ldst_pac"] | sort)
                  or (."слова" | unique | length) != 18
                  or ."значения" != {"форм":14,"случаев":18,"литеральных":4,"RCpc":4,"PAuth":4,"предвыборкиПоБазе":2}))
             or ($expected.simdPairMemory == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип" == "Instruction.Instruction"
                    and ."условиеПрофиля" == true and ."путь"[0:2] == ["A64","ldst"]
                    and (."путь"[-1]|test("^(LD|ST)(P_[SDQ]_ldstpair_(off|post|pre)|NP_[SDQ]_ldstnapair_offs)$"))) | ."путь"] | sort)
                  or (."слова" | unique | length) != 24
                  or ."значения" != {"форм":24,"случаев":24,"способовАдресации":4}))
             or ($expected.simdRegisterMemory == true and
                 (([."кодировки"[]."путь"]|sort) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:2]==["A64","ldst"] and (."путь"[-1]|test("^((LDR|STR)_[BHQSD]_ldst_(pos|immpre|immpost)|(LDUR|STUR)_[BHQSD]_ldst_unscaled|(LDR|STR)_(BL|[HQSD])_ldst_regoff)$"))
                    and ."условиеПрофиля"==true) | ."путь"]|sort)
                  or (."слова"|unique|length)!=50
                  or ."значения" != {"форм":50,"случаев":50,"байтов":[1,2,4,8,16],"способовАдресации":5}))
             or ($expected.float2int == true and
                 (([."кодировки"[]."путь"] | sort) !=
                  ([$forms[] | select(."тип"=="Instruction.Instruction" and
                    ."путь"[0:3]==["A64","simd_dp","float2int"] and ."условиеПрофиля"==true) | ."путь"] | sort)
                  or (."слова"|unique|length)!=83
                  or ([$forms[] | select(."тип"=="Instruction.Instruction" and
                       ."путь"[0:3]==["A64","simd_dp","float2int"] and ."условиеПрофиля"==true)
                       | ."ресурсыИнструкции"."состояниеЗаписи"] | group_by(.) | map([.[0],length]))
                     != [[[],10],[["FPSR"],72],[["NZCV","FPSR"],1]]
                  or ([$forms[] | select(."путь"[-1]=="FMOV_V64I_float2int")
                        | ."ресурсыИнструкции"."поляЧтения"]) != [["Rn","Rd"]]
                  or ."значения" != {"FPCR":"0","преобразованийВЦелые":180,"обратныхФорм":12,"переносовБитов":10,"FJCVTZS":true}))
             or ($expected.swap == true and
                 (."слова" != ["38228001","38628001","38a28001","38e28001","78228001","78628001","78a28001","78e28001",
                                "b8228001","b8628001","b8a28001","b8e28001","f8228001","f8628001","f8a28001","f8e28001"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and
                         ."путь"[0:3] == ["A64","ldst","memop"] and (."путь"[-1]|startswith("SWP"))
                         and ."условиеПрофиля"==true) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "староеЗначениеВозвращено":true,"источникСохранён":true,
                     "новоеЗначениеЗаписано":true,"соседняяПамятьСохранена":true}))
             or ($expected.add == true and
                 (."слова" != ["38220001","38620001","38a20001","38e20001","78220001","78620001","78a20001","78e20001",
                                "b8220001","b8620001","b8a20001","b8e20001","f8220001","f8620001","f8a20001","f8e20001"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."тип" == "Instruction.Instruction" and
                         ."путь"[0:3] == ["A64","ldst","memop"] and (."путь"[-1]|startswith("LDADD"))
                         and ."условиеПрофиля"==true and ."ресурсыИнструкции"."эффектПамяти"."атомарноеСложение" != null) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "староеЗначениеВозвращено":true,"источникСохранён":true,
                     "суммаЗаписана":true,"соседняяПамятьСохранена":true}))
             or ($expected.transform == true and
                 (([."кодировки"[]."путь"] | sort) !=
                    ([$forms[] | select(."тип" == "Instruction.Instruction" and
                        ."путь"[0:3] == ["A64","ldst","memop"] and
                        (."путь"[-1]|test("^LD(CLR|EOR|SET|SMAX|SMIN|UMAX|UMIN)")) and
                        ."условиеПрофиля"==true and
                        ."ресурсыИнструкции"."эффектПамяти"."атомарноеПреобразование" != null) | ."путь"] | sort)
                  or (."слова"|unique|length) != 112
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                     "случаевНаФорму":2,"староеЗначениеВозвращено":true,"источникСохранён":true,
                     "новоеЗначениеЗаписано":true,"соседняяПамятьСохранена":true}))
             or ($expected.compareSwap == true and
                 (."слова" != ["08a97d4b", "08a9fd4b", "08e97d4b", "08e9fd4b", "48a97d4b", "48a9fd4b", "48e97d4b", "48e9fd4b", "88a97d4b", "88a9fd4b", "88e97d4b", "88e9fd4b", "c8a97feb", "c8a9ffeb", "c8e97feb", "c8e9ffeb"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."путь"[0:3] == ["A64","ldst","comswap"]
                        and ."условиеПрофиля" == true
                        and ."ресурсыИнструкции"."эффектПамяти"."сравнениеИЗамена" != null) | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X10","SP"],"совпадениеИНесовпадение":true,"соседняяПамятьСохранена":true}))
             or ($expected.limitedOrder != null and
                 (."слова" != (if $expected.limitedOrder then
                     ["08df7d49","48df7d49","88df7d49","c8df7fe9","089f7d49","489f7d49","889f7d49","c89f7fe9"]
                   else ["08dffd49","48dffd49","88dffd49","c8dfffe9","089ffd49","489ffd49","889ffd49","c89fffe9"] end)
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."путь"[0:3] == ["A64","ldst","ldstord"]
                        and ."условиеПрофиля" == true
                        and ."ресурсыИнструкции"."эффектПамяти"."упорядочение"."ограниченное" == $expected.limitedOrder)
                       | ."путь"] | sort)
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X10","SP"],"загрузкаРасширенаНулями":true,"соседняяПамятьСохранена":true}))
             or ($expected.extract == true and
                 (."слова" != ["138b0149","138b7d49","93cb0149","93cbfd49"]
                  or [."кодировки"[]."путь"] !=
                     [("32","32","64","64") as $width | ["A64","dpimm","extract",("EXTR_" + $width + "_extract")]]
                  or ."значения" != {"NZCV":"a0000000","Rn":"8123456581234566","Rm":"0fedcba9fedcba98","смещения":[0,31,0,63],"X":["00000000fedcba98","0000000002468acd","0fedcba9fedcba98","02468acb02468acc"]}))
             or ($expected.crc == true and
                 (."слова" != ["1acb4149","1acb4549","1acb4949","9acb4d49",
                                "1acb5149","1acb5549","1acb5949","9acb5d49"]
                  or [."кодировки"[]."путь"] !=
                     [("CRC32","CRC32C") as $op | ("B","H","W","X") as $size
                      | ["A64","dpreg","dp_2src",
                         ($op + $size + (if $size == "X" then "_64C" else "_32C" end) + "_dp_2src")]]
                  or ."значения" != {"NZCV":"a0000000","accumulator":"12345678","data":"8123456581234566",
                                     "results":["fa1d0935","50ff6c35","c2237bed","e9cd4664",
                                                "bc344c1e","c81045a4","85b94a77","a36fa721"]}))
             or ($expected.variableShifts == true and
                 (."слова" != ["1acb2149","1acb2549","1acb2949","1acb2d49",
                                "9acb2149","9acb2549","9acb2949","9acb2d49"]
                  or [."кодировки"[]."путь"] !=
                     [("32","64") as $width | ("LSLV","LSRV","ASRV","RORV") as $op
                      | ["A64","dpreg","dp_2src",($op + "_" + $width + "_dp_2src")]]
                  or ."значения" != {"NZCV":"a0000000","32":[32,34],"64":[64,66],
                                     "вход":"8123456581234566","весьXНазначения":true}))
             or ($expected.pcAddresses == true and
                 (."слова" != ["30000069","70ffff89","b0000009","f0ffffe9"]
                  or [."кодировки"[]."путь"] !=
                     (["ADR_only_pcreladdr","ADR_only_pcreladdr","ADRP_only_pcreladdr","ADRP_only_pcreladdr"]
                      | map(["A64","dpimm","pcreladdr",.]))
                  or ."значения" != {"NZCV":"a0000000","смещенияБайт":[13,-13,4096,-4096],"PCВнеНачалаСтраницы":true}))
             or ($expected.registerBranches == true and
                 (."слова" != ["d61f0120","d63f0140","d65f0160"]
                  or [."кодировки"[]."путь"] !=
                     (["BR_64_branch_reg","BLR_64_branch_reg","RET_64R_branch_reg"]
                      | map(["A64","control","branch_reg",.]))
                  or ."значения" != {"NZCV":"a0000000","BLRЗаписалСледующееСлово":true,"RETПрочиталX11":true}))
             or ($expected.pacBranches == true and
                 (."слова" != ["d61f093f","d61f0d3f","d71f092a","d71f0d2a","d63f093f",
                                "d63f0d3f","d73f092a","d73f0d2a","d65f0bff","d65f0fff"]
                  or ([."кодировки"[]."путь"] | sort) !=
                     ([$forms[] | select(."путь"[0:3] == ["A64","control","branch_reg"]
                       and ."ресурсыИнструкции"."аутентификацияПерехода" != null) | ."путь"] | sort)
                  or any(."кодировки"[]; $catalog[."путь" | @json]."условиеПрофиля" != true)
                  or ."значения" != {"NZCV":"a0000000","BLRAЗаписалСледующееСлово":true,"ПодписьИзменилаАдрес":true}))
             or ($expected.exceptionReturnsEL1 == true and
                 (."слова" != ["d69f03e0","d69f0bff","d69f0fff"]
                  or [."кодировки"[]."путь"] !=
                     (["ERET_64E_branch_reg","ERETAA_64E_branch_reg","ERETAB_64E_branch_reg"]
                      | map(["A64","control","branch_reg",.]))
                  or any(."кодировки"[]; $catalog[."путь" | @json]."условиеПрофиля" != true)
                  or ."значения" != {"уровеньНазначения":0,"NZCV":["a","5","3"],"ПодписьИзменилаАдрес":true}))
             or ($expected.exceptionRejections == true and ."значения" != {"форм":6,"случаев":6})
             or ($expected.rejection == true and
                 (."классИсключения" != 0 or any(."кодировки"[];
                    $catalog[."путь" | @json]."условиеПрофиля" != ($expected.exceptionReturns == true or $expected.exceptionRejections == true or $expected.sysRejections == true)
                    or (if $expected.exceptionReturns then
                         ."путь"[0:3] != ["A64","control","branch_reg"]
                         or ({ERET_64E_branch_reg:"d69f03e0", ERETAA_64E_branch_reg:"d69f0bff",
                              ERETAB_64E_branch_reg:"d69f0fff", DRPS_64E_branch_reg:"d6bf03e0"}[."путь"[-1]] != ."слово")
                        elif $expected.exceptionRejections then
                            ."путь"[0:3] != ["A64","control","exception"]
                            or ({"HVC_EX_exception":"d4000a22","SMC_EX_exception":"d4000a23","HLT_EX_exception":"d4400a20","DCPS1_DC_exception":"d4a00a21","DCPS2_DC_exception":"d4a00a22","DCPS3_DC_exception":"d4a00a23"}[."путь"[-1]] != ."слово")
                        elif $expected.sysRejections then
                            false
                        elif $expected.hbc then
                         ."путь" != ["A64","control","condbranch","BC_only_condbranch"] or ."слово" != "54000070"
                        elif $expected.tev then
                         ."путь" != ["A64","control","branch_reg","TEXIT_te_branch_reg"] or ."слово" != "d6ff03e0"
                        elif $expected.pauthLR then
                         ."путь"[0:3] != ["A64","control","branch_reg"]
                         or ({RETAASPPCR_64M_branch_reg:"d65f0be9", RETABSPPCR_64M_branch_reg:"d65f0fe9"}[."путь"[-1]] != ."слово")
                        else ."путь"[0:3] != ["A64","dpreg","dp_1src"]
                         or (."путь"[-1] | test("^(CTZ|CNT|ABS)_(32|64)_dp_1src$") | not)
                        end))))
             or ($expected.lseStores == true and
                 (([."кодировки"[] | [."путь",."слово"]] | sort) !=
                    ([lseStoreAliases[] | [.path[:-1],.word]] | sort)
                  or any(."кодировки"[]; [."поля".Rn,."поля".Rs,."поля".Rt] != ["00000","00010","11111"])
                  or ."значения" != {"NZCV":"a0000000","ширинаБайт":[1,2,4,8],"база":["X0"],
                      "случаевНаФорму":2,"источникСохранён":true,
                      "новоеЗначениеЗаписано":true,"соседняяПамятьСохранена":true}))
             or ($expected.systemAliases == true and
                 ([."кодировки"[] | [."путь",."слово"]] != [systemAliases[] | [.path[:-1],.word]]
                  or ."значения" != {"обнулениеБлока":true,"соседняяПамятьСохранена":true,"тождественныйPAR":true}))
             or ."подменаОтклонена" != true or (."слова" | length) != $expected.count
             or (."слова" | unique | length) != $expected.count
             or ."слова" != [."кодировки"[]."слово"]
             or ($expected.pcAddresses != true and
                  ([."кодировки"[]."путь"] | unique | length) != ($expected.formCount // $expected.count))
             or ([."образSHA256", ."контрольSHA256"] | unique | length) != 2
             or any([."образSHA256", ."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
          then error("Неверная квитанция форм на EL" + (($expected.level // 0) | tostring) + " для " + $expected.scenario) else . end
        | . as $probe | ."кодировки"[]
        | . as $encoding | ($probe | {"сценарий", "образSHA256", "контрольSHA256"} + {"слово":$encoding."слово"}) as $evidence
        | if $expected.rejection then
            {receipt: ($evidence + {"кодировка":., "уровеньОтказа":0, "классИсключения":0}), success:null, failure:0}
          else
            {receipt: {"кодировка": ., "слово": ."слово"}, success:$probe."уровень", failure:null,
             wordExecution: ($evidence + {"уровень":$probe."уровень","поляКодировки":$encoding."поля"})}
          end),
        ((."проверкаFP16VZ"[]?, ."проверкаFP16EL1VZ"[]?)
          | {receipt: ., success: ."уровеньИсполнения", failure: ."уровеньОтказа"}),
        ((."проверкаСемантическихПереходовVZ", ."проверкаТрёхСемантическихПереходовVZ")
         | select(. != null) as $trace
         | ($trace."кодировки" // [] | to_entries[]) as $step
         | $step.value as $encoding
         | {receipt: {"кодировка":$encoding,"слово":$encoding."слово"}, success:1, failure:null,
            wordExecution: ($trace | {"сценарий","образSHA256","контрольSHA256","уровень":1,
                                       "позицияПерехода":($step.key + 1),
                                       "слово":$encoding."слово","поляКодировки":$encoding."поля"})}),
        (."проверкаПривилегийVZ"[]?
         | {receipt: ., success: (if ."сценарий" == "--vz-привилегии"
                                   then ."уровеньЧтенияCurrentEL" else null end),
                        failure: ."уровеньОтказа"})
      ]
    | map(.receipt as $receipt | ($receipt."кодировка"."путь" | @json) as $key
        | if $receipt."кодировка"."источник" != $source
             or ($catalog | has($key) | not)
             or $receipt."слово" != $receipt."кодировка"."слово"
          then error("Адресная квитанция не привязана к форме текущего каталога")
          else . + {key: $key} end)
    | group_by(.key)
    | map({key: .[0].key, value: {
        success: [.[].success | numbers],
        failure: [.[].failure | numbers],
        wordExecutions: [.[].wordExecution | objects],
        wordRejections: [.[] | select(.failure != null and (.receipt."сценарий" | IN("--vz-fp16-отказы","--vz-fp16-отказы-el1","--vz-cssc-отказы-el0","--vz-hbc-отказ-el0","--vz-pauth-lr-отказы-el0","--vz-tev-отказ-el0","--vz-возвраты-исключений-el0","--vz-отказы-исключений-el0","--vz-отказы-sys-и-sysl-el0","--vz-отказы-команд-отладки-el1"))) | .receipt]}})
    | from_entries;

def attachBitfieldAliasExecution:
    . as $report
    | ."проверкаАлиасовБитовыхПолейEL0VZ" as $receipt
    | if $receipt == null then .
      else
        [[32, ["131d0fbe","130217be","330217be","531d0fbe","530217be"]],
         [64, ["937d0fbe","934217be","b34217be","d37d0fbe","d34217be"]]]
        | [ .[] as [$width,$words]
            | [["SBFM","SBFIZ"],["SBFM","SBFX"],["BFM","BFXIL"],["UBFM","UBFIZ"],["UBFM","UBFX"]]
            | to_entries[]
            | .value as [$base,$alias]
            | {path:["A64","dpimm","bitfield",($base + "_" + ($width|tostring) + "M_bitfield"),$alias],
               word:$words[.key]} ] as $cases
        | INDEX($cases[]; .path | @json) as $aliases
        | if $receipt."сценарий" != "--vz-алиасы-битовых-полей-el0" or $receipt."уровень" != 0
             or $receipt."классИсключения" != 21 or $receipt."подменаОтклонена" != true
             or $receipt."значения" != {"форм":10,"случаев":10,"ширины":[32,64]}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or $receipt."слова" != [$cases[].word]
             or [$receipt."кодировки"[] | [."путь",."слово",."источник"]] !=
                [$cases[] | [.path[:-1],.word,$report."источник"]]
             or ([$report."деталиФорм"[] | select($aliases[."путь" | @json] != null
                   and ."тип" == "Instruction.InstructionAlias" and ."условиеПрофиля" == true)] | length) != ($cases | length)
          then error("Неверная квитанция алиасов битовых полей")
          else $report | ."деталиФорм" |= map(
              $aliases[."путь" | @json] as $alias
              | if $alias == null then . else . + {"гостевоеИсполнение":{
                  "сценарий":$receipt."сценарий","уровень":0,"слово":$alias.word,
                  "образSHA256":$receipt."образSHA256","контрольSHA256":$receipt."контрольSHA256"}} end)
          end
      end;

def attachWideMovesAndRor:
    . as $report
    | ."проверкаШирокихПереносовИROREL0VZ" as $receipt
    | if $receipt == null then .
      else
        [["extract","EXTR_32_extract","ROR","139d1fbe"],
         ["extract","EXTR_64_extract","ROR","93dd1fbe"],
         ["movewide","MOVN_32_movewide","MOV","1282469e"],
         ["movewide","MOVZ_32_movewide","MOV","52a2469e"],
         ["movewide","MOVN_64_movewide","MOV","9282469e"],
         ["movewide","MOVZ_64_movewide","MOV","d2e2469e"],
         ["movewide","MOVK_64_movewide",null,"f2b579be"]]
        | map({base:["A64","dpimm",.[0],.[1]], alias:.[2], word:.[3]}) as $cases
        | ([$cases[] | select(.alias != null) | {path:(.base + [.alias]), word, type:"Instruction.InstructionAlias"}] +
          [$cases[] | select(.base[-1] | IN("MOVZ_64_movewide","MOVK_64_movewide"))
           | {path:.base, word, type:"Instruction.Instruction"}]) as $expected
        | INDEX($expected[]; .path | @json) as $entries
        | if $receipt."сценарий" != "--vz-широкие-переносы-и-ror-el0" or $receipt."уровень" != 0
             or $receipt."классИсключения" != 21 or $receipt."подменаОтклонена" != true
             or $receipt."значения" != {"форм":8,"случаев":7,"ширины":[32,64]}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or $receipt."слова" != [$cases[].word]
             or [$receipt."кодировки"[] | [."путь",."слово",."источник"]] !=
                [$cases[] | [.base,.word,$report."источник"]]
             or ([$report."деталиФорм"[] | select($entries[."путь" | @json].type == ."тип"
                   and ."условиеПрофиля" == true)] | length) != ($expected | length)
          then error("Неверная квитанция широких переносов и ROR")
          else $report | ."деталиФорм" |= map(
              $entries[."путь" | @json] as $entry
              | if $entry == null then . else {
                  "сценарий":$receipt."сценарий","уровень":0,"слово":$entry.word,
                  "образSHA256":$receipt."образSHA256","контрольSHA256":$receipt."контрольSHA256"} as $observation
                  | . + {"гостевоеИсполнение":$observation,"квитанцииГостевогоИсполнения":
                      ((."квитанцииГостевогоИсполнения" // []) + [$observation] | unique)} end)
          end
      end;

def attachRegisterShiftAliases:
    . as $report
    | ."проверкаРегистровыхСдвиговEL0VZ" as $receipt
    | if $receipt == null then .
      else
        [[32, ["1adc23be","1adc27be","1adc2bbe","1adc2fbe"]],
         [64, ["9adc23be","9adc27be","9adc2bbe","9adc2fbe"]]]
        | [ .[] as [$width,$words]
            | ["LSL","LSR","ASR","ROR"] | to_entries[]
            | .value as $alias
            | {base:["A64","dpreg","dp_2src",($alias + "V_" + ($width|tostring) + "_dp_2src")],
               alias:$alias, word:$words[.key]} ] as $cases
        | [$cases[] | {path:(.base + [.alias]), word, type:"Instruction.InstructionAlias"}] as $expected
        | INDEX($expected[]; .path | @json) as $entries
        | if $receipt."сценарий" != "--vz-регистровые-сдвиги-el0" or $receipt."уровень" != 0
             or $receipt."классИсключения" != 21 or $receipt."подменаОтклонена" != true
             or $receipt."значения" != {"форм":8,"случаев":8,"ширины":[32,64]}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or $receipt."слова" != [$cases[].word]
             or [$receipt."кодировки"[] | [."путь",."слово",."источник"]] !=
                [$cases[] | [.base,.word,$report."источник"]]
             or ([$report."деталиФорм"[] | select($entries[."путь" | @json].type == ."тип"
                   and ."условиеПрофиля" == true)] | length) != ($expected | length)
          then error("Неверная квитанция регистровых сдвигов")
          else $report | ."деталиФорм" |= map(
              $entries[."путь" | @json] as $entry
              | if $entry == null then . else {
                  "сценарий":$receipt."сценарий","уровень":0,"слово":$entry.word,
                  "образSHA256":$receipt."образSHA256","контрольSHA256":$receipt."контрольSHA256"} as $observation
                  | . + {"гостевоеИсполнение":$observation,"квитанцииГостевогоИсполнения":
                      ((."квитанцииГостевогоИсполнения" // []) + [$observation] | unique)} end)
          end
      end;

def attachBFCExecution:
    ."проверкаBFCVZ" as $receipt
    | if $receipt == null then .
      else
        [["A64","dpimm","bitfield","BFM_32M_bitfield","BFC"],
         ["A64","dpimm","bitfield","BFM_64M_bitfield","BFC"]] as $paths
        | ."источник" as $source
        | if $receipt."сценарий" != "--vz-bfc-el0" or $receipt."уровень" != 0
             or $receipt."подменаОтклонена" != true or $receipt."слова" != ["33180fe3","b3581fe3"]
             or $receipt."значения" != {"32":"fffff0ff","64":"ffff00ffffffffff"}
             or [$receipt."кодировки"[]."путь"] != $paths
             or [$receipt."кодировки"[]."слово"] != $receipt."слова"
             or any($receipt."кодировки"[]; ."источник" != $source or ."поля".Rn != "11111"
                    or ."основнаяФорма" != ."путь"[:-1])
          then error("Неверная квитанция кодировок BFC на EL0")
          else
            ($receipt."кодировки" | INDEX(."путь" | @json)) as $cases
            | ."деталиФорм" |= map(
                $cases[."путь" | @json] as $case
                | if $case == null or ."тип" != "Instruction.InstructionAlias" then .
                  else . + {"гостевоеИсполнение": {
                      "уровень":$receipt."уровень","сценарий":$receipt."сценарий",
                      "слово":$case."слово","образSHA256":$receipt."образSHA256"}} end)
            | if ([."деталиФорм"[] | select(."тип" == "Instruction.InstructionAlias" and $cases[."путь" | @json] != null)] | length) != ($paths | length)
              then error("В инвентаре отсутствует форма BFC из квитанции")
              else . end
          end
      end;

def instructionAliases:
    [
      {path:["A64","dpimm","addsub_imm","ADD_32_addsub_imm","MOV"], operation:"MOV_ADD_addsub_imm", operandDependent:true, word:"110003e2",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpimm","addsub_imm","ADD_64_addsub_imm","MOV"], operation:"MOV_ADD_addsub_imm", operandDependent:true, word:"910003e2",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpimm","addsub_imm","ADDS_32S_addsub_imm","CMN"], operation:"CMN_ADDS_addsub_imm", operandDependent:true, word:"31000c1f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpimm","addsub_imm","ADDS_64S_addsub_imm","CMN"], operation:"CMN_ADDS_addsub_imm", operandDependent:true, word:"b1000c1f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpimm","addsub_imm","SUBS_32S_addsub_imm","CMP"], operation:"CMP_SUBS_addsub_imm", operandDependent:true, word:"7100241f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpimm","addsub_imm","SUBS_64S_addsub_imm","CMP"], operation:"CMP_SUBS_addsub_imm", operandDependent:true, word:"f100241f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_ext","ADDS_32S_addsub_ext","CMN"], operation:"CMN_ADDS_addsub_ext", operandDependent:true, word:"2b21841f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_ext","ADDS_64S_addsub_ext","CMN"], operation:"CMN_ADDS_addsub_ext", operandDependent:true, word:"ab21841f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_ext","SUBS_32S_addsub_ext","CMP"], operation:"CMP_SUBS_addsub_ext", operandDependent:true, word:"6b21841f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_ext","SUBS_64S_addsub_ext","CMP"], operation:"CMP_SUBS_addsub_ext", operandDependent:true, word:"eb21841f",
       receipt:"проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ", scenario:"--vz-непосредственные-и-расширенные-псевдонимы-el0"},
      {path:["A64","dpimm","log_imm","ORR_32_log_imm","MOV"], operation:"MOV_ORR_log_imm", operandDependent:true, word:"32009fe2",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpimm","log_imm","ORR_64_log_imm","MOV"], operation:"MOV_ORR_log_imm", operandDependent:true, word:"b2009fe2",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpimm","log_imm","ANDS_32S_log_imm","TST"], operation:"TST_ANDS_log_imm", operandDependent:true, word:"7201003f",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpimm","log_imm","ANDS_64S_log_imm","TST"], operation:"TST_ANDS_log_imm", operandDependent:true, word:"f241003f",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpreg","log_shift","ORR_32_log_shift","MOV"], operation:"MOV_ORR_log_shift", operandDependent:true, word:"2a0103e2",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpreg","log_shift","ORR_64_log_shift","MOV"], operation:"MOV_ORR_log_shift", operandDependent:true, word:"aa0103e2",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpreg","log_shift","ORN_32_log_shift","MVN"], operation:"MVN_ORN_log_shift", operandDependent:true, word:"2a2103e2",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpreg","log_shift","ORN_64_log_shift","MVN"], operation:"MVN_ORN_log_shift", operandDependent:true, word:"aa2103e2",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpreg","log_shift","ANDS_32_log_shift","TST"], operation:"TST_ANDS_log_shift", operandDependent:true, word:"6a007c3f",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","dpreg","log_shift","ANDS_64_log_shift","TST"], operation:"TST_ANDS_log_shift", operandDependent:true, word:"ea00fc3f",
       receipt:"проверкаЛогическихПсевдонимовEL0VZ", scenario:"--vz-логические-псевдонимы-el0"},
      {path:["A64","simd_dp","asimdshf","SSHLL_asimdshf_L","SXTL"], operation:"SXTL_SSHLL_advsimd", operandDependent:true, word:"0f20a7be",
       receipt:"проверкаНепосредственныхСдвиговВекторовEL0VZ", scenario:"--vz-непосредственные-сдвиги-векторов-el0"},
      {path:["A64","simd_dp","asimdshf","USHLL_asimdshf_L","UXTL"], operation:"UXTL_USHLL_advsimd", operandDependent:true, word:"2f20a7be",
       receipt:"проверкаНепосредственныхСдвиговВекторовEL0VZ", scenario:"--vz-непосредственные-сдвиги-векторов-el0"},
      {path:["A64","dpreg","addsub_shift","ADDS_32_addsub_shift","CMN"], operation:"CMN_ADDS_addsub_shift", operandDependent:true, word:"2b01041f",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","SUBS_32_addsub_shift","CMP"], operation:"CMP_SUBS_addsub_shift", operandDependent:true, word:"6b01041f",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","SUB_32_addsub_shift","NEG"], operation:"NEG_SUB_addsub_shift", operandDependent:true, word:"4b0107e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","SUBS_32_addsub_shift","NEGS"], operation:"NEGS_SUBS_addsub_shift", operandDependent:true, word:"6b0107e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","ADDS_64_addsub_shift","CMN"], operation:"CMN_ADDS_addsub_shift", operandDependent:true, word:"ab01041f",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","SUBS_64_addsub_shift","CMP"], operation:"CMP_SUBS_addsub_shift", operandDependent:true, word:"eb01041f",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","SUB_64_addsub_shift","NEG"], operation:"NEG_SUB_addsub_shift", operandDependent:true, word:"cb0107e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_shift","SUBS_64_addsub_shift","NEGS"], operation:"NEGS_SUBS_addsub_shift", operandDependent:true, word:"eb0107e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_carry","SBC_32_addsub_carry","NGC"], operation:"NGC_SBC", operandDependent:true, word:"5a0103e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_carry","SBCS_32_addsub_carry","NGCS"], operation:"NGCS_SBCS", operandDependent:true, word:"7a0103e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_carry","SBC_64_addsub_carry","NGC"], operation:"NGC_SBC", operandDependent:true, word:"da0103e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpreg","addsub_carry","SBCS_64_addsub_carry","NGCS"], operation:"NGCS_SBCS", operandDependent:true, word:"fa0103e2",
       receipt:"проверкаАрифметическихПсевдонимовEL0VZ", scenario:"--vz-арифметические-псевдонимы-el0"},
      {path:["A64","dpimm","bitfield","SBFM_32M_bitfield","SXTB"], operation:"SXTB_SBFM", operandDependent:true, word:"13001fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","SBFM_32M_bitfield","SXTH"], operation:"SXTH_SBFM", operandDependent:true, word:"13003fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","SBFM_32M_bitfield","ASR"], operation:"ASR_SBFM", operandDependent:true, word:"13047fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","BFM_32M_bitfield","BFI"], operation:"BFI_BFM", operandDependent:true, word:"331c0fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","UBFM_32M_bitfield","UXTB"], operation:"UXTB_UBFM", operandDependent:true, word:"53001fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","UBFM_32M_bitfield","UXTH"], operation:"UXTH_UBFM", operandDependent:true, word:"53003fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","UBFM_32M_bitfield","LSR"], operation:"LSR_UBFM", operandDependent:true, word:"53047fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","UBFM_32M_bitfield","LSL"], operation:"LSL_UBFM", operandDependent:true, word:"531c6fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","SBFM_64M_bitfield","SXTB"], operation:"SXTB_SBFM", operandDependent:true, word:"93401fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","SBFM_64M_bitfield","SXTH"], operation:"SXTH_SBFM", operandDependent:true, word:"93403fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","SBFM_64M_bitfield","SXTW"], operation:"SXTW_SBFM", operandDependent:true, word:"93407fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","SBFM_64M_bitfield","ASR"], operation:"ASR_SBFM", operandDependent:true, word:"9344ffbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","BFM_64M_bitfield","BFI"], operation:"BFI_BFM", operandDependent:true, word:"b37c0fbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","UBFM_64M_bitfield","LSR"], operation:"LSR_UBFM", operandDependent:true, word:"d344ffbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpimm","bitfield","UBFM_64M_bitfield","LSL"], operation:"LSL_UBFM", operandDependent:true, word:"d37cefbe",
       receipt:"проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ", scenario:"--vz-операндные-псевдонимы-битовых-полей-el0"},
      {path:["A64","dpreg","dp_3src","MADD_32A_dp_3src","MUL"], operation:"MUL_MADD", operandDependent:true, word:"1b017c02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","MSUB_32A_dp_3src","MNEG"], operation:"MNEG_MSUB", operandDependent:true, word:"1b01fc02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","MADD_64A_dp_3src","MUL"], operation:"MUL_MADD", operandDependent:true, word:"9b017c02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","MSUB_64A_dp_3src","MNEG"], operation:"MNEG_MSUB", operandDependent:true, word:"9b01fc02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","SMADDL_64WA_dp_3src","SMULL"], operation:"SMULL_SMADDL", operandDependent:true, word:"9b217c02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","SMSUBL_64WA_dp_3src","SMNEGL"], operation:"SMNEGL_SMSUBL", operandDependent:true, word:"9b21fc02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","UMADDL_64WA_dp_3src","UMULL"], operation:"UMULL_UMADDL", operandDependent:true, word:"9ba17c02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","dpreg","dp_3src","UMSUBL_64WA_dp_3src","UMNEGL"], operation:"UMNEGL_UMSUBL", operandDependent:true, word:"9ba1fc02",
       receipt:"проверкаПсевдонимовУмноженияEL0VZ", scenario:"--vz-псевдонимы-умножения-el0"},
      {path:["A64","control","barriers","DSB_BO_barriers","SSBB"], operation:"SSBB_DSB", operandDependent:true, word:"d503309f",
       receipt:"проверкаПсевдонимовБарьеровEL0VZ", scenario:"--vz-псевдонимы-барьеров-el0"},
      {path:["A64","control","barriers","DSB_BO_barriers","PSSBB"], operation:"PSSBB_DSB", operandDependent:true, word:"d503349f",
       receipt:"проверкаПсевдонимовБарьеровEL0VZ", scenario:"--vz-псевдонимы-барьеров-el0"},
      {path:["A64","dpreg","condsel","CSINC_32_condsel","CSET"], operation:"CSET_CSINC", operandDependent:true, word:"1a9f17fe",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINC_32_condsel","CINC"], operation:"CINC_CSINC", operandDependent:true, word:"1a82145e",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINV_32_condsel","CSETM"], operation:"CSETM_CSINV", operandDependent:true, word:"5a9f13fe",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINV_32_condsel","CINV"], operation:"CINV_CSINV", operandDependent:true, word:"5a82105e",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSNEG_32_condsel","CNEG"], operation:"CNEG_CSNEG", operandDependent:true, word:"5a82145e",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINC_64_condsel","CSET"], operation:"CSET_CSINC", operandDependent:true, word:"9a9f17fe",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINC_64_condsel","CINC"], operation:"CINC_CSINC", operandDependent:true, word:"9a82145e",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINV_64_condsel","CSETM"], operation:"CSETM_CSINV", operandDependent:true, word:"da9f13fe",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSINV_64_condsel","CINV"], operation:"CINV_CSINV", operandDependent:true, word:"da82105e",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","dpreg","condsel","CSNEG_64_condsel","CNEG"], operation:"CNEG_CSNEG", operandDependent:true, word:"da82145e",
       receipt:"проверкаУсловныхПсевдонимовEL0VZ", scenario:"--vz-условные-псевдонимы-el0"},
      {path:["A64","simd_dp","asimdmisc","NOT_asimdmisc_R","MVN"], operation:"MVN_NOT_advsimd",
       receipt:"проверкаВекторныхУнарныхSIMDEL0VZ", scenario:"--vz-векторные-унарные-simd-el0"},
      {path:["A64","simd_dp","asimdsame","ORR_asimdsame_only","MOV"], operation:"MOV_ORR_advsimd_reg",
       receipt:"проверкаВекторныхДвухоперандныхFP32EL0VZ", scenario:"--vz-векторные-двухоперандные-fp32-el0", sameOperands:true},
      {path:["A64","dpreg","dp_1src","REV_64_dp_1src","REV64"], operation:"REV64_REV",
       receipt:"проверкаОднооперандныхФормVZ", scenario:"--vz-однооперандные-формы-el0"},
      {path:["A64","simd_dp","asisdone","DUP_asisdone_only","MOV"], operation:"MOV_DUP_advsimd_elt",
       receipt:"проверкаСкалярногоDUPEL0VZ", scenario:"--vz-скалярный-dup-el0"},
      {path:["A64","simd_dp","asimdins","UMOV_asimdins_W_w","MOV"], operation:"MOV_UMOV_advsimd", imm5:"^[01]{2}100$",
       receipt:"проверкаПереносовSIMDEL0VZ", scenario:"--vz-переносы-simd-el0", operandDependent:true},
      {path:["A64","simd_dp","asimdins","UMOV_asimdins_X_x","MOV"], operation:"MOV_UMOV_advsimd", imm5:"^[01]1000$",
       receipt:"проверкаПереносовSIMDEL0VZ", scenario:"--vz-переносы-simd-el0"},
      {path:["A64","simd_dp","asimdins","INS_asimdins_IR_r","MOV"], operation:"MOV_INS_advsimd_gen",
       receipt:"проверкаПереносовSIMDEL0VZ", scenario:"--vz-переносы-simd-el0"},
      {path:["A64","simd_dp","asimdins","INS_asimdins_IV_v","MOV"], operation:"MOV_INS_advsimd_elt",
       receipt:"проверкаПереносовSIMDEL0VZ", scenario:"--vz-переносы-simd-el0"}
    ] + lseStoreAliases + systemAliases;

def checkInstructionAliases($forms):
    . as $report
    | reduce (instructionAliases[] | select($report[.receipt] != null)) as $alias (.;
        if ([$forms[] | select(."путь" == $alias.path)
             | [."тип", ."операция", ."условиеПрофиля"]]) !=
           [["Instruction.InstructionAlias",$alias.operation,(if $alias.operandDependent then null else true end)]]
        then error("Каталог не подтверждает псевдоним " + ($alias.path | join("/")))
        elif $alias.receipt == "проверкаПсевдонимовУмноженияEL0VZ" and
             ([$report[$alias.receipt]."кодировки"[]
               | select(."путь" == $alias.path[:-1]) | [."слово", ."поля".Ra]]
              != [[$alias.word, "11111"]])
        then error("Неверное слово псевдонима умножения " + ($alias.path | join("/")))
        elif $alias.receipt == "проверкаОперандныхПсевдонимовБитовыхПолейEL0VZ" and
             ([$report[$alias.receipt]."кодировки"[]
               | select(."путь" == $alias.path[:-1] and ."слово" == $alias.word)] | length) != 1
        then error("Неверное слово псевдонима битового поля " + ($alias.path | join("/")))
        elif $alias.receipt == "проверкаАрифметическихПсевдонимовEL0VZ" and
             ([$report[$alias.receipt]."кодировки"[]
               | select(."путь" == $alias.path[:-1] and ."слово" == $alias.word)] | length) != 1
        then error("Неверное слово арифметического псевдонима " + ($alias.path | join("/")))
        elif $alias.receipt == "проверкаЛогическихПсевдонимовEL0VZ" and
             ([$report[$alias.receipt]."кодировки"[]
               | select(."путь" == $alias.path[:-1] and ."слово" == $alias.word)] | length) != 1
        then error("Неверное слово логического псевдонима " + ($alias.path | join("/")))
        elif $alias.receipt == "проверкаНепосредственныхИРасширенныхПсевдонимовEL0VZ" and
             ([$report[$alias.receipt]."кодировки"[]
               | select(."путь" == $alias.path[:-1] and ."слово" == $alias.word)] | length) != 1
        then error("Неверное слово непосредственного или расширенного псевдонима " + ($alias.path | join("/")))
        elif $alias.sameOperands and
             ([$report[$alias.receipt]."кодировки"[] | select(."путь" == $alias.path[:-1]) | ."поля"]
              | length != 1 or any(.[]; .Rn == null or .Rn != .Rm))
        then error("Исходные регистры MOV не совпадают")
        elif $alias.imm5 != null and

           ([$report[$alias.receipt]."кодировки"[]
              | select(."путь" == $alias.path[:-1]) | ."поля".imm5]
            | length == 0 or any(.[]; type != "string" or (test($alias.imm5) | not)))
        then error("Операнд не соответствует псевдониму " + ($alias.path | join("/")))
        else . end);

def instructionAliasExecution($aliases; $live):
    $aliases[."путь" | @json] as $alias
    | if $alias == null then null
      else ($live[$alias.path[:-1] | @json].wordExecutions // [])
           | {wordExecutions: map(select(."сценарий" == $alias.scenario and ($alias.word == null or ."слово" == $alias.word)))}
      end;

def attachCHKFEATExecution:
    ."проверкаCHKFEATVZ" as $receipt
    | if $receipt == null then .
      else
        ["A64","control","hints","CHKFEAT_HF_hints"] as $path
        | ."источник" as $source
        | ($ARGS.named.conditions // []) as $conditions
        | if $receipt."сценарий" != "--vz-chkfeat-el0" or $receipt."уровень" != 0
             or $receipt."подменаОтклонена" != true
             or $receipt."слова" != ["d503251f","d503251f","d503251f"]
             or $receipt."значения" != {"X16":["0000000000000000","0000000000000001","ffffffffffffffff"]}
             or $receipt."кодировка"."путь" != $path or $receipt."кодировка"."слово" != "d503251f"
             or $receipt."кодировка"."источник" != ."источник"
             or ([."деталиФорм"[] | select(."путь" == $path and ."тип" == "Instruction.Instruction")] | length) != 1
          then error("Неверная квитанция CHKFEAT на EL0")
          else ."деталиФорм" |= map(
              if ."путь" == $path and ."тип" == "Instruction.Instruction" then
                  . + {"гостевоеИсполнение": ({
                      "уровень":$receipt."уровень","сценарий":$receipt."сценарий","слово":"d503251f",
                      "значенияX16":$receipt."значения".X16,"образSHA256":$receipt."образSHA256"}
                    + (if ($conditions | length) == 1
                          and $conditions[0]."схема" == "fum.a64-form-conditions.1"
                          and $conditions[0]."источник" == $source
                          and $conditions[0]."признаки".FEAT_GCS == false
                       then {"различимостьFEAT_CHK":"неразличим-без-GCS"}
                       else {} end))}
              else . end)
          end
      end;

def profileStatus:
    if ."условиеПрофиля" == true then "условие-подтверждено"
    elif ."условиеПрофиля" == false then "условие-исключено"
    elif has("областьОперандов") then "условие-зависит-от-операндов"
    else "условие-не-определено"
    end;

def checkedOperandTuples:
    ."областьОперандов"."поля" as $fields
    | [."квитанцииГостевогоИсполнения"[]? | ."поляКодировки" as $decoded
       | [$fields[] | $decoded[.]]
       | select(all(.[]; type == "string" and test("^[01]+$")))]
    | unique | length;

def formCoverage($guest; $live):
    (if ."тип" == "Instruction.Instruction" then $live[."путь" | @json] else null end) as $levels
    | [."машинныеСловаГрафов"[]?
        | select(."кодировкаСверена" == true)
        | wordKey(."граф"; ."слово") as $key
        | select($guest | has($key))
        | $guest[$key]] as $executed
    | ([$levels.failure[]?, (."свидетельстваОтказа"[]."уровень" | numbers), (."квитанцииГостевогоОтказа"[]?."уровеньОтказа" | numbers)] | unique) as $failures
    | {
        "профиль": profileStatus,
        "исполнение": (
            if ($executed | length) > 0 then "слово-сверено-в-графе-гостя"
            elif ((."свидетельства" | length) > 0 or ($levels.success | length) > 0 or has("гостевоеИсполнение")) then "адресное-свидетельство"
            elif ($failures | length) > 0 then "подтверждён-только-отказ"
            elif (."машинныеСловаГрафов" // [] | length) > 0 then "слово-получено-при-трансляции"
            else "нет-свидетельства-исполнения"
            end),
        "уровниИсполнения": ([$executed[][], (."гостевоеИсполнение"."уровень" | numbers), (."квитанцииГостевогоИсполнения"[]?."уровень" | numbers), $levels.success[]?, (."свидетельства"[]."уровень" | numbers)] | unique),
        "уровниОтказа": $failures
      } + (if has("областьОперандов") then {"провереноНаборовОперандов":checkedOperandTuples} else {} end);

def guestRejection($receipt; $word):
    {"сценарий":$receipt."сценарий", "уровеньОтказа":$receipt."уровеньОтказа",
     "классИсключения":$receipt."классИсключения", "слово":$word,
     "образSHA256":$receipt."образSHA256"}
    + ($receipt | if has("уровеньОбработчика") then {"уровеньОбработчика":."уровеньОбработчика"} else {} end);

def compareCurrentELRejection:
    [."проверкаПривилегийVZ"[]? | select(."сценарий" == "--vz-привилегии")] as $receipts
    | $receipts[0] as $receipt
    | if ($receipts | length) == 0 then .
      else
        [."деталиСистемныхДоступов"[]
            | select(."регистр" == "CurrentEL" and ."операция" == "A64.MRS")] as $access
        | if ($receipts | length) != 1 or ($access | length) != 1
             or $receipts[0]."уровеньОтказа" != 0 or $receipts[0]."классИсключения" != 0
             or $receipts[0]."подменаОтклонена" != true
          then error("Неверная квитанция отказа CurrentEL на EL0")
          else
            $access[0]."правилаПоEL".EL0."ветвь" as $rule
            | if $rule != null and ($rule."тип" != "AST.Function" or $rule."имя" != "Undefined")
              then error("Правило CurrentEL на EL0 расходится с гостевым исключением")
              else . + {"сверкаОтказаCurrentEL": {
                "правило": $rule,
                "уровень": $receipts[0]."уровеньОтказа",
                "классИсключения": $receipts[0]."классИсключения",
                "результат": (if $rule == null then "правило-не-определено" else "согласуется" end)
              }}
                | ."деталиСистемныхДоступов" |= map(
                    if ."регистр" == "CurrentEL" and ."операция" == "A64.MRS" then
                        . + {"гостевойОтказ": guestRejection($receipt; $receipt."слово")}
                    else . end)
              end
          end
      end;

def compareUnprivilegedMemoryPermission:
    ."проверкаПравLDTRVZ" as $receipt
    | if $receipt == null then .
      else ."источник" as $source
        | [."деталиФорм"[] | select(."тип" == "Instruction.Instruction"
            and ."путь"[0:3] == ["A64","ldst","ldst_unpriv"]
            and ."ресурсыИнструкции"."эффектПамяти"."правилоПривилегий" == "AArch64_IsUnprivAccessPriv")
            | ."путь"] as $paths
        | $receipt."разрешённыйДоступ" as $allow
        | [$receipt."образSHA256",$receipt."контрольSHA256",$allow."образSHA256",$allow."контрольSHA256"] as $hashes
        | if ($receipt | {"сценарий","уровеньОтказа","уровеньОбработчика","классИсключения","кодОтказа",
                         "AP","UAO","обычныйДоступ","подменаОтклонена"}) !=
              {"сценарий":"--vz-ldtr-права-el1","уровеньОтказа":1,"уровеньОбработчика":1,"классИсключения":37,
               "кодОтказа":13,"AP":"00","UAO":0,"обычныйДоступ":41,"подменаОтклонена":true}
             or ($paths | length) != 13
             or ([$receipt."кодировки"[]."путь"] | sort) != ($paths | sort)
             or ([$receipt."кодировки"[]."слово"] | unique | length) != 13
             or any($receipt."кодировки"[]; ."источник" != $source or (."слово" | test("^[0-9a-f]{8}$") | not))
             or ($allow | {"уровень","AP","UAO","подменаОтклонена"}) !=
                  {"уровень":1,"AP":"01","UAO":0,"подменаОтклонена":true}
             or ($hashes | unique | length) != 4
             or any($hashes[]; type != "string" or (test("^[0-9a-f]{64}$") | not))
          then error("Неверная квитанция прав доступа LDTR/STTR на EL1")
          else INDEX($receipt."кодировки"[]; ."путь" | @json) as $byPath
            | ."деталиФорм" |= map(
                $byPath[."путь" | @json] as $entry
                | if ."тип" == "Instruction.Instruction" and $entry != null then
                    . + {"гостевойОтказДоступа": (guestRejection($receipt; $entry."слово")
                          + ($receipt | {"кодОтказа","AP","UAO"})),
                         "гостевойРазрешённыйДоступ": ($allow + {"слово":$entry."слово","сценарий":$receipt."сценарий"})}
                  else . end)
          end
      end;

def compareDAIFRejection:
    ."проверкаDAIFVZ" as $receipt
    | if $receipt == null then .
      else ."источник" as $source
        | if $receipt."сценарий" != "--vz-daif-el0" or $receipt.UMA != "0"
             or $receipt."уровеньОтказа" != 0 or $receipt."уровеньОбработчика" != 1
             or $receipt."классИсключения" != 24 or $receipt."подменаОтклонена" != true
             or [$receipt."кодировки"[]."слово"] != ["d50342df","d50342ff"]
             or any($receipt."кодировки"[]; ."источник" != $source
                    or ."путь" != ["A64","control","pstate","MSR_SI_pstate"])
          then error("Неверная квитанция DAIFSet и DAIFClr на EL0")
          else
            [."деталиСистемныхДоступов"[]
                | select(."регистр" == "DAIF" and ."операция" == "A64.MSRimmediate")
                | {"кодировки": ."именаКодировок", "правило": ."правилаПоEL".EL0."ветвь"}] as $accesses
            | if [$accesses[]."кодировки"] | sort != [["DAIFClr"],["DAIFSet"]]
              then error("Нет двух однозначных правил DAIFSet и DAIFClr")
              elif any($accesses[]; ."правило" !=
                   {"тип":"AST.Function","имя":"AArch64_SystemAccessTrap","назначение":"EL1",
                    "классИсключения":24,"источник":"SCTLR_EL1.UMA"})
              then error("Правила DAIF на EL0 расходятся с гостевым исключением")
              else . + {"сверкаОтказаDAIF": {"доступы":$accesses,"результат":"согласуется"}}
                | ."деталиСистемныхДоступов" |= map(
                    if ."регистр" == "DAIF" and ."операция" == "A64.MSRimmediate" then
                        (if ."именаКодировок" == ["DAIFSet"] then 0 else 1 end) as $i
                        | . + {"гостевойОтказ": guestRejection($receipt; $receipt."кодировки"[$i]."слово")}
                    else . end)
              end
          end
      end;

def registerAccessKey: [."регистр", ."направление"];
def directRegisterAccess:
    . as $row
    | ."именаКодировок" == [$row."регистр"]
      and ((."операция" == "A64.MRS" and ."направление" == "чтение")
           or (."операция" == "A64.MSRregister" and ."направление" == "запись"));
def compareTimerRejections($receipt; $scenario; $requiredFields; $expected; $summary):
    if $receipt == null then .
    else ."наблюдаемыеУправляющиеПоля".CNTKCTL_EL1 as $control
      | if $receipt."сценарий" != $scenario
           or $receipt."уровеньОтказа" != 0 or $receipt."уровеньОбработчика" != 1
           or $receipt."классИсключения" != 24 or $receipt."подменаОтклонена" != true
           or $receipt."слова" != [$expected[]."слово"]
           or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-3:-2] != "0"
           or any($requiredFields[]; $control[.] != "0")
        then error("Неверная квитанция таймерных доступов на EL0: " + $scenario)
        else
          ($expected | map({key:(registerAccessKey | tojson), value:."слово"}) | from_entries) as $words
          | [."деталиСистемныхДоступов"[]
                | select(directRegisterAccess)
                | select($words[registerAccessKey | tojson] != null)] as $accesses
          | if ([$accesses[] | registerAccessKey] | sort) != ([$expected[] | registerAccessKey] | sort)
               or any($accesses[]; ."правилаПоEL".EL0."ветвь" !=
                    {"тип":"AST.Function","имя":"AArch64_SystemAccessTraptoEL1orEL2"})
            then error("Правила таймерных доступов на EL0 расходятся с гостевыми исключениями: " + $scenario)
            else . + {($summary): {"доступы": [$accesses[] | {
                    "регистр": ."регистр", "направление": ."направление",
                    "правило": ."правилаПоEL".EL0."ветвь"}], "результат":"согласуется"}}
              | ."деталиСистемныхДоступов" |= map(
                  if directRegisterAccess then
                      $words[registerAccessKey | tojson] as $word
                      | if $word == null then . else . + {"гостевойОтказ": guestRejection($receipt; $word)} end
                  else . end)
            end
        end
    end;

def compareCounterRejections:
    compareTimerRejections(."проверкаСчётчиковVZ"; "--vz-счётчики-el0"; ["EL0PCTEN","EL0VCTEN"];
        [{"регистр":"CNTFRQ_EL0","направление":"чтение","слово":"d53be003"},
         {"регистр":"CNTPCT_EL0","направление":"чтение","слово":"d53be023"},
         {"регистр":"CNTVCT_EL0","направление":"чтение","слово":"d53be043"}]; "сверкаОтказовСчётчиков");

def comparePhysicalTimerRejections:
    compareTimerRejections(."проверкаФизическогоТаймераEL0VZ"; "--vz-физический-таймер-el0"; ["EL0PTEN"];
        [{"регистр":"CNTP_CTL_EL0","направление":"чтение","слово":"d53be223"},
         {"регистр":"CNTP_CTL_EL0","направление":"запись","слово":"d51be23f"},
         {"регистр":"CNTP_CVAL_EL0","направление":"чтение","слово":"d53be243"},
         {"регистр":"CNTP_CVAL_EL0","направление":"запись","слово":"d51be25f"},
         {"регистр":"CNTP_TVAL_EL0","направление":"чтение","слово":"d53be203"},
         {"регистр":"CNTP_TVAL_EL0","направление":"запись","слово":"d51be21f"}]; "сверкаОтказовФизическогоТаймера");

def compareVirtualTimerRejections:
    compareTimerRejections(."проверкаВиртуальногоТаймераEL0VZ"; "--vz-виртуальный-таймер-el0"; ["EL0VTEN"];
        [{"регистр":"CNTV_CTL_EL0","направление":"чтение","слово":"d53be323"},
         {"регистр":"CNTV_CTL_EL0","направление":"запись","слово":"d51be33f"},
         {"регистр":"CNTV_CVAL_EL0","направление":"чтение","слово":"d53be343"},
         {"регистр":"CNTV_CVAL_EL0","направление":"запись","слово":"d51be35f"},
         {"регистр":"CNTV_TVAL_EL0","направление":"чтение","слово":"d53be303"},
         {"регистр":"CNTV_TVAL_EL0","направление":"запись","слово":"d51be31f"}]; "сверкаОтказовВиртуальногоТаймера");

def compareRegisterAccesses($receipt; $scenario; $profileMatches; $expected; $values; $summary):
    if $receipt == null then .
    elif $receipt."сценарий" != $scenario or $receipt."уровень" != 0
         or ($profileMatches | not) or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-3:-2] != "0"
         or $receipt."слова" != [$expected[]."слово"] or $receipt."значения" != $values
         or $receipt."подменаОтклонена" != true
    then error("Неверная квитанция доступов к регистрам на EL0: " + $scenario)
    else
      ($expected | INDEX(registerAccessKey | tojson)) as $cases
      | [."деталиСистемныхДоступов"[] | select(directRegisterAccess)
           | select($cases[registerAccessKey | tojson] != null)] as $accesses
      | if ([$accesses[] | registerAccessKey] | sort) != ([$expected[] | registerAccessKey] | sort)
           or any($accesses[]; $cases[registerAccessKey | tojson] as $case
                | ."правилаПоEL".EL0."ветвь" != {"тип":"AST.Assignment","имя":null,"назначение":$case."назначение"})
        then error("Правила доступа к регистрам на EL0 расходятся с гостевым исполнением: " + $scenario)
        else . + {($summary):{"доступов":($expected | length),"результат":"согласуется"}}
          | ."деталиСистемныхДоступов" |= map(
              if directRegisterAccess then
                  $cases[registerAccessKey | tojson] as $case
                  | if $case == null then .
                    else . + {"гостевоеИсполнение": {
                        "сценарий":$receipt."сценарий","уровень":$receipt."уровень",
                        "слово":$case."слово","значение":$values[$case."регистр"],
                        "образSHA256":$receipt."образSHA256"}} end
              else . end)
        end
    end;

def compareFPRegisterAccesses:
    compareRegisterAccesses(."проверкаРегистровFPEL0VZ"; "--vz-fp-регистры-el0";
        (."проверкаРегистровFPEL0VZ".FPEN == "11" and ."наблюдаемыеУправляющиеПоля".CPACR_EL1.FPEN == "11");
        [{"регистр":"FPCR","направление":"запись","слово":"d51b4402","назначение":"FPCR"},
         {"регистр":"FPCR","направление":"чтение","слово":"d53b4403","назначение":"X"},
         {"регистр":"FPSR","направление":"запись","слово":"d51b4422","назначение":"FPSR"},
         {"регистр":"FPSR","направление":"чтение","слово":"d53b4423","назначение":"X"}];
        {"FPCR":"00800000","FPSR":"08000000"}; "сверкаРегистровFPEL0");

def compareThreadRegisterAccesses:
    compareRegisterAccesses(."проверкаРегистровПотокаEL0VZ"; "--vz-регистры-потока-el0"; true;
        [{"регистр":"TPIDRRO_EL0","направление":"чтение","слово":"d53bd063","назначение":"X"},
         {"регистр":"TPIDR_EL0","направление":"запись","слово":"d51bd042","назначение":"TPIDR_EL0"},
         {"регистр":"TPIDR_EL0","направление":"чтение","слово":"d53bd043","назначение":"X"},
         {"регистр":"NZCV","направление":"запись","слово":"d51b4202","назначение":null},
         {"регистр":"NZCV","направление":"чтение","слово":"d53b4203","назначение":"X"}];
        {"TPIDR_EL0":"1234000000003456","TPIDRRO_EL0":"0000000000001357","NZCV":"a0000000"};
        "сверкаРегистровПотокаEL0");

def cacheAccessWord:
    if ."регистр" == "CTR_EL0" and ."операция" == "A64.MRS" and directRegisterAccess then "d53b0022"
    elif ."регистр" == "DC ZVA" and ."операция" == "A64.DC" and ."именаКодировок" == ["ZVA"] then "d50b7423"
    else null end;

def compareSystemRejections($receipt; $scenario; $exceptionClass; $words; $profileMatches; $summary; $mayBeUnknown; word):
    if $receipt == null then .
      elif $receipt."сценарий" != $scenario
           or $receipt."уровеньОтказа" != 0 or $receipt."уровеньОбработчика" != 1
           or $receipt."классИсключения" != $exceptionClass or $receipt."подменаОтклонена" != true
           or $receipt."слова" != $words
           or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-3:-2] != "0"
           or ($profileMatches | not)
      then error("Неверная квитанция системных доступов на EL0: " + $scenario)
      else
        (if $exceptionClass == 0 then "Undefined" else "AArch64_SystemAccessTraptoEL1orEL2" end) as $trap
        |
        [."деталиСистемныхДоступов"[] | select(word != null)] as $accesses
        | if ([$accesses[] | word] | sort) != ($receipt."слова" | sort)
             or any($accesses[]; . as $row | ."правилаПоEL".EL0."ветвь" as $rule
                | $rule != {"тип":"AST.Function","имя":$trap}
                  and ($rule != null or ($mayBeUnknown | index($row."регистр")) == null))
          then error("Правила системных доступов на EL0 расходятся с гостевыми исключениями: " + $scenario)
          else [$accesses[] | select(."правилаПоEL".EL0."ветвь" == null) | ."регистр"] as $unknown
            | . + {($summary): ({"доступов":($words | length),"результат":"согласуется"}
                | if ($unknown | length) > 0 then
                    . + {"результат":"частично-согласуется","безОпределённогоПравила":$unknown}
                  else . end)}
            | ."деталиСистемныхДоступов" |= map(
                word as $word
                | if $word == null then . else . + {"гостевойОтказ": guestRejection($receipt; $word)} end)
          end
      end;

def compareCacheRejections:
    compareSystemRejections(."проверкаКэшаEL0VZ"; "--vz-кэш-el0"; 24; ["d53b0022","d50b7423"];
        (."наблюдаемыеУправляющиеПоля".SCTLR_EL1 | .UCT == "0" and .DZE == "0");
        "сверкаОтказовКэша"; []; cacheAccessWord);

def rctxAccessWord:
    if ."именаКодировок" != ["RCTX"] then null
    else { "A64.CFP":{"CFP RCTX":"d50b7383"},
           "A64.CPP":{"CPP RCTX":"d50b73e3"},
           "A64.DVP":{"DVP RCTX":"d50b73a3"}}[."операция"][."регистр"]
    end;

def compareRCTXRejections:
    compareSystemRejections(."проверкаRCTXEL0VZ"; "--vz-rctx-el0"; 24; ["d50b7383","d50b73e3","d50b73a3"];
        (."наблюдаемыеУправляющиеПоля".SCTLR_EL1.EnRCTX == "0"
         and (."наблюдаемыеРегистры".ID_AA64ISAR1_EL1[-11:-10] | type == "string" and test("^[1-9a-f]$")));
        "сверкаОтказовRCTX"; []; rctxAccessWord);

def cacheMaintenanceWord:
    if ."операция" == "A64.DC" and ."именаКодировок" == [(."регистр" | ltrimstr("DC "))] then
        {"DC CVAC":"d50b7a23","DC CIVAC":"d50b7e23",
         "DC CVAP":"d50b7c23","DC CVADP":"d50b7d23"}[."регистр"]
    else null end;

def compareCacheMaintenanceRejections:
    compareSystemRejections(."проверкаОбслуживанияКэшаEL0VZ"; "--vz-обслуживание-кэша-el0"; 24;
        ["d50b7a23","d50b7e23","d50b7c23","d50b7d23"];
        (."наблюдаемыеУправляющиеПоля".SCTLR_EL1.UCI == "0"
         and (."наблюдаемыеУправляющиеПоля".CLIDR_EL1.LoC | IN("001","010","011","100","101","110","111"))
         and (."наблюдаемыеРегистры".ID_AA64ISAR1_EL1[-1:] | type == "string" and test("^[2-9a-f]$")));
        "сверкаОтказовОбслуживанияКэша"; []; cacheMaintenanceWord);

def cachePoUWord:
    if ."операция" == "A64.DC" and ."регистр" == "DC CVAU" and ."именаКодировок" == ["CVAU"] then "d50b7b23"
    elif ."операция" == "A64.IC" and ."регистр" == "IC IVAU" and ."именаКодировок" == ["IVAU"] then "d50b7523"
    else null end;

def compareCachePoURejections:
    compareSystemRejections(."проверкаКэшаPoUEL0VZ"; "--vz-кэш-pou-el0"; 24; ["d50b7b23","d50b7523"];
        (."наблюдаемыеУправляющиеПоля".SCTLR_EL1.UCI == "0"
         and ."наблюдаемыеУправляющиеПоля".CTR_EL0.DIC == "0");
        "сверкаОтказовКэшаPoU"; ["DC CVAU"]; cachePoUWord)
    | ."деталиСистемныхДоступов" |= map(
        if has("правилоEL0ПриПерехватеPoU") and ."гостевойОтказ"."сценарий" == "--vz-кэш-pou-el0"
        then ."правилоEL0ПриПерехватеPoU"."перехват" as $trap
          | ("EL" + (."гостевойОтказ"."уровеньОбработчика" | tostring)) as $handler
          | if $trap."классИсключения" == ."гостевойОтказ"."классИсключения"
               and (($trap."уровни" // []) | index($handler)) != null
            then . + {"сверкаПерехватаPoU":"согласуется"}
            else error("Перехват DC CVAU не соответствует гостевой квитанции")
            end
        else . end);

def tpidrroRejectionWord:
    if ."регистр" == "TPIDRRO_EL0" and ."операция" == "A64.MSRregister" and directRegisterAccess
    then "d51bd07f" else null end;

def compareTPIDRRORejection:
    compareSystemRejections(."проверкаЗапретаTPIDRROEL0VZ"; "--vz-запрет-tpidrro-el0"; 0; ["d51bd07f"];
        true; "сверкаЗапретаTPIDRROEL0"; []; tpidrroRejectionWord);

def cntfrqWriteAccess:
    ."регистр" == "CNTFRQ_EL0" and ."операция" == "A64.MSRregister" and ."направление" == "запись";

def compareCNTFRQWrite:
    ."проверкаЗапретаЗаписиЧастотыVZ" as $receipt
    | if $receipt == null then .
      elif ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-запрет-записи-частоты","уровниОтказа":[1,0],"уровеньОбработчика":1,
               "классИсключения":0,"слово":"d51be004","частотаСохранена":true,"подменаОтклонена":true}
           or $receipt."образSHA256" == $receipt."контрольSHA256"
           or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
           or (."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-4:-2] != "00")
           or ([."деталиСистемныхДоступов"[] | select(cntfrqWriteAccess) |
                 [."правилаПоEL".EL1."ветвь",."правилаПоEL".EL0."ветвь"]] !=
                [[{"тип":"AST.Assignment","имя":null,"назначение":"CNTFRQ_EL0"},
                  {"тип":"AST.Function","имя":"Undefined"}]])
      then error("Неверная квитанция отказа записи CNTFRQ_EL0 или профиль системного доступа")
      else
        ."деталиСистемныхДоступов" |= map(
            if cntfrqWriteAccess then . + {"гостевойОтказ":$receipt}
            else . end)
        | ."сверкаЗаписиЧастоты" = {"EL0":"согласуется","EL1":"расхождение"}
      end;

def attachPstateImmediateAccesses:
    ."проверкаЗаписейPSTATEEL1VZ" as $receipt
    | if $receipt == null then .
      else
        {"DIT":["d503405f","d503415f"],"PAN":["d500409f","d500419f"],
         "UAO":["d500407f","d500417f"],"SPSel":["d50040bf","d50041bf"]} as $words
        | ["DIT","PAN","UAO","SPSel"] as $names
        | (."деталиСистемныхДоступов" | map(select(."операция"=="A64.MSRimmediate"
           and .["именаКодировок"]==[."регистр"] and ($words[."регистр"] != null)))) as $accesses
        | ."источник" as $source
        | if $receipt."сценарий" != "--vz-записи-pstate-el1" or $receipt."уровень" != 1
             or $receipt."значения" != {"состояниеВосстановлено":true,"записаны":[0,1]}
             or $receipt."подменаОтклонена" != true
             or $receipt."слова" != [$names[] | $words[.][]]
             or [$receipt."кодировки"[] | [."слово",."путь",."источник"]] !=
                ([ $names[] | $words[.][] ] | map([.,["A64","control","pstate","MSR_SI_pstate"], $source]))
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ($accesses | map(."регистр") | sort) != ($names | sort)
             or any($accesses[]; ."регистр" as $name | ."правилаПоEL".EL1 as $rule
                   | ."условиеНаличия" != true or $rule."наличиеУровня" != true
                     or $rule."ветвь" != {"тип":"AST.Assignment","имя":$name,
                       "назначение":("PSTATE."+(if $name == "SPSel" then "SP" else $name end)),
                       "источник":"MSR-immediate"})
          then error("Неверная квитанция записи PSTATE на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
              if ."операция"=="A64.MSRimmediate" and ."именаКодировок"==[."регистр"] and $words[."регистр"] != null
              then $words[."регистр"] as $accessWords | . + {"гостевоеИсполнение":
                    ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256","слова":$accessWords})}
              else . end)
          end
      end;

def attachPstateImmediateEL0:
    ."проверкаЗаписейPSTATEEL0VZ" as $receipt
    | if $receipt == null then .
      else
        {"DIT":["d503405f","d503415f"],"PAN":["d500419f"],
         "UAO":["d500417f"],"SPSel":["d50041bf"]} as $words
        | ["DIT","PAN","UAO","SPSel"] as $names
        | ."источник" as $source
        | (."деталиСистемныхДоступов" | map(select(."операция"=="A64.MSRimmediate"
           and .["именаКодировок"]==[."регистр"] and ($words[."регистр"] != null)))) as $accesses
        | if $receipt."сценарий" != "--vz-записи-pstate-el0" or $receipt."уровень" != 0
             or $receipt."значения" != {"состояниеВосстановлено":true,"записаны":[0,1],
                                         "отказов":3,"классИсключения":0,"уровеньОбработчика":1}
             or $receipt."подменаОтклонена" != true
             or $receipt."слова" != [$names[] | $words[.][]]
             or [$receipt."кодировки"[] | [."слово",."путь",."источник"]] !=
                ([$names[] | $words[.][]] | map([.,["A64","control","pstate","MSR_SI_pstate"],$source]))
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ($accesses | map(."регистр") | sort) != ($names | sort)
             or any($accesses[]; ."регистр" as $name | ."правилаПоEL".EL0 as $rule
                   | ."условиеНаличия" != true or $rule."наличиеУровня" != true
                     or $rule."ветвь" != (if $name == "DIT" then
                         {"тип":"AST.Assignment","имя":"DIT","назначение":"PSTATE.DIT","источник":"MSR-immediate"}
                       else {"тип":"AST.Function","имя":"Undefined","источник":"MSR-immediate"} end))
          then error("Неверная квитанция записи PSTATE на EL0")
          else
            ."деталиСистемныхДоступов" |= map(
              if ."операция"=="A64.MSRimmediate" and ."именаКодировок"==[."регистр"] and $words[."регистр"] != null
              then if ."регистр" == "DIT"
                   then . + {"гостевоеИсполнениеEL0":
                        ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256","слова":$words.DIT})}
                   else . + {"гостевойОтказ":guestRejection(
                       ($receipt + {"уровеньОтказа":0,"уровеньОбработчика":1,"классИсключения":0}); $words[."регистр"][0])}
                   end
              else . end)
          end
      end;

def pstateWordObservations:
    {"5f":["011","010"],"9f":["000","100"],"7f":["000","011"],"bf":["000","101"]} as $operands
    | [.["проверкаЗаписейPSTATEEL1VZ","проверкаЗаписейPSTATEEL0VZ"] | objects as $receipt | $receipt."кодировки"[]
        | ."слово" as $word | ."поля" as $fields
        | if [$fields.op1,$fields.op2] != $operands[$word[6:]]
          then error("Неверные операнды гостевого слова PSTATE")
          elif $receipt."уровень" == 1 or $word[6:] == "5f"
          then ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256"})
               + {"слово":$word,"поляКодировки":$fields}
          else (guestRejection(
    ($receipt + {"уровеньОтказа":$receipt."уровень",
     "классИсключения":$receipt."значения"."классИсключения",
     "уровеньОбработчика":$receipt."значения"."уровеньОбработчика"}); $word)
    + {"поляКодировки":$fields}) end];

def compareActlrNmi:
    ."проверкаОтказовActlrNmiEL1VZ" as $receipt
    | if $receipt == null then .
      else
        {"ACTLR_EL2":"d53c1023","ICC_NMIAR1_EL1":"d538c9a3"} as $words
        | [$words.ACTLR_EL2,$words.ICC_NMIAR1_EL1] as $expected
        | ."источник" as $source
        | (."деталиСистемныхДоступов" | map(select(."операция"=="A64.MRS"
           and ."именаКодировок"==[."регистр"] and $words[."регистр"] != null))) as $accesses
        | if $receipt."сценарий" != "--vz-отказы-actlr-nmi-el1" or $receipt."уровеньОтказа" != 1
             or $receipt."уровеньОбработчика" != 1 or $receipt."классИсключения" != 0
             or $receipt."подменаОтклонена" != true or $receipt."слова" != $expected
             or [$receipt."кодировки"[] | [."слово",."путь",."источник"]] !=
                ($expected | map([.,["A64","control","systemmove","MRS_RS_systemmove"],$source]))
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-4:-2] != "00"
             or ."наблюдаемыеРегистры".ID_AA64PFR1_EL1[-10:-9] != "0"
             or ($accesses | map([."регистр",."правилаПоEL".EL1."ветвь",."правилаПоEL".EL1."причина"]) | sort) !=
                [["ACTLR_EL2",{"тип":"AST.Function","имя":"Undefined"},null],
                 ["ICC_NMIAR1_EL1",null,"доступ-исключён-условием"]]
          then error("Неверная квитанция чтений ACTLR_EL2 и ICC_NMIAR1_EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                if ."операция"=="A64.MRS" and ."именаКодировок"==[."регистр"] and $words[."регистр"] != null
                then . + {"гостевойОтказ":guestRejection($receipt;$words[."регистр"])}
                else . end)
            | ."сверкаОтказовActlrNmiEL1" = {"ACTLR_EL2":"согласуется","ICC_NMIAR1_EL1":"согласуется"}
          end
      end;

def attachAddressTranslationEL1($catalog):
    ."проверкаПравТрансляцииEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["S1E1R","d5087815"],["S1E1W","d5087835"],["S1E0R","d5087855"],
         ["S1E0W","d5087875"],["S1E1RP","d5087915"],["S1E1WP","d5087935"]] as $cases
        | INDEX($cases[]; .[0] | "AT " + .) as $index
        | [. "деталиСистемныхДоступов"[] | select(."операция"=="A64.AT"
             and $index[."регистр"] != null and ."именаКодировок" == [$index[."регистр"][0]])] as $matched
        | if $receipt."сценарий" != "--vz-права-трансляции-el1" or $receipt."уровень" != 1
             or $receipt."подменаОтклонена" != true
             or ($receipt."значения" | del(."контрольMAIRSHA256")) !=
                            {"доступовПриPAN0":6,"сбойПравПриPAN1":15,"атрибутыPAR":[68,255,68],"значениеСтраницы":7}
             or ($receipt."значения"."контрольMAIRSHA256" as $hash |
                            $hash == $receipt."образSHA256" or $hash == $receipt."контрольSHA256"
                            or ($hash | type != "string" or (test("^[0-9a-f]{64}$") | not)))
             or $receipt."слова" != ($cases | map(.[1]))
             or $receipt."кодировки" != [ $cases[][1] as $word | $catalog |
                  decodeA64Word(["A64","control","systeminstrs","SYS_CR_systeminstrs"]; $word)]
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ($matched | map(."регистр") | sort) != ($index | keys)
             or any($matched[]; ."правилаПоEL".EL1."ветвь" != {"тип":"AST.Function","имя":"AArch64_AT"})
          then error("Неверная квитанция прав трансляции AT")
          else
            ."деталиСистемныхДоступов" |= map(
                $index[."регистр"] as $case
                | if ."операция"!="A64.AT" or $case==null or ."именаКодировок"!=[$case[0]] then .
                  else ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256",
                         "слово":$case[1],"трансляцияПриPAN0":true}
                         + (if $case[0] | IN("S1E1RP","S1E1WP") then {"сбойПравПриPAN1":15}
                          elif $case[0] == "S1E1R" then ($receipt."значения" | {"атрибутыPAR","значениеСтраницы","контрольMAIRSHA256"})
                          else {} end)) as $observation
                    | . + {"гостеваяТрансляция":$observation}
                    | ."гостевоеИсполнение" //= $observation
                  end)
          end
      end;

def directUnavailableLevelKey:
    if ."именаКодировок" == [(."регистр" | sub("^(AT|TLBI) "; ""))] then [."регистр",."операция"] | @json
    else null end;

def compareUnavailableLevelRejections($catalog; $receipt; $scenario; $sourceCases):
    if $receipt == null then .
      else
        ($sourceCases | map({
            key:([."регистр",."операция"]|@json),word:."слово",
            form:(."операция" | if . == "A64.MRS" then "MRS_RS_systemmove"
                  elif . == "A64.MSRregister" then "MSR_SR_systemmove"
                  elif IN("A64.AT","A64.TLBI") then "SYS_CR_systeminstrs"
                    else error("Неизвестная системная инструкция") end)
        })) as $cases
        | INDEX($cases[]; .key) as $byKey
        | [ $cases[] as $case | $catalog | decodeA64Word(["A64","control",(if $case.form=="SYS_CR_systeminstrs" then "systeminstrs" else "systemmove" end),$case.form]; $case.word) ] as $encodings
        | [."деталиСистемныхДоступов"[]
           | directUnavailableLevelKey as $key
           | select($key != null and $byKey[$key] != null)
           | [$key,."правилаПоEL".EL1."ветвь"]] as $accesses
        | if $receipt."сценарий" != $scenario
             or $receipt."уровеньОтказа" != 1 or $receipt."уровеньОбработчика" != 1
             or $receipt."классИсключения" != 0 or $receipt."подменаОтклонена" != true
             or $receipt."слова" != ($cases | map(.word))
             or $receipt."кодировки" != $encodings
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-4:-2] != "00"
             or ($accesses | sort) != ($cases | map([.key,{"тип":"AST.Function","имя":"Undefined"}]) | sort)
          then error("Неверная квитанция системных отказов: " + $scenario)
          else
            ."деталиСистемныхДоступов" |= map(
              directUnavailableLevelKey as $key
              | if $key != null and $byKey[$key] != null
                then . + {"гостевойОтказ":guestRejection($receipt;$byKey[$key].word)}
                else . end)
          end
      end;

def attachESRSharedRejections($registers):
    if ."проверкаОтказовРегистровEL2НаEL1VZ" == null then .
    else
      def esrFields($register; $operation):
        [$registers."регистры"[] | select(."имя"==$register)
         | ."доступ"[] | select(."операция"==$operation)
         | ."кодировка"[] | select(.asmvalue=="ESR_EL2") | .encodings];
      INDEX(."деталиСистемныхДоступов"[]
         | select(."регистр"=="ESR_EL2" and ."именаКодировок"==["ESR_EL2"]); ."операция") as $direct
      | ["A64.MRS","A64.MSRregister"] as $operations
      | if any($operations[];
            . as $op
            | esrFields("ESR_EL1";$op) as $aliasFields
            | ($aliasFields|length)!=1 or $aliasFields!=esrFields("ESR_EL2";$op)
              or $direct[$op]."гостевойОтказ"."сценарий"!="--vz-отказы-регистров-el2-на-el1")
           or ([."деталиСистемныхДоступов"[]
                 | select(."регистр"=="ESR_EL1" and ."именаКодировок"==["ESR_EL2"])
                 | select(."правилаПоEL".EL1."ветвь"=={"тип":"AST.Function","имя":"Undefined"})
                 | ."операция"] | sort) != ($operations | sort)
        then error("Свидетельство общей кодировки ESR_EL2 не соответствует каталогу")
        else ."деталиСистемныхДоступов" |= map(
          if ."регистр"=="ESR_EL1" and ."именаКодировок"==["ESR_EL2"]
            then ."гостевойОтказ" = $direct[."операция"]."гостевойОтказ"
                 | ."источникОбщейКодировки" = "ESR_EL2"
            else . end)
        end
    end;

def directActlrEL1($operation):
    ."регистр"=="ACTLR_EL1" and ."операция"==$operation and ."именаКодировок"==["ACTLR_EL1"];

def compareActlrEL1($receipt; $operation; $word; $scenario; $form; $destination; $result):
    if $receipt == null then .
      else
        ."источник" as $source
        | if $receipt."сценарий" != $scenario or $receipt."уровеньОтказа" != 0
             or $receipt."уровеньОбработчика" != 1 or $receipt."классИсключения" != 0
             or $receipt."подменаОтклонена" != true or $receipt."слова" != [$word]
             or [$receipt."кодировки"[] | [."слово",."путь",."источник"]] !=
                [[$word,["A64","control","systemmove",$form],$source]]
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-4:-2] != "00"
             or ([."деталиСистемныхДоступов"[]|select(directActlrEL1($operation))
                | [."правилаПоEL".EL1."ветвь",."правилаПоEL".EL0."ветвь"]] !=
                [[{"тип":"AST.Assignment","имя":null,"назначение":$destination},{"тип":"AST.Function","имя":"Undefined"}]])
          then error("Неверная квитанция ACTLR_EL1: " + $scenario)
          else
            ."деталиСистемныхДоступов" |= map(
                if directActlrEL1($operation) then . + {
                     "гостевойОтказ":guestRejection($receipt;$word),
                     "гостевоеИсполнение":($receipt | {"сценарий","образSHA256","контрольSHA256","уровень":1,"слово":$word})}
                else . end)
            | .[$result] = {"EL0":"согласуется","EL1":"согласуется"}
          end
      end;

def directSpEL0Access:
    ."регистр"=="SP_EL0" and ."именаКодировок"==["SP_EL0"]
    and (."операция"|IN("A64.MRS","A64.MSRregister"));

def compareSpEL0:
    ."проверкаДоступаSpEL0VZ" as $receipt
    | if $receipt == null then .
      else
        {"A64.MRS":"d5384105","A64.MSRregister":"d5184104"} as $words
        | {"тип":"AST.Function","имя":"Undefined"} as $undefined
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-доступ-sp-el0","уровень":1,"разрешеноПриSPSel":1,"отказПриSPSel":0,
               "уровеньОбработчика":1,"классИсключения":0,"слова":[$words["A64.MRS"],$words["A64.MSRregister"]],
               "состояниеВосстановлено":true,"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]|select(directSpEL0Access)
                  | [."операция",."правилаEL1ПриSPSel"]]|sort) !=
                [["A64.MRS",{"0":$undefined,"1":{"тип":"AST.Assignment","имя":null,"назначение":"X"}}],
                 ["A64.MSRregister",{"0":$undefined,"1":{"тип":"AST.Assignment","имя":null,"назначение":"SP_EL0"}}]]
          then error("Неверная квитанция SP_EL0 или ветви доступа при SPSel")
          else
            ."деталиСистемныхДоступов" |= map(
                if directSpEL0Access then $words[."операция"] as $word | . + {
                     "гостевойОтказ":(guestRejection($receipt+{"уровеньОтказа":1};$word) + {"SPSel":0}),
                     "гостевоеИсполнение":($receipt | {"сценарий","образSHA256","контрольSHA256","уровень","слово":$word,"SPSel":1})}
                else . end)
            | ."сверкаДоступаSpEL0" = {"EL1":{"0":"отказ-согласуется","1":"исполнение-согласуется"}}
          end
      end;

def directTvalRead:
    (."регистр"|IN("CNTP_TVAL_EL0","CNTV_TVAL_EL0"))
    and ."именаКодировок"==[."регистр"] and ."операция"=="A64.MRS";

def compareTvalEnable:
    ."проверкаЧтенияTvalEL1VZ" as $receipt
    | if $receipt == null then .
      else
        {"CNTP_TVAL_EL0":"d53be207","CNTV_TVAL_EL0":"d53be307"} as $words
        | {"тип":"AST.Assignment","имя":null,"назначение":"X"} as $read
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-чтение-tval-el1","уровень":1,"enable":[0,1],"границыTvalСвереныПриEnable":1,
               "слова":[$words.CNTP_TVAL_EL0,$words.CNTV_TVAL_EL0],
               "состояниеВосстановлено":true,"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]|select(directTvalRead)
                  | [."регистр",."правилаEL1ПриEnable"]]|sort) !=
                [["CNTP_TVAL_EL0",{"0":$read,"1":$read}],["CNTV_TVAL_EL0",{"0":$read,"1":$read}]]
          then error("Неверная квитанция чтения TVAL или ветви доступа при ENABLE")
          else
            ."деталиСистемныхДоступов" |= map(
                if directTvalRead then $words[."регистр"] as $word | . + {
                     "гостевоеИсполнение":($receipt | {"сценарий","образSHA256","контрольSHA256",
                         "уровень","слово":$word,"enable","границыTvalСвереныПриEnable"})}
                else . end)
            | ."сверкаЧтенияTvalEL1" = {"доступов":2,"enable":[0,1],"границыTvalСвереныПриEnable":1}
          end
      end;

def directCodePublicationAccess:
    (."регистр"|IN("IC IVAU","IC IALLU","IC IALLUIS"))
    and ."именаКодировок"==[(."регистр"|ltrimstr("IC "))] and ."операция"=="A64.IC"
    or (."регистр"=="DC CVAU" and ."операция"=="A64.DC" and ."именаКодировок"==["CVAU"]);

def compareIcPublication:
    ."проверкаПубликацииКодаIcEL1VZ" as $receipt
    | if $receipt == null then .
      else
        {"DC CVAU":"d50b7b33","IC IVAU":"d50b7533","IC IALLU":"d508751f","IC IALLUIS":"d508711f"} as $words
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-публикация-кода-ic-el1","уровень":1,"доЗаписи":7,"послеПубликации":11,
               "слова":[$words["DC CVAU"],$words["IC IVAU"],$words["IC IALLU"],$words["IC IALLUIS"]],
               "подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]|select(directCodePublicationAccess)|."регистр"]|sort) != ($words|keys)
          then error("Неверная квитанция публикации кода после IC на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                if directCodePublicationAccess then $words[."регистр"] as $word
                | ($receipt | {"сценарий","образSHA256","контрольSHA256","уровень","слово":$word,
                              "доЗаписи","послеПубликации"}) as $publication
                | . + {"проверкаПубликацииКода":$publication,
                       "гостевоеИсполнение":(."гостевоеИсполнение" // $publication)}
                else . end)
            | ."сверкаПубликацииКодаIcEL1" = {"доступов":($words|length),"доЗаписи":7,"послеПубликации":11}
          end
      end;

def pageRemapAccess:
    [."операция",."регистр",."именаКодировок"] | @json;

def comparePageRemap:
    ."проверкаПереназначенияСтраницыEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["A64.TLBI","TLBI VMALLE1",["VMALLE1"],"d508871f","AArch64_TLBI_VMALL"],
         ["A64.TLBI","TLBI VMALLE1IS",["VMALLE1IS"],"d508831f","AArch64_TLBI_VMALL"],
         ["A64.AT","AT S1E1R",["S1E1R"],"d5087815","AArch64_AT"]] as $records
        | INDEX($records[]; .[0:3] | @json) as $accesses
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-переназначение-страницы-el1","уровень":1,"значения":[7,11,7],
               "PARСверён":true,"слова":[$records[][3]],"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]|select($accesses[pageRemapAccess]!=null)
                  | [pageRemapAccess,."правилаПоEL".EL1."ветвь"]]|sort) !=
                ([$records[]|[(.[0:3]|@json),{"тип":"AST.Function","имя":.[4]}]]|sort)
          then error("Неверная квитанция переназначения страницы на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                $accesses[pageRemapAccess] as $entry
                | if $entry == null then .
                  else ($receipt | {"сценарий","образSHA256","контрольSHA256","уровень","слово":$entry[3],
                                    "значения","PARСверён"}) as $remap
                    | . + {"проверкаПереназначенияСтраницы":$remap,
                           "гостевоеИсполнение":(."гостевоеИсполнение" // $remap)}
                  end)
            | ."сверкаПереназначенияСтраницыEL1" = {"доступов":3,"значения":[7,11,7],"PARСверён":true}
          end
      end;

def compareInitialGicSre:
    ."проверкаНачальногоSREEL1VZ" as $receipt
    | if $receipt == null then .
      elif ($receipt | del(."образSHA256",."контрольSHA256")) != {
             "сценарий":"--vz-начальный-sre-el1","уровень":1,
             "начальноеSRE":1,"подменаОтклонена":true}
           or $receipt."образSHA256" == $receipt."контрольSHA256"
           or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                  type != "string" or (test("^[0-9a-f]{64}$") | not))
      then error("Неверная квитанция начального SRE на EL1")
      else
        ($receipt."начальноеSRE"|tostring) as $sre
        | ."деталиСистемныхДоступов" |= map(
            if has("правилаEL1ПриSRE") then
              ."правилаEL1ПриSRE"[$sre] as $rule
              | if $rule == null then error("Нет правила при наблюдаемом начальном SRE")
                else . + {"правилоEL1ПриНачальномSRE":$rule} end
            else . end)
      end;

def compareGicPriority:
    ."проверкаПриоритетаGICEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["ICC_CTLR_EL1","A64.MRS","X",["d538cc82"]],
         ["ICC_PMR_EL1","A64.MRS","X",["d5384605","d5384606"]],
         ["ICC_PMR_EL1","A64.MSRregister","ICC_PMR_EL1",["d5184605","d5184606"]],
         ["ICC_SRE_EL1","A64.MSRregister","ICC_SRE_EL1",["d518cca1"]]] as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-приоритет-gic-el1","уровень":1,
               "маскаПоPRIbits":true,"PMRВосстановлен":true,
               "слова":([$records[][3][]] + ["d538cca1"]),"SREПослеЗаписи":1,"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and (if $entry[0]=="ICC_SRE_EL1" then ."правилаПоEL".EL1."ветвь" else ."ветвьПослеНастройкиGIC" end) !=
                      {"тип":"AST.Assignment","имя":null,"назначение":$entry[2]})
          then error("Неверная квитанция приоритета GIC на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then .
                  else ($receipt | if $entry[0]=="ICC_SRE_EL1" then
                        {"сценарий","уровень","образSHA256","контрольSHA256","слова":$entry[3],"SREПослеЗаписи","словоЧтения":"d538cca1"}
                        else {"сценарий","уровень","образSHA256","контрольSHA256",
                                    "слова":$entry[3],"маскаПоPRIbits","PMRВосстановлен"} end) as $priority
                    | . + {"проверкаПриоритетаGIC":$priority,
                           "гостевоеИсполнение":(."гостевоеИсполнение" // $priority)}
                  end)
          end
      end;

def aprIndexPredicate($index; $bits):
    if ._type == "AST.Integer" then .value
    elif ._type == "AST.Identifier" and .value == "m" then $index
    elif ._type == "AST.Identifier" and .value == "NUM_GIC_PRIORITY_BITS" then $bits
    elif ._type == "AST.BinaryOp" then
        (.left | aprIndexPredicate($index; $bits)) as $left
        | (.right | aprIndexPredicate($index; $bits)) as $right
        | if .op == "==" then $left == $right
          elif .op == "<" then $left < $right
          elif .op == "&&" then $left and $right
          elif .op == "||" then $left or $right
          else error("Неизвестная операция предиката индекса APR") end
    else error("Неизвестный узел предиката индекса APR") end;

def aprIndices:
    [."ветвиДоступа"[] | select(."тип"=="AST.Function" and ."имя"=="Undefined")
     | ."предикаты"[-1]
     | select(any(.. | objects; ._type=="AST.Identifier" and .value=="NUM_GIC_PRIORITY_BITS"))] as $predicates
    | if ($predicates|length) != 2 then error("Неверные предикаты индекса APR")
      else reduce range(5;8) as $bits ({};
          .[$bits|tostring] = [range(0;4) as $index
            | select(any($predicates[]; aprIndexPredicate($index; $bits))|not) | $index])
      end;

def compareGicActivePriorities:

    ."проверкаАктивныхПриоритетовGICEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["ICC_AP0R<n>_EL1","A64.MRS","ICC_AP0R<m>_EL1",["d538c883","d538c885"],"d538c8a7"],
         ["ICC_AP0R<n>_EL1","A64.MSRregister","ICC_AP0R<m>_EL1",["d518c883"],"d518c8bf"],
         ["ICC_AP1R<n>_EL1","A64.MRS","ICC_AP1R<m>_EL1",["d538c904","d538c906"],"d538c928"],
         ["ICC_AP1R<n>_EL1","A64.MSRregister","ICC_AP1R<m>_EL1",["d518c904"],"d518c93f"]] as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-активные-приоритеты-gic-el1","уровень":1,
               "битовПриоритета":5,"SRE":1,"индексыДоступа":[0],"индексыОтказа":[1],
               "классИсключения":0,"слова":([$records[] | (.[3][] , .[4])] | sort),
               "подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]
                  | [."регистр",."операция"] | @json | select($accesses[.] != null)] | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and (."именаКодировок" != [$entry[2]]
                        or ."условиеНаличия" != true or ."правилаПоEL".EL1."наличиеУровня" != true))
          then error("Неверная квитанция активных приоритетов GIC на EL1")
          else ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then . else
                    aprIndices as $indices
                    | $indices[$receipt."битовПриоритета"|tostring] as $selected
                    | if any($receipt."индексыДоступа"[]; IN($selected[])|not)
                         or any($receipt."индексыОтказа"[]; IN($selected[]))
                      then error("Граница индексов APR не совпадает с квитанцией VZ")
                      else . + {"проверкаАктивныхПриоритетовGIC":
                          ($receipt | del(."слова") + {"словаДоступа":$entry[3],"словоОтказа":$entry[4],
                                                      "доступныеИндексыПоPRIbits":$indices})}
                      end
                  end)
          end
      end;

def compareGicRegisterReceipt($receipt; $scenario; $observations; $records):
    if $receipt == null then .
      else
        INDEX($records[]; .[0:2] | @json) as $accesses
        | [$receipt."образSHA256",$receipt."контрольSHA256"] as $images
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":$scenario,"уровень":1,
               "SRE":1,"восстановлено":true,"подменаОтклонена":true,
               "слова":([$records[][3][]] | sort)} + $observations
             or ($images | unique | length) != 2
             or any($images[]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and ."правилаEL1ПриSRE"."1"."ветвь" !=
                      {"тип":"AST.Assignment","имя":null,"назначение":$entry[2]})
          then error("Неверная квитанция GIC на EL1: " + $scenario)
          else ."деталиСистемныхДоступов" |= map(
              $accesses[[."регистр",."операция"] | @json] as $entry
              | if $entry == null then .
                else ."гостевоеИсполнение" = ($receipt | . + {"слова":$entry[3]})
                end)
          end
      end;

def compareGicWritableRegisters:
    compareGicRegisterReceipt(."проверкаБинарнойТочкиGICEL1VZ"; "--vz-бинарная-точка-gic-el1"; {"значения":[5,6]};
        [
          ["ICC_BPR0_EL1","A64.MRS","X",["d538c863","d538c865"]],
          ["ICC_BPR0_EL1","A64.MSRregister","ICC_BPR0_EL1",["d518c863","d518c864"]],
          ["ICC_BPR1_EL1","A64.MRS","X",["d538cc63","d538cc65"]],
          ["ICC_BPR1_EL1","A64.MSRregister","ICC_BPR1_EL1",["d518cc63","d518cc64"]]
        ])
    | compareGicRegisterReceipt(."проверкаРазрешенияГруппGICEL1VZ"; "--vz-разрешение-групп-gic-el1"; {"значения":[0,1]};
        [
          ["ICC_IGRPEN0_EL1","A64.MRS","X",["d538ccc3","d538ccc5"]],
          ["ICC_IGRPEN0_EL1","A64.MSRregister","ICC_IGRPEN0_EL1",["d518ccc3","d518ccc4"]],
          ["ICC_IGRPEN1_EL1","A64.MRS","X",["d538cce3","d538cce5"]],
          ["ICC_IGRPEN1_EL1","A64.MSRregister","ICC_IGRPEN1_EL1",["d518cce3","d518cce4"]]
        ])
    | compareGicRegisterReceipt(."проверкаПустойГруппы0GICEL1VZ"; "--vz-пустая-группа0-gic-el1";
      {"группа":0,"разрешена":false,"ответ":1023};
      [
        ["ICC_HPPIR0_EL1","A64.MRS","X",["d538c845"]],
        ["ICC_IAR0_EL1","A64.MRS","X",["d538c806"]]
      ]);

def gicOrderFields($scenario; $words):
    {"сценарий":$scenario,"уровень":1,
     "порядки":[[2,1],[1,2]],"активныеПриоритеты":[64,128],"пустаяОчередь":1023,
     "слова":$words,"подменаОтклонена":true,
     "порогPMR":[128,255],"ожидающийПриПороге":true};

def compareGicGroup0Order:
    ."проверкаАрбитражаГруппы0GICEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [
          ["ICC_HPPIR0_EL1","A64.MRS","X","d538c84c"],
          ["ICC_IAR0_EL1","A64.MRS","X","d538c80c"],
          ["ICC_RPR_EL1","A64.MRS","X","d538cb6d"],
          ["ICC_EOIR0_EL1","A64.MSRregister","ICC_EOIR0_EL1","d518c82c"],
          ["ICC_PMR_EL1","A64.MSRregister","ICC_PMR_EL1","d518460c"]
        ] as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | [$receipt."образSHA256",$receipt."обратныйSHA256",$receipt."контрольSHA256",
           $receipt."контрольПорогаSHA256"] as $images
        | if ($receipt | del(."образSHA256",."обратныйSHA256",."контрольSHA256",."контрольПорогаSHA256"))
             != (gicOrderFields("--vz-арбитраж-группы0-gic-el1"; [$records[][3]]) + {"группа":0,"SRE":1})
             or ($images | unique | length) != 4
             or any($images[]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and ."правилаEL1ПриSRE"."1"."ветвь" !=
                      {"тип":"AST.Assignment","имя":null,"назначение":$entry[2]})
          then error("Неверная квитанция арбитража группы 0 GIC на EL1")
          else ."деталиСистемныхДоступов" |= map(
              $accesses[[."регистр",."операция"] | @json] as $entry
              | if $entry == null then .
                else ($receipt | ."слова" = [$entry[3]]) as $execution
                  | . + {"проверкаАрбитражаГруппы0GIC":$execution,
                         "гостевоеИсполнение":(."гостевоеИсполнение" // $execution)}
                end)
          end
      end;

def compareGicSgi:
    ."проверкаSGIGICEL1VZ" as $receipt
    | if $receipt == null then .
      else
        ["ICC_SGI0R_EL1","ICC_SGI1R_EL1","ICC_ASGI1R_EL1"] as $names
        | [$receipt."группы"[]
           | ."образSHA256",."пустойПолучательSHA256",."образASGISHA256",."контрольSHA256"] as $images
        | if ($receipt | del(."группы")) !=
             {"сценарий":"--vz-sgi-gic-el1","уровень":1,"SRE":1,"получательИзMPIDR":true}
             or [$receipt."группы"[]."группа"] != [0,1]
             or ($images | unique | length) != 8
             or any($images[]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or any($receipt."группы"[];
                 ."группа" as $group
                 | del(."образSHA256",."пустойПолучательSHA256",."образASGISHA256",."контрольSHA256") !=
                   {"группа":$group,"словоSGI":(["d518cbee","d518cbae"][$group]),"словоASGI":"d518cbce",
                    "доставлены":[1,2],"ожидающиеБезПолучателя":[],"ожидающиеASGI":[],"ожидающиеКонтроля":[1,2]})
             or ([."деталиСистемныхДоступов"[]
                   | select(."операция" == "A64.MSRregister" and (."регистр" | IN($names[])))
                   | ."регистр"] | sort) != ($names | sort)
             or any(."деталиСистемныхДоступов"[];
                    ."регистр" as $name
                    | (."операция" == "A64.MSRregister" and ($name | IN($names[])))
                      and ."правилаEL1ПриSRE"."1"."ветвь" !=
                        {"тип":"AST.Assignment","имя":null,"назначение":$name})
          then error("Неверная квитанция SGI на EL1")
          else ."деталиСистемныхДоступов" |= map(
              ."регистр" as $name
              | ($names | index($name)) as $index
              | if ."операция" != "A64.MSRregister" or $index == null then .
                else ."гостевоеИсполнение" = ($receipt | { "сценарий","уровень","SRE","получательИзMPIDR" } +
                    (if $index == 2 then
                        {"слова":["d518cbce"],"группы":[$receipt."группы"[]
                           | {"группа","образASGISHA256","ожидающиеASGI","контрольSHA256","ожидающиеКонтроля"}]}
                     else $receipt."группы"[$index]
                          | {"группа","образSHA256","пустойПолучательSHA256","доставлены","ожидающиеБезПолучателя",
                             "слова":[."словоSGI"]}
                     end))
                end)
          end
      end;

def compareGicOrder:
    ."проверкаАрбитражаGICEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["ICC_HPPIR1_EL1","A64.MRS","X",["d538cc4c"]],
         ["ICC_IAR1_EL1","A64.MRS","X",["d538cc0c"]],
         ["ICC_RPR_EL1","A64.MRS","X",["d538cb6d"]],
         ["ICC_EOIR1_EL1","A64.MSRregister","ICC_EOIR1_EL1",["d518cc2c"]],
         ["ICC_PMR_EL1","A64.MSRregister","ICC_PMR_EL1",["d518460c"]],
         ["ICC_CTLR_EL1","A64.MRS","X",["d538cc8c"]],
         ["ICC_CTLR_EL1","A64.MSRregister","ICC_CTLR_EL1",["d518cc8c"]],
         ["ICC_DIR_EL1","A64.MSRregister","ICC_DIR_EL1",["d518cb2c"]]] as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | $receipt."раздельноеЗавершение" as $split
        | [$receipt."образSHA256",$receipt."обратныйSHA256",$receipt."контрольSHA256",
           $receipt."контрольПорогаSHA256",$split."образSHA256",$split."обратныйSHA256",
           $split."контрольSHA256"] as $images
        | if ($receipt | del(."раздельноеЗавершение",."образSHA256",."обратныйSHA256",."контрольSHA256",."контрольПорогаSHA256")) != gicOrderFields("--vz-арбитраж-gic-el1"; [$records[:5][][3][]])
             or ($split | del(."образSHA256",."обратныйSHA256",."контрольSHA256")) != {
               "послеEOIRАктивно":true,"послеDIRАктивно":false,"RPRПослеEOIR":255,
               "слова":[$records[5:][][3][]]}
             or ($images | unique | length) != 7
             or any($images[]; type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and ."ветвьПослеНастройкиGIC" !=
                      {"тип":"AST.Assignment","имя":null,"назначение":$entry[2]})
          then error("Неверная квитанция арбитража GIC на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then .
                  else ($receipt | {"сценарий","уровень","образSHA256","обратныйSHA256","контрольSHA256",
                                    "слова":$entry[3],"порядки","активныеПриоритеты","пустаяОчередь","контрольПорогаSHA256",
                                    "порогPMR","ожидающийПриПороге"}) as $order
                    | ($order | if $entry[0] | IN("ICC_CTLR_EL1","ICC_DIR_EL1")
                       then . + ($split | { "образSHA256","обратныйSHA256","контрольSHA256" })
                       else . end) as $execution
                    | . + {"проверкаАрбитражаGIC":($execution + {"раздельноеЗавершение":$split}),
                           "гостевоеИсполнение":(."гостевоеИсполнение" // $execution)}
                  end)
          end
      end;

def compareRunningDebugRejections:
    ."проверкаОтказовDLRDSPSREL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["DLR_EL0","A64.MRS","d53b4527"],["DLR_EL0","A64.MSRregister","d51b453f"],
         ["DSPSR_EL0","A64.MRS","d53b4507"],["DSPSR_EL0","A64.MSRregister","d51b451f"]] as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | {"_type":"AST.UnaryOp","op":"!",
           "expr":{"_type":"AST.Function","name":"Halted","arguments":[],"parameters":[]}} as $guard
        | [."деталиСистемныхДоступов"[]
            | select($accesses[[."регистр",."операция"] | @json] != null)] as $matched
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-отказы-dlr-dspsr-el1","уровень":1,"Halted":false,
               "отказов":4,"классИсключения":0,"слова":([$records[][2]] | sort),"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([$matched[] | [."регистр",."операция"] | @json] | sort) != ($accesses | keys)
             or any($matched[]; ."именаКодировок" != [."регистр"] or ."условиеНаличия" != true
                  or ."правилаПоEL".EL1."наличиеУровня" != true
                  or ."правилаПоEL".EL1."предикат" != $guard
              or (has("правилаВнеРежимаОтладки") and
                  ."правилаВнеРежимаОтладки".EL1."ветвь" != {"тип":"AST.Function","имя":"Undefined"})
                  or all(."ветвиДоступа"[]; ."имя" != "Undefined" or (."предикаты" | index($guard)) == null))
          then error("Неверная квитанция отказов DLR и DSPSR на EL1")
          else ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then . else
                    . + {"гостевойОтказ":
                      (guestRejection($receipt + {"уровеньОтказа":1,"уровеньОбработчика":1}; $entry[2])
                       + {"Halted":false})}
                  end)
          end
      end;

def compareDebugChannel:
    ."проверкаКаналаОтладкиEL1VZ" as $receipt
    | if $receipt == null then .
      else
        ([["MDCCINT_EL1","A64.MRS",["d5300203","d5300204"]],
         ["MDCCINT_EL1","A64.MSRregister",["d5100203"]],
         ["MDCCSR_EL0","A64.MRS",["d5330105","d5330106"]]]
          + (if ($receipt."слова" | length) == 5 then [] else
              [["DBGDTR_EL0","A64.MRS",["d5330403"]],
               ["DBGDTR_EL0","A64.MSRregister",["d5130403"]],
               ["DBGDTRRX_EL0","A64.MRS",["d5330504"]],
               ["DBGDTRTX_EL0","A64.MSRregister",["d5130503"]],
               ["OSDTRRX_EL1","A64.MRS",["d5300045"]],
               ["OSDTRRX_EL1","A64.MSRregister",["d5100045"]],
               ["OSDTRTX_EL1","A64.MRS",["d5300346"]],
               ["OSDTRTX_EL1","A64.MSRregister",["d5100346"]]]
            end)) as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | [ ."деталиСистемныхДоступов"[]
            | select($accesses[[."регистр",."операция"] | @json] != null)] as $matched
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-канал-отладки-el1","уровень":1,"Halted":false,
               "MDCCINTСохранён":true,"MDCCSRСтабилен":true,
               "слова":([$records[][2][]] | sort),"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([$matched[] | [."регистр",."операция"] | @json] | sort) != ($accesses | keys)
             or any($matched[]; ."именаКодировок" != [."регистр"] or ."условиеНаличия" != true
                  or ."правилаПоEL".EL1."наличиеУровня" != true
              or (has("правилаВнеРежимаОтладки") and
                  ."правилаВнеРежимаОтладки".EL1."ветвь" != (if ."операция"=="A64.MSRregister" and (."регистр"|IN("DBGDTR_EL0","DBGDTRTX_EL0"))
                        then {"тип":"AST.Function","имя":"Write_DBGDTR_EL0"}
                        else {"тип":"AST.Assignment","имя":null,
                    "назначение":(if ."операция"=="A64.MRS" then "X" else ."регистр" end)} end)))
    then error("Неверная квитанция канала отладки на EL1")
          else ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then . else
                    . + {"гостевоеИсполнение":
                     ($receipt | {"сценарий","уровень","Halted","образSHA256","контрольSHA256","слова":$entry[2]})}
                  end)
          end
      end;

def compareDebugOSLock:
    ."проверкаБлокировкиОтладкиEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["OSLSR_EL1","A64.MRS",["d5301183","d5301186","d530118a"]],
         ["OSLAR_EL1","A64.MSRregister",["d5101089","d510109f"]],
         ["OSECCR_EL1","A64.MRS",["d5300644","d5300645","d5300647","d5300648"]],
         ["OSECCR_EL1","A64.MSRregister",["d510064b"]]] as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | [ ."деталиСистемныхДоступов"[]
            | select($accesses[[."регистр",."операция"] | @json] != null)] as $matched
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-блокировка-отладки-el1","уровень":1,"OSLK":[1,0,1],
               "OSECCRСохранён":true,"проверенныеБитыOSECCR":[0,4,16],"слова":([$records[][2][]] | sort),"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ([$matched[] | [."регистр",."операция"] | @json] | sort) != ($accesses | keys)
             or any($matched[]; ."именаКодировок" != [."регистр"] or ."условиеНаличия" != true
                  or ."правилаПоEL".EL1."наличиеУровня" != true
                  or (."регистр" == "OSECCR_EL1" and has("правилаEL1ПриOSLK") and
                      ({"тип":"AST.Assignment","имя":null,"назначение":"X"} as $read
                       | ."правилаEL1ПриOSLK" != (if ."операция"=="A64.MRS" then {"0":$read,"1":$read}
                         else {"0":{"тип":"AST.Return","имя":null},
                               "1":{"тип":"AST.Assignment","имя":null,"назначение":"OSECCR_EL1"}} end))))
          then error("Неверная квитанция блокировки отладки на EL1")
          else ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then . else
                    . + {"гостевоеИсполнение":
                     ($receipt | {"сценарий","уровень","OSLK","образSHA256","контрольSHA256","слова":$entry[2]})}
                  end)
          end
      end;

def compareDebugBank:
    ."проверкаГраницОтладкиEL1VZ" as $receipt
    | if $receipt == null then .
      else
        ([["DBGBVR<n>_EL1","A64.MRS","DBGBVR<m>_EL1",
            {"прочитано":[5],"отказЧтения":[6],"слова":["d5300583","d5300587","d5300687"]}],
         ["DBGBVR<n>_EL1","A64.MSRregister","DBGBVR<m>_EL1",
            {"записаноИВосстановлено":[5],"слова":["d5100583","d5100585"]}],
         ["DBGWVR<n>_EL1","A64.MRS","DBGWVR<m>_EL1",
            {"прочитано":[3],"отказЧтения":[4],"слова":["d53003c4","d53003c8","d53004c8"]}],
         ["DBGWVR<n>_EL1","A64.MSRregister","DBGWVR<m>_EL1",
            {"записаноИВосстановлено":[3],"слова":["d51003c4","d51003c6"]}]]+ (if ($receipt."слова" | length) == 10 then [] else
             [["DBGBCR<n>_EL1","A64.MRS","DBGBCR<m>_EL1",
                 {"прочитано":[5],"отказЧтения":[6],"слова":["d53005a3","d53005a7","d53006a7"]}],
              ["DBGBCR<n>_EL1","A64.MSRregister","DBGBCR<m>_EL1",
                 {"записаноИВосстановлено":[5],"слова":["d51005a3","d51005a5"]}],
              ["DBGWCR<n>_EL1","A64.MRS","DBGWCR<m>_EL1",
                 {"прочитано":[3],"отказЧтения":[4],"слова":["d53003e4","d53003e8","d53004e8"]}],
              ["DBGWCR<n>_EL1","A64.MSRregister","DBGWCR<m>_EL1",
                 {"записаноИВосстановлено":[3],"слова":["d51003e4","d51003e6"]}]]
             end)) as $records
        | INDEX($records[]; .[0:2] | @json) as $accesses
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-границы-отладки-el1","уровень":1,
               "точекОстанова":6,"точекНаблюдения":4,"классИсключения":0,
               "слова":([$records[][3]."слова"[]]|sort),"подменаОтклонена":true}
             or ($receipt."образSHA256" == $receipt."контрольSHA256")
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or (."наблюдаемыеРегистры".ID_AA64DFR0_EL1 |
                 type != "string" or length != 16 or .[10:11] != "3" or .[12:13] != "5")
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and ."именаКодировок" != [$entry[2]])
          then error("Неверная квитанция границ отладки на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then .
                  else . + {"проверкаГраницОтладки":(
                      ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256","классИсключения"})
                      + $entry[3])}
                  end)
          end
      end;

def compareDebugSlots:
    ."проверкаГраницыСлотовОтладкиEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["DBGBVR",5,"d5300584","d5100584","d5300683","d510069f"],
         ["DBGBCR",5,"d53005a4","d51005a4","d53006a3","d51006bf"],
         ["DBGWVR",3,"d53003c4","d51003c4","d53004c3","d51004df"],
         ["DBGWCR",3,"d53003e4","d51003e4","d53004e3","d51004ff"]] as $slots
        | INDEX($slots[] as $slot
                | [["A64.MRS",2,4],["A64.MSRregister",3,5]][]
                | {register:($slot[0]+"<n>_EL1"), encoding:($slot[0]+"<m>_EL1"),
                   operation:.[0], index:$slot[1], executed:$slot[.[1]], rejected:$slot[.[2]]};
                [.register,.operation] | @json) as $accesses
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-граница-слотов-отладки-el1","уровень":1,
               "уровеньОбработчика":1,"классИсключения":0,"BRPs":5,"WRPs":3,
               "словаИсполнения":[$slots[][2:4][]],"словаОтказа":[$slots[][4:6][]],
               "значенияСохранены":true,"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or (."наблюдаемыеРегистры".ID_AA64DFR0_EL1 |
                 type != "string" or length != 16 or .[10:11] != "3" or .[12:13] != "5")
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
             or any(."деталиСистемныхДоступов"[];
                    $accesses[[."регистр",."операция"] | @json] as $entry
                    | $entry != null and (."именаКодировок" != [$entry.encoding]
                        or (."правилаEL1ПоСлотуОтладки" != null and
                            ."правилаEL1ПоСлотуОтладки"[($entry.index+1)|tostring]."ветвь"
                              != {"тип":"AST.Function","имя":"Undefined"})))
          then error("Неверная квитанция границы слотов отладки на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция"] | @json] as $entry
                | if $entry == null then .
                  else . + {"проверкаГраницыСлотовОтладки":(
                      $receipt | {"сценарий","уровень","образSHA256","контрольSHA256","классИсключения",
                          "индексИсполнения":$entry.index,"индексОтказа":($entry.index+1),
                          "словоИсполнения":$entry.executed,"словоОтказа":$entry.rejected})}
                  end)
          end
      end;

def debugSlotKey: [.register,.operation] | @json;

def compareAllDebugSlots:
    ."проверкаВсехСлотовОтладкиEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [debugSlotWords(true)] as $available
        | [debugSlotWords(false)] as $rejected
        | INDEX($available | group_by(debugSlotKey)[]; .[0] | debugSlotKey) as $allowed
        | INDEX($rejected | group_by(debugSlotKey)[]; .[0] | debugSlotKey) as $denied
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-все-слоты-отладки-el1","уровень":1,
               "уровеньОбработчика":1,"классИсключения":0,"BRPs":5,"WRPs":3,
               "словаИсполнения":[$available[].word],"словаОтказа":[$rejected[].word],
               "значенияСохранены":true,"подменаОтклонена":true}
             or $receipt."образSHA256" == $receipt."контрольSHA256"
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or (."наблюдаемыеРегистры".ID_AA64DFR0_EL1 |
                 type != "string" or length != 16 or .[10:11] != "3" or .[12:13] != "5")
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция"] | @json | select($allowed[.] != null)]
                 | sort) != ($allowed | keys)
             or any(."деталиСистемныхДоступов"[];
                    ([."регистр",."операция"] | @json) as $key
                    | $allowed[$key] != null and
                      (."именаКодировок" != [$allowed[$key][0].encoding]
                       or (."правилаEL1ПоСлотуОтладки" as $rules
    | any($denied[$key][].index;
        $rules[tostring]."ветвь" != {"тип":"AST.Function","имя":"Undefined"}))))
          then error("Неверная квитанция всех слотов отладки на EL1")
          else ."деталиСистемныхДоступов" |= map(
              ([."регистр",."операция"] | @json) as $key
              | if $allowed[$key] == null then .
                else . + {"проверкаВсехСлотовОтладки":($receipt
                  | {"сценарий","уровень","образSHA256","контрольSHA256","классИсключения",
                     "исполнение":[$allowed[$key][]|{"индекс":.index,"слово":.word}],
                     "отказы":[$denied[$key][]|{"индекс":.index,"слово":.word}]})}
                end)
          end
      end;

def compareDebugEvent:

    ."проверкаСобытийОтладкиEL1VZ" as $receipt
    | if $receipt == null then .
      else
        [["MDSCR_EL1","A64.MRS","MDSCR_EL1",{"слова":["d5300240"]}],
         ["MDSCR_EL1","A64.MSRregister","MDSCR_EL1",{"слова":["d5100240"]}],
         ["DBGBVR<n>_EL1","A64.MSRregister","DBGBVR<m>_EL1",{"индекс":5,"слова":["d510058a"]}],
         ["DBGBCR<n>_EL1","A64.MSRregister","DBGBCR<m>_EL1",{"индекс":5,"слова":["d51005a0","d51005bf"]}],
         ["DBGWVR<n>_EL1","A64.MSRregister","DBGWVR<m>_EL1",{"индекс":3,"слова":["d51003ce"]}],
         ["DBGWCR<n>_EL1","A64.MSRregister","DBGWCR<m>_EL1",{"индекс":3,"слова":["d51003e0","d51003ff"]}],
         ["ESR_EL1","A64.MRS","ESR_EL1",{"слова":["d538520b"]}],
         ["FAR_EL1","A64.MRS","FAR_EL1",{"слова":["d538600d"]}]] as $records
        | INDEX($records[]; .[0:3] | @json) as $accesses
        | if ($receipt | del(."образSHA256",."контрольSHA256")) != {
               "сценарий":"--vz-события-отладки-el1","уровень":1,
               "индексОстанова":5,"индексНаблюдения":3,"классыИсключений":[49,53],
               "адресЗаписиСверён":true,"записьПовторена":true,
               "слова":([$records[][3]."слова"[]]|sort),"подменаОтклонена":true}
             or ($receipt."образSHA256" == $receipt."контрольSHA256")
             or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                    type != "string" or (test("^[0-9a-f]{64}$") | not))
             or (."наблюдаемыеРегистры".ID_AA64DFR0_EL1 |
                 type != "string" or length != 16 or .[10:11] != "3" or .[12:13] != "5")
             or ([."деталиСистемныхДоступов"[]
                   | [."регистр",."операция",."именаКодировок"[]] | @json | select($accesses[.] != null)]
                 | sort) != ($accesses | keys)
          or any(."деталиСистемныхДоступов"[]; ."регистр" == "MDSCR_EL1" and
             (."именаКодировок" == ["MDSCR_EL1"]) and (."операция" | IN("A64.MRS","A64.MSRregister")) and
             (."условиеНаличия" != true or ."правилаПоEL".EL1."ветвь" !=
               {"тип":"AST.Assignment","имя":null,"назначение":(if ."операция"=="A64.MRS" then "X" else "MDSCR_EL1" end)}))
          then error("Неверная квитанция событий отладки на EL1")
          else
            ."деталиСистемныхДоступов" |= map(
                $accesses[[."регистр",."операция",."именаКодировок"[0]] | @json] as $entry
                | if $entry == null then .
                  else . + {"проверкаСобытийОтладки":(
                      ($receipt | {"сценарий","уровень","образSHA256","контрольSHA256","классыИсключений","адресЗаписиСверён","записьПовторена"})
                      + $entry[3])}
                      | if ."регистр" == "MDSCR_EL1" then ."гостевоеИсполнение" //= ."проверкаСобытийОтладки" else . end
                  end)
          end
      end;

def attachAliasEncodingResources:
    INDEX(."деталиФорм"[] | select(."тип"=="Instruction.Instruction" and has("ресурсыИнструкции"));
          ."путь"|@json) as $encodings
    | ."деталиФорм" |= map(
        if ."тип"=="Instruction.InstructionAlias" and (has("ресурсыИнструкции")|not) then
          $encodings[(."путь"[0:-1]|@json)] as $base
          | if $base == null then .
            else . + {"ресурсыБазовойКодировки":{"путь":$base."путь"}}
            end
        else . end)
    | ."формы"."сРесурсамиБазовойКодировки" =
        ([."деталиФорм"[] | select(has("ресурсыБазовойКодировки"))]|length);

def verifyEqualAliasReadWords($catalog):
    ."деталиФорм" |= map(
        ."равныеПоляЧтенияПсевдонима" as $pair
        | if $pair == null then .
          else
            ([."квитанцииГостевогоИсполнения"[]? | ."слово"] | unique) as $words
            | if ($words|length)==0 then .
              else
                ."путь"[0:-1] as $base
                | [ $words[] as $word | ($catalog|decodeA64Word($base;$word)) as $encoding
                    | [$pair[] as $field | $encoding."поля"[$field]] as $registers
                    | if ($registers|length)!=2 or $registers[0]==null or $registers[0]!=$registers[1]
                      then error("Машинное слово псевдонима нарушает равенство полей чтения")
                      else {"слово":$word,"номерРегистраБиты":$registers[0]} end ] as $verified
                | . + {"сверкаРавныхПолейЧтения":$verified}
              end
          end);

def checkCompareSwapContention:
    ."проверкаКонкуренцииCASVZ" as $receipt
    | if $receipt == null then .
      elif ($receipt | del(."образSHA256", ."контрольSHA256")) != {
               "сценарий":"--vz-конкуренция-cas","vCPU":2,"уровень":1,"раундов":4096,
               "память":"Normal Write-Back Inner Shareable",
               "одноЯдроОтклонено":true,"подменаОтклонена":true,
               "слова":["c8e8fe6c","4868fe8c"],"победителейНаОперацию":1,
               "проверкаПарыПобедителя":true,"проверкаВозвратаПроигравшего":true}
           or $receipt."образSHA256" == $receipt."контрольSHA256"
           or any([$receipt."образSHA256", $receipt."контрольSHA256"][];
                  type != "string" or (test("^[0-9a-f]{64}$") | not))
      then error("Неверная квитанция конкуренции CAS на двух vCPU")
      else . end;

def checkLseMessage:
    ."проверкаОбменаLSEVZ" as $receipt
    | if $receipt == null then .
      elif ($receipt | del(."образSHA256", ."контрольSHA256")) != {
               "сценарий":"--vz-обмен-lse","vCPU":2,"уровень":1,"раундов":4096,
               "память":"Normal Write-Back Inner Shareable",
               "одноЯдроОтклонено":true,"подменаОтклонена":true,
               "слова":["f876829f","f8bf0297"],"публикация":"SWPL","наблюдение":"LDADDA"}
           or $receipt."образSHA256" == $receipt."контрольSHA256"
           or any([$receipt."образSHA256", $receipt."контрольSHA256"][];
                  type != "string" or (test("^[0-9a-f]{64}$") | not))
           or ([."деталиФорм"[] |
                select(."путь" == ["A64","ldst","memop","SWPL_64_memop"] and ."условиеПрофиля"==true) |
                ."ресурсыИнструкции"."эффектПамяти"."атомарныйОбмен".release] != [true])
           or ([."деталиФорм"[] |
                select(."путь" == ["A64","ldst","memop","LDADDA_64_memop"] and ."условиеПрофиля"==true) |
                ."ресурсыИнструкции"."эффектПамяти"."атомарноеСложение"."acquireПриRtНеZR"] != [true])
      then error("Неверная квитанция обмена LSE на двух vCPU")
      else . end;

def checkSemanticTrace($key; $variant; $words; $cases):
    if has($key) | not then .
    else
      .[$key] as $trace
      | ."источник" as $source
      | {"8a210000": ["BIC_64_log_shift", "00001", "00", "1"],
         "ca020000": ["EOR_64_log_shift", "00010", "10", "0"]} as $forms
      | if $trace."схема" != "fum.a64-vz-semantic-trace.1"
           or $trace."сценарий" != ("--vz-форма-из-семантики " + $variant)
           or $trace."слова" != $words
           or (($trace | has("кодировки")) and [$trace."кодировки"[]? | ."слово"] != $words)
           or any($trace."кодировки"[]?;
                  . as $encoding | $forms[$encoding."слово"] as [$form,$rm,$opc,$n]
                  | ."путь" != ["A64","dpreg","log_shift",$form] or ."источник" != $source
                    or ."поля" != {sf:"1",opc:$opc,op1:"0",Rd:"00000",Rn:"00000",Rm:$rm,shift:"00",N:$n,imm6:"000000"})
           or $trace."запоздалыйСнимокОтклонён" != true
           or $trace."образSHA256" == $trace."контрольSHA256"
           or any([$trace."графSHA256",$trace."образSHA256",$trace."контрольSHA256"][];
                  type != "string" or (test("^[0-9a-f]{64}$") | not))
           or [$trace."сверенныеСлучаи"[] | [."вход",."промежуточный",."итог"]
               + (if ($words | length) == 3 then [."второйПромежуточный"] else [] end)] != $cases
        then error("Неверная квитанция семантических переходов ARM64: " + $variant)
        else . end
    end;

def checkPageCache:
    if has("проверкаКэшаСтраницыFUMOSVZ") | not then .
    else
      ."проверкаКэшаСтраницыFUMOSVZ" as $receipt
      | if $receipt."схема" != "fum.a64-vz-page-cache.1"
           or $receipt."адресСтраницы" != "0x0000123456789000"
           or $receipt."адресРезультата" != 4120
           or any(($receipt."образSHA256", $receipt."случаи"[]."дискSHA256");
                  type != "string" or (test("^[0-9a-f]{64}$") | not))
           or [$receipt."случаи"[] | [."режим",."кодВыхода",."вычислений"]] !=
              [["hit",0,0],["absent",0,8],["wrong-key",0,8],["corrupt",0,8],["wrong-bytes",0,8],["false-hit",4,null],
               ["prepare",0,8],["cold",0,8],["publish",0,8],["cached",0,0],["reject",4,null]]
        then error("Неверная квитанция кэша страницы FUMOS")
        else . end
    end;

checkSemanticTrace("проверкаСемантическихПереходовVZ"; "--два-перехода"; ["8a210000","ca020000"];
    [[[0,0,0],0,0], [[6,10,9],4,13], [[-1,6,0],-7,-7],
     [[-7,-1,0],0,0], [[-1,0,0],-1,-1], [[65535,255,85],65280,65365]])
| checkSemanticTrace("проверкаТрёхСемантическихПереходовVZ"; "--три-перехода"; ["8a210000","ca020000","8a210000"];
    [[[0,0,0],0,0,0], [[6,10,9],4,5,13], [[-1,6,0],-7,-7,-7],
     [[-7,-1,0],0,0,0], [[-1,0,0],-1,-1,-1], [[65535,255,85],65280,65280,65365]])
| checkPageCache
| checkCompareSwapContention
| checkLseMessage
| ."деталиФорм" as $forms
| if ($forms | type) != "array" or ($forms | length) != ."формы"."всего"
     or ($forms | map(formKey) | unique | length) != ($forms | length)
     or any($forms[]; (has("условиеПрофиля") | not)
         or (."условиеПрофиля" | IN(true, false, null) | not)
         or (."свидетельства" | type) != "array" or (."свидетельстваОтказа" | type) != "array")
  then error("Состав отчёта форм ARM64 не совпадает с инвентарём")
  else guestWords as $guest
     | liveLevels($forms) as $live
     | checkInstructionAliases($forms)
     | INDEX(instructionAliases[]; .path | @json) as $aliases
     | attachBFCExecution
     | attachBitfieldAliasExecution
     | attachCHKFEATExecution
     | ."деталиФорм" |= map(
         (if ."тип" == "Instruction.Instruction" then $live[."путь" | @json]
          elif ."тип" == "Instruction.InstructionAlias" then instructionAliasExecution($aliases; $live)
          else null end) as $case
         | if ($case.wordRejections | length) == 0 then . else
             . + {"гостевойОтказ":$case.wordRejections[0],
                  "квитанцииГостевогоОтказа":$case.wordRejections}
           end
         | if ($case.wordExecutions | length) == 0 then . else
             . + {"гостевоеИсполнение": $case.wordExecutions[0],
                  "квитанцииГостевогоИсполнения": $case.wordExecutions}
           end
         )
     | attachWideMovesAndRor
     | attachRegisterShiftAliases
     | compareCurrentELRejection
     | compareDAIFRejection
     | compareUnprivilegedMemoryPermission
     | compareCounterRejections
     | compareCNTFRQWrite
     | compareActlrNmi
     | compareUnavailableLevelRejections($ARGS.named.aliasForms[0]; ."проверкаОтказовРегистровEL2НаEL1VZ";
         "--vz-отказы-регистров-el2-на-el1"; $ARGS.named.el2RegisterCases[0])
     | attachESRSharedRejections($ARGS.named.registerInventory[0])     | compareUnavailableLevelRejections($ARGS.named.aliasForms[0]; ."проверкаОтказовТрансляцииEL1VZ";
         "--vz-отказы-трансляции-el1"; $ARGS.named.atRejectionCases[0])
     | compareUnavailableLevelRejections($ARGS.named.aliasForms[0]; ."проверкаОтказовTLBIEL1VZ";
         "--vz-отказы-tlbi-el1"; $ARGS.named.tlbiRejectionCases[0])
     | compareUnavailableLevelRejections($ARGS.named.aliasForms[0]; ."проверкаОтказовБанковEL1VZ";
         "--vz-отказы-банков-el1"; $ARGS.named.bankedRejectionCases[0])
     | compareActlrEL1(."проверкаЧтенияActlrEL1EL0VZ"; "A64.MRS"; "d5381023";
         "--vz-чтение-actlr-el1-el0"; "MRS_RS_systemmove"; "X"; "сверкаЧтенияActlr")
     | compareActlrEL1(."проверкаЗаписиActlrEL1EL0VZ"; "A64.MSRregister"; "d5181023";
         "--vz-запись-actlr-el1-el0"; "MSR_SR_systemmove"; "ACTLR_EL1"; "сверкаЗаписиActlr")
     | compareSpEL0
     | compareTvalEnable
     | compareIcPublication
     | comparePageRemap
     | compareInitialGicSre
     | compareGicPriority
     | compareGicActivePriorities
     | compareGicOrder
     | compareGicWritableRegisters
     | compareGicGroup0Order
     | compareGicSgi
     | compareDebugBank
     | compareDebugSlots
     | compareAllDebugSlots
     | compareRunningDebugRejections
     | compareDebugChannel
     | compareDebugOSLock
     | compareDebugEvent
     | comparePhysicalTimerRejections
     | compareVirtualTimerRejections
     | compareFPRegisterAccesses
     | compareThreadRegisterAccesses
     | compareCacheRejections
     | compareRCTXRejections
     | compareCacheMaintenanceRejections
     | compareCachePoURejections
     | attachSystemAliasAccesses
     | attachAddressTranslationEL1($ARGS.named.aliasForms[0])
     | attachPstateImmediateAccesses
     | attachPstateImmediateEL0
     | compareTPIDRRORejection
     | pstateWordObservations as $pstate
     | if ($pstate | length) == 0 then . else
         ."деталиФорм" |= map(
           if ."тип" == "Instruction.Instruction" and ."путь" == ["A64","control","pstate","MSR_SI_pstate"]
           then ($pstate | map(select(has("уровень")))) as $success
             | ($pstate | map(select(has("уровеньОтказа")))) as $rejections
             | . + (if ($success | length) == 0 then {} else
                      {"гостевоеИсполнение":$success[0],"квитанцииГостевогоИсполнения":$success} end)
                 + (if ($rejections | length) == 0 then {} else {"квитанцииГостевогоОтказа":$rejections} end)
           else . end)
       end
     | ."деталиФорм" |= map(. + {"границаПодтверждения": formCoverage($guest; $live)})
     | ."границыПодтвержденияФорм" = (
          [."деталиФорм"[]."границаПодтверждения"]
          | group_by([."профиль", ."исполнение"])
          | map({"профиль": .[0]."профиль", "исполнение": .[0]."исполнение", "форм": length}))
     | (."проверкаCRC32VZ" // {}) as $crc32
     | if ($crc32 | has("остановкаPSCI")) then
          if $crc32."остановкаPSCI" != {"функция":"84000008","слово":"d4000002"}
             or $crc32."сценарий" != "--vz-crc32" or $crc32."уровень" != 1
             or $crc32."подменаОтклонена" != true
          then error("Неверная квитанция остановки PSCI")
          else ."деталиФорм" |= map(
              if ."путь" == ["A64","control","exception","HVC_EX_exception"]
              then . + {"остановкаPSCI": ($crc32."остановкаPSCI" + {
                    "уровень": $crc32."уровень", "образSHA256": $crc32."образSHA256",
                    "контрольSHA256": $crc32."контрольSHA256"})}
              else . end)
          end
       else . end
     | attachAliasEncodingResources
     | verifyEqualAliasReadWords($ARGS.named.aliasForms[0])
  end
