def hasConditionalAccessRule($level):
    (if $level == "EL0" then
        ([."правилаEL0ПриTIDCP"[]?, ."правилоEL0ПриПерехватеPoU", ."правилаВнеРежимаОтладки".EL0])
     elif $level == "EL1" then
        ([."правилаEL1ПриSRE"[]?, ."правилаEL1ПриOSLK"[]?, ."правилаEL1ПриSPSel"[]?,
           ."правилаEL1ПриEnable"[]?, ."правилаВнеРежимаОтладки".EL1])
     else [] end)
    | any(.[]; ."ветвь" != null or (."тип" != null and ."причина" == null));

def accessCoverageByLevel:
    [.[] as $access | $access."правилаПоEL" | to_entries[]
        | .key as $level | .value
        | ("EL" + ($access."гостевоеИсполнение"."уровень" | tostring)) as $success
        | (($access."гостевойОтказ"."уровниОтказа" // [$access."гостевойОтказ"."уровеньОтказа"])
           | map(select(type == "number") | "EL" + tostring)) as $rejections
        | {"уровень":$level,
           "наличиеУровня":."наличиеУровня",
           "условнаяВетвь":($access | hasConditionalAccessRule($level)),
           "перехват":(."перехват" != null),
           "гостевоеИсполнение":($success == $level or ($level == "EL0" and $access."гостевоеИсполнениеEL0" != null)),
           "гостевойОтказ":(($rejections | index($level)) != null or ($level=="EL0" and $access."гостевойОтказEL0"!=null)),
           "ветвьПослеНастройкиGIC":($level == "EL1" and $access."ветвьПослеНастройкиGIC" != null),
           "результат": (if ."ветвь" != null then "ветвь-определена"
                        else ."причина" // "причина-не-определена" end)}]
    | group_by(."уровень")
    | map({key:.[0]."уровень", value: { "всего":length,
        "сГостевымИсполнением": (map(select(."гостевоеИсполнение")) | length),
        "сГостевымОтказом": (map(select(."гостевойОтказ")) | length),
        "сУсловнойВетвью": (map(select(."условнаяВетвь")) | length),
        "сРасчётнымПерехватом": (map(select(."перехват")) | length),
        "сВетвьюПослеНастройкиGIC": (map(select(."ветвьПослеНастройкиGIC")) | length),
        "группы": (group_by([."наличиеУровня", ."результат"])
            | map(length as $count | .[0] | {"наличиеУровня","результат","позиций":$count}))}})
    | from_entries;

def metadataCoverage:
    {
        "формы": (."деталиФорм" | {
            "всего": length,
            "сРесурсамиИнструкции": (map(select(has("ресурсыИнструкции"))) | length),
            "сРесурсамиБэкенда": (map(select(has("ресурсыИнструкции") and (."машинныеСловаГрафов" | length) > 0)) | length),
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
            "сГостевымОтказом": (map(select(has("гостевойОтказ") or has("гостевойОтказEL0"))) | length),
            "сГостевымИсполнением": (map(select(has("гостевоеИсполнение") or has("гостевоеИсполнениеEL0"))) | length),
            "поУровням": accessCoverageByLevel
        })
    };

."метаданныеПривязок" = metadataCoverage
