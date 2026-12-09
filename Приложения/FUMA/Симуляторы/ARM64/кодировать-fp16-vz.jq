include "кодировка-a64";

[
    encodeA64Word(["A64","simd_dp","asimdsame2","FDOT_asimdsame2_FP16FP32"];
        {Q:"1",Rm:"00010",Rn:"00001",Rd:"00000"}),
    encodeA64Word(["A64","simd_dp","asimdelem","FDOT_asimdelem_FP16FP32"];
        {Q:"1",L:"0",M:"0",Rm:"0010",H:"0",Rn:"00001",Rd:"00000"}),
    encodeA64Word(["A64","simd_dp","asimdsame2","FMMLA_asimd_FP16FP16"];
        {Rm:"00010",Rn:"00001",Rd:"00000"})
] as $codes
| if ($ARGS.named | has("receipts")) then
    $ARGS.named.receipts as $receipts
    | if ([$receipts[]."слово"] | sort) != ([$codes[]."слово"] | sort)
         or ([$receipts[]."faddSHA256"] | unique | length) != 1
      then error("Неполный набор квитанций отказа FP16 Apple VM") else . end
    | ($ARGS.named.level // 0) as $level
    | if ($level | IN(0, 1) | not) then error("Неизвестный уровень квитанции FP16") else . end
    | INDEX($codes[]; ."слово") as $byWord
    | [$receipts[] |
        if ."сценарий" != (if $level == 1 then "--vz-fp16-отказы-el1" else "--vz-fp16-отказы" end)
           or (if $level == 1 then
                 has("уровеньИсполнения") or ."уровеньОтказа" != 1
                   or ."уровеньОбработчика" != 1 or ."классИсключения" != 0
               elif has("уровеньИсполнения") then
                 ."уровеньИсполнения" != 0 or has("уровеньОтказа") or has("классИсключения")
               else ."уровеньОтказа" != 0 or ."классИсключения" != 0 end)
           or ([."образSHA256", ."контрольSHA256", ."faddSHA256"]
               | (unique | length) != 3 or any(.[]; type != "string" or (test("^[0-9a-f]{64}$") | not)))
        then error("Неверная квитанция отказа FP16 Apple VM")
        else . + {"кодировка":$byWord[."слово"]} end]
  else $codes end
