def directWrite($register):
  .["регистр"] == $register and .["операция"] == "A64.MSRregister"
  and .["именаКодировок"] == [$register]
  and .["условиеНаличия"] == true and .["гостевоеИсполнение"] == null
  and .["правилаПоEL"].EL1."ветвь" ==
      {"тип":"AST.Assignment","имя":null,"назначение":$register};

if ($actual|length)==0 then . else
[
  ["TPIDR_EL1", "d518d083", "d518d082"],
  ["CONTEXTIDR_EL1", "d518d023", "d518d022"],
  ["CSSELR_EL1", "d51a0003", "d51a0002"],
  ["ELR_EL1", "d5184023", "d5184022"],
  ["FAR_EL1", "d5186003", "d5186002"],
  ["SPSR_EL1", "d5184003", "d5184002"],
  ["CNTKCTL_EL1", "d518e103", "d518e102"]
] as $cases
| $actual[0] as $receipt
| [$cases[][1:3][]] as $words
| .["деталиСистемныхДоступов"] as $access
| if ($actual|length) != 1 or $receipt["сценарий"] != "--vz-записи-системных-регистров-el1"
     or $receipt["уровень"] != 1 or $receipt["состояниеВосстановлено"] != true
     or $receipt["подменаОтклонена"] != true or $receipt["слова"] != $words
     or [$receipt["кодировки"][]["слово"]] != $words
     or any($receipt["кодировки"][];
       .["путь"] != ["A64","control","systemmove","MSR_SR_systemmove"])
     or $receipt["образSHA256"] == $receipt["контрольSHA256"]
     or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];
       type != "string" or (test("^[0-9a-f]{64}$") | not))
     or any($cases[]; .[0] as $register |
       ([$access[] | select(directWrite($register))] | length) != 1)
  then error("Неверная квитанция записи системных регистров EL1")
  else
    INDEX($cases[]; .[0]) as $byRegister
    | .["деталиСистемныхДоступов"] |= map(
      $byRegister[.["регистр"]] as $entry
      | if $entry != null and directWrite($entry[0])
        then .["гостевоеИсполнение"] = {
          "сценарий":$receipt["сценарий"],"уровень":1,
          "словоЗаписи":$entry[1],"словоВосстановления":$entry[2],
          "состояниеВосстановлено":true,
          "образSHA256":$receipt["образSHA256"],"контрольSHA256":$receipt["контрольSHA256"]}
        else . end)
    | .["сверкаЗаписейСистемныхРегистровEL1"] = $receipt
  end
end
