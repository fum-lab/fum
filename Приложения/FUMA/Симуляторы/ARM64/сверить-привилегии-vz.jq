include "кодировка-a64";

def expectedChecks:
    ["--vz-привилегии"] + (if $sve == "подтверждена" then ["--vz-sve-недоступен"] else [] end);
def validReceipt:
    ."уровеньЧтенияCurrentEL" == 1 and ."уровеньОтказа" == 0
    and ."классИсключения" == 0 and ."подменаОтклонена" == true
    and ."образSHA256" != ."контрольSHA256"
    and ([."образSHA256", ."контрольSHA256"] | all(.[]; type == "string" and test("^[0-9a-f]{64}$")));
def verifiedCode($catalog):
    ."слово" as $word
    | if ."сценарий" == "--vz-привилегии" then
        $catalog | decodeA64Word(["A64","control","systemmove","MRS_RS_systemmove"]; $word)
        | if ."поля" == {op0:"110",L:"1",o0:"1",op1:"000",CRn:"0100",CRm:"0010",op2:"010",Rt:"01011"}
          then . else error("Проба MRS не соответствует чтению CurrentEL в X11") end
      else
        $catalog | decodeA64Word(["A64","sve","sve_pred_gen_d","sve_int_ptrue","ptrue_p_s_"]; $word)
        | if ."поля" == {size:"00",S:"0",op1:"100",pattern:"11111",op4:"0",Pd:"0000"}
          then . else error("Проба PTRUE не соответствует P0.B и шаблону ALL") end
      end;

. as $catalog
| if ($checks | map(."сценарий")) != expectedChecks or any($checks[]; validReceipt | not)
  then error("Неверные квитанции проверки привилегий Apple VM")
  else $checks[] | . + {"кодировка": verifiedCode($catalog)}
  end
