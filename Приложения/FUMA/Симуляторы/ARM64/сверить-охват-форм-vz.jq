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
def liveLevels($forms):
    ."источник" as $source
    | INDEX($forms[] | select(."тип" == "Instruction.Instruction"); ."путь" | @json) as $catalog
    | [
        (."проверкаCRC32VZ" | select(. != null)
         | {receipt: ., success: ."уровень", failure: null}),
        (."проверкаАтомиковVZ" | select(. != null) | . as $atomics
         | ."кодировки"[] | {receipt: {"кодировка": ., "слово": ."слово"},
                            success: $atomics."уровень",
                            failure: (if ."слово" == $atomics."словоОтказа"
                                      then $atomics."уровень" else null end)}),
        (."проверкаBFMVZ" | select(. != null) | ."уровень" as $level
         | ."кодировки"[] | {receipt: {"кодировка": ., "слово": ."слово"},
                            success: $level, failure: null}),
        (."проверкаFP16VZ"[]? | {receipt: ., success: ."уровеньИсполнения", failure: ."уровеньОтказа"}),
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
          else . + {key: $key} | del(.receipt) end)
    | group_by(.key)
    | map({key: .[0].key, value: {
        success: [.[].success | numbers],
        failure: [.[].failure | numbers]}})
    | from_entries;

def profileStatus:
    if ."условиеПрофиля" == true then "условие-подтверждено"
    elif ."условиеПрофиля" == false then "условие-исключено"
    elif has("областьОперандов") then "условие-зависит-от-операндов"
    else "условие-не-определено"
    end;

def formCoverage($guest; $live):
    (if ."тип" == "Instruction.Instruction" then $live[."путь" | @json] else null end) as $levels
    | [."машинныеСловаГрафов"[]?
        | select(."кодировкаСверена" == true)
        | wordKey(."граф"; ."слово") as $key
        | select($guest | has($key))
        | $guest[$key]] as $executed
    | ([$levels.failure[]?, (."свидетельстваОтказа"[]."уровень" | numbers)] | unique) as $failures
    | {
        "профиль": profileStatus,
        "исполнение": (
            if ($executed | length) > 0 then "слово-сверено-в-графе-гостя"
            elif ((."свидетельства" | length) > 0 or ($levels.success | length) > 0) then "адресное-свидетельство"
            elif ($failures | length) > 0 then "подтверждён-только-отказ"
            elif (."машинныеСловаГрафов" // [] | length) > 0 then "слово-получено-при-трансляции"
            else "нет-свидетельства-исполнения"
            end),
        "уровниИсполнения": ([$executed[][], $levels.success[]?, (."свидетельства"[]."уровень" | numbers)] | unique),
        "уровниОтказа": $failures
      };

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

def compareCounterRejections:
    ."проверкаСчётчиковVZ" as $receipt
    | if $receipt == null then .
      elif $receipt."сценарий" != "--vz-счётчики-el0"
           or $receipt."уровеньОтказа" != 0 or $receipt."уровеньОбработчика" != 1
           or $receipt."классИсключения" != 24 or $receipt."подменаОтклонена" != true
           or $receipt."слова" != ["d53be003","d53be023","d53be043"]
           or ."наблюдаемыеРегистры".ID_AA64PFR0_EL1[-3:-2] != "0"
           or ."наблюдаемыеУправляющиеПоля".CNTKCTL_EL1.EL0PCTEN != "0"
           or ."наблюдаемыеУправляющиеПоля".CNTKCTL_EL1.EL0VCTEN != "0"
      then error("Неверная квитанция чтения счётчиков на EL0")
      else
        ["CNTFRQ_EL0","CNTPCT_EL0","CNTVCT_EL0"] as $names
        | ([."деталиСистемныхДоступов"[]
            | select(."регистр" as $name | ($names | index($name)) != null)
            | select(."операция" == "A64.MRS" and ."направление" == "чтение")
            | {"регистр": ."регистр", "правило": ."правилаПоEL".EL0."ветвь"}]
          | sort_by(."регистр")) as $accesses
        | if [$accesses[]."регистр"] != $names or any($accesses[];
                 ."правило" != {"тип":"AST.Function","имя":"AArch64_SystemAccessTraptoEL1orEL2"})
          then error("Правила чтения счётчиков на EL0 расходятся с гостевыми исключениями")
          else . + {"сверкаОтказовСчётчиков":{"доступы":$accesses,"результат":"согласуется"}}
            | ."деталиСистемныхДоступов" |= map(
                if ."операция" == "A64.MRS" and ."направление" == "чтение" then
                    ."регистр" as $name
                    | ($names | index($name)) as $i
                    | if $i == null then .
                      else . + {"гостевойОтказ": guestRejection($receipt; $receipt."слова"[$i])}
                      end
                else . end)
          end
      end;

def accessCoverageByLevel:
    [.[] | ."правилаПоEL" | to_entries[] | .key as $level | .value
        | {"уровень":$level,
           "наличиеУровня":."наличиеУровня",
           "результат": (if ."ветвь" != null then "ветвь-определена"
                        else ."причина" // "причина-не-определена" end)}]
    | group_by(."уровень")
    | map({key:.[0]."уровень", value: { "всего":length,
        "группы": (group_by([."наличиеУровня", ."результат"])
            | map(.[0] + {"позиций":length} | del(."уровень")))}})
    | from_entries;

def metadataCoverage:
    {
        "формы": (."деталиФорм" | {
            "всего": length,
            "сРесурсамиБэкенда": (map(select(has("ресурсыИнструкции"))) | length),
            "сЭффектомВСвидетельстве": (map(select(any(."свидетельства"[];
                (."эффект" | type) == "string"))) | length),
            "сНаблюдаемымУровнем": (map(select(."границаПодтверждения"
                | any([."уровниИсполнения", ."уровниОтказа"][]; length > 0))) | length)
        }),
        "системныеДоступы": (."деталиСистемныхДоступов" | {
            "всего": length,
            "сНаправлениемРегистровогоДоступа": (map(select(."направление" != null)) | length),
            "сРезультатомПравилНаПрофиле": (map(select(."результатПравилДоступа" != null)) | length),
            "соСвидетельством": (map(select(."свидетельства" | length > 0)) | length),
            "сГостевымОтказом": (map(select(has("гостевойОтказ"))) | length),
            "поУровням": accessCoverageByLevel
        })
    };

."деталиФорм" as $forms
| if ($forms | type) != "array" or ($forms | length) != ."формы"."всего"
     or ($forms | map(formKey) | unique | length) != ($forms | length)
     or any($forms[]; (has("условиеПрофиля") | not)
         or (."условиеПрофиля" | IN(true, false, null) | not)
         or (."свидетельства" | type) != "array" or (."свидетельстваОтказа" | type) != "array")
  then error("Состав отчёта форм ARM64 не совпадает с инвентарём")
  else guestWords as $guest
     | liveLevels($forms) as $live
     | ."деталиФорм" |= map(. + {"границаПодтверждения": formCoverage($guest; $live)})
     | ."границыПодтвержденияФорм" = (
          [."деталиФорм"[]."границаПодтверждения"]
          | group_by([."профиль", ."исполнение"])
          | map({"профиль": .[0]."профиль", "исполнение": .[0]."исполнение", "форм": length}))
     | compareCurrentELRejection
     | compareDAIFRejection
     | compareCounterRejections
     | ."метаданныеПривязок" = metadataCoverage
  end
