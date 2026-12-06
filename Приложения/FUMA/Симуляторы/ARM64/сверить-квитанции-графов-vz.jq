if ($receipts | length) == 0 then .
else
    INDEX($graphs[0]."прогоны"[]; ."граф") as $runs
    | if ([$receipts[]."граф"] | unique) != ($runs | keys)
         or ($receipts | length) != ($receipts | unique_by([."граф", ."сценарий"]) | length)
         or any($receipts[];
             . as $receipt | $runs[$receipt."граф"] as $run
             | $receipt.sha256 != ($run.sha256 | {"граф": ."граф", "arm64": .arm64})
               or ($receipt."входов" | type != "number" or . < 1 or floor != .))
      then error("Квитанции Apple VM не соответствуют графам и трансляции инвентаря")
      else . + {"исполнениеГрафовVZ": $receipts}
      end
end
