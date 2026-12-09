def directDC($name):
  .["регистр"] == ("DC " + $name) and .["операция"] == "A64.DC"
  and .["именаКодировок"] == [$name] and .["условиеНаличия"] == true
  and .["гостевоеИсполнение"] == null
  and .["правилаПоEL"].EL1."ветвь" == {"тип":"AST.Function","имя":"AArch64_DC"};

if ($actual|length)==0 then .
else
  [
    ["CVAC","d50b7a33"], ["CIVAC","d50b7e33"], ["IVAC","d5087633"],
    ["CVAP","d50b7c33"], ["CVADP","d50b7d33"],
    ["CSW","d5087a54"], ["CISW","d5087e54"], ["ISW","d5087654"]
  ] as $cases
  | [$cases[][1]] as $words
  | $actual[0] as $receipt
  | .["деталиСистемныхДоступов"] as $access
  | if ($actual|length)!=1 or $receipt["сценарий"]!="--vz-обслуживание-кэша-el1"
       or $receipt["уровень"]!=1 or $receipt["значение"]!=11
       or $receipt["подменаОтклонена"]!=true or $receipt["слова"]!=$words
       or [$receipt["кодировки"][]["слово"]]!=$words
       or any($receipt["кодировки"][]; .["путь"]!=["A64","control","systeminstrs","SYS_CR_systeminstrs"])
       or $receipt["образSHA256"]==$receipt["контрольSHA256"]
       or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];
          type!="string" or (test("^[0-9a-f]{64}$")|not))
       or any($cases[]; .[0] as $name | ([$access[] | select(directDC($name))] | length)!=1)
    then error("Неверная квитанция обслуживания кэша EL1")
    else
      INDEX($cases[]; "DC "+.[0]) as $byRegister
      | .["деталиСистемныхДоступов"] |= map(
          $byRegister[.["регистр"]] as $entry
          | if $entry!=null and directDC($entry[0])
            then .["гостевоеИсполнение"]={
              "сценарий":$receipt["сценарий"],"уровень":1,"слово":$entry[1],
              "значение":11,"образSHA256":$receipt["образSHA256"],
              "контрольSHA256":$receipt["контрольSHA256"]}
            else . end)
      | .["сверкаОбслуживанияКэшаEL1"]=$receipt
    end
end
