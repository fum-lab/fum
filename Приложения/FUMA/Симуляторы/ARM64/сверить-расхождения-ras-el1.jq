include "кодировка-a64" {search:"./"};
def key: [."регистр",."операция"] | @json;
def direct: ."именаКодировок" == [."регистр"] and ."условиеНаличия" == true;
if ($actual|length) == 0 then .
else
  $actual[0] as $receipt
  | $cases[0] as $checks
  | INDEX($checks[]; key) as $mapping
  | { "тип":"AST.Assignment","имя":null } as $assignment
  | if ($actual|length) != 1
       or ($receipt|del(."образSHA256",."контрольSHA256",."кодировки")) !=
          {"сценарий":"--vz-расхождения-ras-el1","уровеньОтказа":1,"уровеньОбработчика":1,
           "классИсключения":0,"слова":($checks|map(."слово")),"подменаОтклонена":true}
       or $receipt."кодировки" != [$checks[] as $case | $catalog[0] |
           decodeA64Word(["A64","control","systemmove",
              (if $case."операция"=="A64.MRS" then "MRS_RS_systemmove" else "MSR_SR_systemmove" end)]; $case."слово")]
       or $receipt."образSHA256" == $receipt."контрольSHA256"
       or any([$receipt."образSHA256",$receipt."контрольSHA256"][]; type != "string" or (test("^[0-9a-f]{64}$")|not))
       or ([."деталиСистемныхДоступов"[]|select(direct and $mapping[key]!=null)|key]|sort) != ($mapping|keys)
       or any(."деталиСистемныхДоступов"[]; direct and $mapping[key]!=null and
            (."правилаПоEL".EL1."ветвь" != ($assignment +
              {"назначение":(if ."операция"=="A64.MRS" then "X" else "ERRSELR_EL1" end)})))
    then error("Неверная квитанция расхождений RAS на EL1")
    else ."деталиСистемныхДоступов" |= map(
      $mapping[key] as $case
      | if direct and $case != null then
          ."расхождениеГостевогоДоступа" = {
            "ожиданиеAARCHMRS":."правилаПоEL".EL1."ветвь",
            "наблюдениеVZ":($receipt | {"сценарий","уровеньОтказа","уровеньОбработчика","классИсключения",
              "образSHA256","контрольSHA256","подменаОтклонена","слова":[$case."слово"]})}
        else . end)
    | ."проверкаРасхожденийRASEL1VZ" = $receipt
    end
end
