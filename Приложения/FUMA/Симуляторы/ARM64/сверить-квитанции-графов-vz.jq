def int64Text:
    type == "string" and test("^(0|-?[1-9][0-9]{0,18})$")
    and (if startswith("-") then ltrimstr("-") | length < 19 or . <= "9223372036854775808"
         else length < 19 or . <= "9223372036854775807" end);
def validSector64:
    (."аргументы" | type == "array" and length == 3 and all(.[]; int64Text))
    and (."значение" | int64Text)
    and (if all(."аргументы"[]; ltrimstr("-") | length < 7 or (length == 7 and . <= "1000000"))
         then (."аргументы"|map(tonumber)) as [$a,$b,$c]
              | ."признакУспеха" == 1 and ."значение" == (($a*$c+$b)|tostring)
         else ."признакУспеха" == 0 and ."значение" == "0" end)
    and all([."входSHA256", ."дискSHA256"][]; type == "string" and test("^[0-9a-f]{64}$"))
    and ."входSHA256" != ."дискSHA256";
if ($receipts | length) == 0 then .
else
    INDEX($graphs[0]."прогоны"[]; ."граф") as $runs
    | INDEX($graphs[0]."машинныйКод"."графы"[]; ."граф") as $machine
    | if ([$receipts[]."граф"] | unique) != ($runs | keys)
         or ($receipts | length) != ($receipts | unique_by([."граф", ."сценарий"]) | length)
         or any($receipts[];
             . as $receipt | $runs[$receipt."граф"] as $run
             | $receipt.sha256 != ($run.sha256 | {"граф": ."граф", "arm64": .arm64})
               or ($receipt."входов" | type != "number" or . < 1 or floor != .))
      then error("Квитанции Apple VM не соответствуют графам и трансляции инвентаря")
      else .
      end
    | reduce $receipts[] as $receipt (.;
        $machine[$receipt."граф"] as $graph
        | $graph."слова" as $words
        | if ($receipt."образSHA256" | type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ($words | type != "array" or length == 0)
             or $receipt."слова" != $words
          then error("Слова образа Apple VM не соответствуют трансляции графа " + $receipt."граф")
          elif $graph."смещениеВСтранице" != null and $receipt."смещениеВСтранице" != $graph."смещениеВСтранице"
          then error("Размещение образа Apple VM не соответствует проверенному графу " + $receipt."граф")
          else . end)
    | . + {"исполнениеГрафовVZ": $receipts}
end
| [$receipts[] | select(has("virtioBlock") or (."сценарий" | startswith("--vz-запись:")))] as $block
| if ($ARGS.named.requireBlock == true and ($block | length) == 0)
     or any($block[]; ."граф" != "перестановка" or ."входов" != 1
            or (.virtioBlock."дискSHA256" | type != "string" or (test("^[0-9a-f]{64}$") | not)))
  then error("Неверная квитанция VirtIO Block")
  elif any($block | group_by(.virtioBlock."дискSHA256")[];
       sort_by(.virtioBlock."секторВхода") as $pair
       | $pair[0].virtioBlock as $write | $pair[1].virtioBlock as $read
       | ("--vz-запись:" + ($write."операнд" | tostring) + ":") as $prefix
       | ($pair | length) != 2 or $write."секторВхода" != 0 or $write."секторРезультата" != 1
         or $read."секторВхода" != 1 or ($read | has("секторРезультата"))
         or $write."результат" != $read."операнд"
         or any([$write."операнд", $write."результат", $read."результат"][];
                type != "number" or floor != . or . < 0 or . > 255)
         or $write."операнд" > 9
         or $pair[0]."сценарий" != ($prefix + "запись")
         or $pair[1]."сценарий" != ($prefix + "чтение"))
  then error("Повторное открытие VirtIO Block не соответствует записи") else . end
| [$receipts[] | select(has("virtioBlock64") or ."сценарий" == "--vz-запись64")] as $block64
| if ($block64 | length) == 0 and $ARGS.named.requireBlock != true then .
  elif ($block64 | length == 1) and ($block64[0] |
         ."сценарий" == "--vz-запись64" and ."граф" == "перестановка" and ."подменаОтклонена" == true
         and ."уровеньВычисления" == 0 and ."уровеньVirtIO" == 1 and ."контрольВозвратаSVC" == true
         and (."образSHA256" as $image | ."границаПамятиEL0" |
             .["страницКода"] == 1 and ."байтовСтраницы" == 4096 and ."данныхЧерезПамять" == false
             and ([."контрольЧтенияСектора", ."контрольЗаписиКода", ."контрольИсполненияИзRAM"] as $controls
                  | ($controls | map([."классИсключения", ."кодОтказа"])) == [[36,13],[36,15],[32,13]]
                    and all($controls[]; ."дискСохранён" == true
                         and (."образSHA256" | type == "string" and test("^[0-9a-f]{64}$")))
                    and ([$image, $controls[]."образSHA256"] | unique | length) == 4))
         and (."входов" as $count | .virtioBlock64 |
              type == "array" and length == $count and length == (unique_by(."входSHA256") | length)
              and all(.[]; validSector64)
              and any(.[]; ."признакУспеха" == 0) and any(.[]; ."признакУспеха" == 1)))
  then . else error("Неверная квитанция VirtIO Block Int64") end
| (if ($ARGS.named | has("graphSuite")) and ($receipts | length > 0) then
      [$ARGS.named.graphSuite[0][] | select(has("режим")) | [."граф", ."режим"]] | sort
    else null end) as $expectedEL0
| if $expectedEL0 == null then .
  else [$receipts[] | select(has("уровни") or has("контрольSVC"))] as $atEL0
    | if ([$atEL0[] | [."граф", ."сценарий"]] | sort) != $expectedEL0
         or any($atEL0[]; ."уровни" != [1,0] or ."подменаОтклонена" != true
                          or ."контрольSVC" != (."граф" == "программа"))
      then error("Квитанции EL0 не соответствуют табличным графам FUMA")
      else ($atEL0 + $block64) as $executed
      | . + {"исполнениеEL0":{
        "графов":($executed | unique_by(."граф") | length),
        "входов":([$executed[]."входов"] | add),
        "табличныхГрафов":($atEL0 | length),
        "блочныхВходов":([$block64[]."входов"] | add // 0),
        "словВОбразах":([$executed[]."слова"[]] | unique | length),
        "формВОбразах":([$executed[]."граф"] as $names |
           [."деталиФорм"[]? | select(any(."машинныеСловаГрафов"[]?;
               ."граф" as $name | ($names | index($name)) != null))] | length)
      }}
      end
  end
| ($ARGS.named.sveCheck // "не-запрошена") as $sveCheck
| if $sveCheck == "не-запрошена" then .
  elif $sveCheck == "неприменима" then . + {"проверкаОтказаSVE": {"статус": $sveCheck}}
  elif $sveCheck == "подтверждена" then
    [."деталиФорм"[]? | select(."условиеПрофиля" == false)
      | ."свидетельстваОтказа"[]? | select(."сценарий" == "--vz-sve-недоступен"
         and ."слово" == "2518e3e0" and ."уровень" == 0 and ."классИсключения" == 0)] as $witnesses
    | if ($witnesses | length) != 1 then error("Свежая проверка SVE не соответствует инвентарю")
      else . + {"проверкаОтказаSVE": {"статус": $sveCheck, "свидетельство": $witnesses[0]}} end
  else error("Неизвестный статус проверки SVE") end
