include "кодировка-a64";

[
    encodeA64Word(["A64","ldst","ldstexclr","LDAXR_LR64_ldstexclr"];
        {Rn:"00000",Rt:"00001"}),
    encodeA64Word(["A64","ldst","ldstexclr","STLXR_SR64_ldstexclr"];
        {Rs:"00010",Rn:"00000",Rt:"00001"})
] as $codes
| if ($ARGS.named | has("receipt")) then
    $ARGS.named.receipt as $docs
    | if ($docs | length) != 1 then error("Нужна одна квитанция атомарной пары ARM64")
      else $docs[0] end
    | if ."сценарий" != "--vz-атомики-ram" or ."кодировки" != $codes
         or ."словоОтказа" != $codes[0]."слово" or ."уровень" != 1
         or ."до" != 41 or ."после" != 42 or ."классИсключения" != 37
         or ."образSHA256" == ."контрольSHA256"
         or ([."образSHA256", ."контрольSHA256"] | any(.[]; type != "string" or (test("^[0-9a-f]{64}$") | not)))
      then error("Неверная квитанция атомарной пары ARM64") else . end
  else $codes end
