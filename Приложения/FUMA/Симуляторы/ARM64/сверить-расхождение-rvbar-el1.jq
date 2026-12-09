def directRead:
  .["регистр"]=="RVBAR_EL1" and .["операция"]=="A64.MRS" and .["именаКодировок"]==["RVBAR_EL1"];

if ($actual|length)==0 then .
else
  [.["деталиСистемныхДоступов"][] | select(directRead)] as $rows
  | $actual[0] as $receipt
  | {"тип":"AST.Assignment","имя":null,"назначение":"X"} as $expected
  | if ($actual|length)!=1 or ($rows|length)!=1 or $rows[0]["условиеНаличия"]!=true
      or $rows[0]["правилаПоEL"].EL1."ветвь"!=$expected
      or $receipt["сценарий"]!="--vz-расхождение-rvbar-el1"
      or $receipt["уровеньОтказа"]!=1 or $receipt["уровеньОбработчика"]!=1
      or $receipt["классИсключения"]!=0 or $receipt["слова"]!=["d538c02b"]
      or $receipt["подменаОтклонена"]!=true
      or $receipt["образSHA256"]==$receipt["контрольSHA256"]
      or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];
             type!="string" or (test("^[0-9a-f]{64}$")|not))
    then error("Неверная квитанция расхождения RVBAR_EL1")
    else .["деталиСистемныхДоступов"] |= map(
      if directRead then .["расхождениеГостевогоДоступа"]={"ожиданиеAARCHMRS":$expected,"наблюдениеVZ":$receipt}
      else . end)
    end
end
