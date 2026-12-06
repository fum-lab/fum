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
        ($machine[$receipt."граф"]."слова") as $words
        | if ($receipt."образSHA256" | type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ($words | type != "array" or length == 0)
             or $receipt."слова" != $words
          then error("Слова образа Apple VM не соответствуют трансляции графа " + $receipt."граф")
          else . end)
    | . + {"исполнениеГрафовVZ": $receipts}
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
