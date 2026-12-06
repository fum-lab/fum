include "кодировка-a64";

def expectedChecks:
    ["--vz-привилегии"] + (if $ARGS.named.sve == "подтверждена" then ["--vz-sve-недоступен"] else [] end);
def validReceipt:
    ."уровеньЧтенияCurrentEL" == 1 and ."уровеньОтказа" == 0
    and ."прямаяКодировка" == true
    and ."классИсключения" == 0 and ."подменаОтклонена" == true
    and ."образSHA256" != ."контрольSHA256"
    and ([."образSHA256", ."контрольSHA256"] | all(.[]; type == "string" and test("^[0-9a-f]{64}$")));
def probeCode($scenario):
    if $scenario == "--vz-привилегии" then
        encodeA64Word(["A64","control","systemmove","MRS_RS_systemmove"];
            {op0:"110",L:"1",o0:"1",op1:"000",CRn:"0100",CRm:"0010",op2:"010",Rt:"01011"})
    elif $scenario == "--vz-sve-недоступен" then
        encodeA64Word(["A64","sve","sve_pred_gen_d","sve_int_ptrue","ptrue_p_s_"];
            {size:"00",S:"0",op1:"100",pattern:"11111",op4:"0",Pd:"0000"})
    else error("Неизвестная проба привилегий Apple VM")
    end;

def verifyChecks($checks):
    . as $catalog
    | if ($checks | map(."сценарий")) != expectedChecks or any($checks[]; validReceipt | not)
      then error("Неверные квитанции проверки привилегий Apple VM")
      else $checks[]
        | ."сценарий" as $scenario
        | ($catalog | probeCode($scenario)) as $code
        | if $code."слово" == ."слово" then . + {"кодировка":$code}
          else error("Машинное слово гостя отличается от кодировки пробы") end
      end;

if $ARGS.named.scenario then probeCode($ARGS.named.scenario) | ."слово"
else verifyChecks($ARGS.named.checks // [])
end
