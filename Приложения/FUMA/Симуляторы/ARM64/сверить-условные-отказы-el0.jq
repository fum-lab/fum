def key: [."регистр", ."операция"];
def sha256: type == "string" and test("^[0-9a-f]{64}$");
def profiles:
  {"отказы-dlr-dspsr-el0": {"Halted":false},
   "перехваты-tdcc-el0": {"Halted":false,"TDCC":1},
   "отказы-активных-приоритетов-el0": {"SRE":1,"битовПриоритета":5},
   "отказы-слотов-отладки-el0": {"слотовОстанова":6,"слотовНаблюдения":4}};

if $actual==[] then .
else $cases[0] as $fixtures
| $actual[0] as $receipts
| profiles as $profiles
| if ($fixtures|keys)!=($profiles|keys) or ($receipts|keys)!=($profiles|keys)
  then error("Неполный набор условных проб EL0") else . end
| [$fixtures | to_entries[] | .key as $scenario
   | $receipts[$scenario] as $receipt
   | (if $scenario=="перехваты-tdcc-el0" then 24 else 0 end) as $ec
   | if ($receipt | [."уровеньОтказа", ."уровеньОбработчика", ."классИсключения", ."подменаОтклонена"]) != [0,1,$ec,true]
      or $receipt."слова" != (.value | map(."слово"))
      or ($receipt."образSHA256" | sha256 | not)
      or ($receipt."контрольSHA256" | sha256 | not)
      or $receipt."контрольSHA256" == $receipt."образSHA256"
     then error("Неверная квитанция условной пробы EL0: " + $scenario) else . end
   | .value | group_by(key)[]
   | {key:(.[0]|key), evidence:{"сценарий":("--vz-"+$scenario),"условия":$profiles[$scenario],
       "случаи":map(del(."регистр", ."операция")),"классИсключения":$ec,"уровеньОбработчика":1,
       "образSHA256":$receipt."образSHA256"}}] as $evidence
| if ($evidence|length)!=21 or ($evidence|map(.key)|unique|length)!=21
  then error("Условные пробы должны покрывать 21 уникальную позицию EL0") else . end
| ."деталиСистемныхДоступов" |= map(
    key as $key | [$evidence[]|select(.key==$key)|.evidence] as $matches
    | if $matches==[] then .
      elif (."правилаПоEL".EL0."причина")!="неизвестный-предикат" or has("подтверждениеНаПрофилеEL0")
      then error("Изменился контракт позиции EL0: " + ($key|@json))
      else ."подтверждениеНаПрофилеEL0"=$matches[0] end)
| if ([."деталиСистемныхДоступов"[]|select(has("подтверждениеНаПрофилеEL0"))]|length)!=21
  then error("Квитанции не сопоставились с 21 позицией реестра") else . end
| ."проверкаУсловныхОтказовEL0VZ"=$receipts
end
