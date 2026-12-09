def directWrite($register; $destination):
  .["регистр"] == $register and .["операция"] == "A64.MSRregister"
  and .["именаКодировок"] == [$register]
  and .["условиеНаличия"] == true and .["гостевоеИсполнение"] == null
  and .["правилаПоEL"].EL1."ветвь" ==
      {"тип":"AST.Assignment","имя":null,"назначение":$destination};

def directRead($register):
  .["регистр"] == $register and .["операция"] == "A64.MRS"
  and .["именаКодировок"] == [$register] and .["условиеНаличия"] == true
  and .["гостевоеИсполнение"] == null
  and .["правилаПоEL"].EL1."ветвь" ==
      {"тип":"AST.Assignment","имя":null,"назначение":"X"};

if ($actual|length)==0 then . else
(if $state then [
  ["TPIDRRO_EL0","d51bd063","d51bd062","TPIDRRO_EL0"],
  ["ESR_EL1","d5185203","d5185202","ESR_EL1"],
  ["PAR_EL1","d5187403","d5187402",null],
  ["DIT","d51b42a3","d51b42a2","PSTATE.DIT"],
  ["PAN","d5184263","d5184262","PSTATE.PAN"],
  ["UAO","d5184283","d5184282","PSTATE.UAO"]
] else [
  ["TPIDR_EL1", "d518d083", "d518d082"],
  ["CONTEXTIDR_EL1", "d518d023", "d518d022"],
  ["CSSELR_EL1", "d51a0003", "d51a0002"],
  ["ELR_EL1", "d5184023", "d5184022"],
  ["FAR_EL1", "d5186003", "d5186002"],
  ["SPSR_EL1", "d5184003", "d5184002"],
  ["CNTKCTL_EL1", "d518e103", "d518e102"],
  ["MAIR_EL1", "d518a203", "d518a202"]
] | map(. + [.[0]]) + [["DAIF","d51b4223","d51b4222",null]] end) as $cases
| $actual[0] as $receipt
| (if $state then [
    ["ESR_EL1",["d5385202","d5385204","d5385205"]],
    ["PAR_EL1",["d5387402","d5387404","d5387405"]],
    ["DIT",["d53b42a2","d53b42a4","d53b42a5"]],
    ["PAN",["d5384262","d5384264","d5384265"]],
    ["UAO",["d5384282","d5384284","d5384285"]]
  ] else [
    ["ELR_EL1",["d5384022","d5384024","d5384025"]],
    ["FAR_EL1",["d5386002","d5386004","d5386005"]],
    ["SPSR_EL1",["d5384002","d5384004","d5384005"]],
    ["MAIR_EL1",["d538a202","d538a204","d538a205"]],
    ["DAIF",["d53b4222","d53b4224","d53b4225"]]
  ] end) as $readCases
| [$readCases[][1][]] as $reads
| ([$cases[][1:3][]] + $reads) as $words
| .["деталиСистемныхДоступов"] as $access
| if ($actual|length) != 1 or $receipt["сценарий"] != (if $state then "--vz-записи-состояния-el1" else "--vz-записи-системных-регистров-el1" end)
     or $receipt["уровень"] != 1 or $receipt["состояниеВосстановлено"] != true
     or $receipt["подменаОтклонена"] != true or $receipt["слова"] != $words
     or [$receipt["кодировки"][]["слово"]] != $words
     or any($receipt["кодировки"][];
       .["путь"] != ["A64","control","systemmove",
         (if (.["слово"] | IN($reads[])) then "MRS_RS_systemmove" else "MSR_SR_systemmove" end)])
     or any($readCases[]; .[0] as $register | ([$access[] | select(directRead($register))] | length) != 1)
     or $receipt["образSHA256"] == $receipt["контрольSHA256"]
     or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];
       type != "string" or (test("^[0-9a-f]{64}$") | not))
     or any($cases[]; . as [$register,$word,$restore,$destination] |
       ([$access[] | select(directWrite($register; $destination))] | length) != 1)
  then error("Неверная квитанция записи системных регистров EL1")
  else
    INDEX($cases[]; .[0]) as $byRegister
    | INDEX($readCases[]; .[0]) as $byRead
    | .["деталиСистемныхДоступов"] |= map(
      $byRegister[.["регистр"]] as $entry
      | if $entry != null and directWrite($entry[0];$entry[3])
        then .["гостевоеИсполнение"] = {
          "сценарий":$receipt["сценарий"],"уровень":1,
          "словоЗаписи":$entry[1],"словоВосстановления":$entry[2],
          "состояниеВосстановлено":true,
          "образSHA256":$receipt["образSHA256"],"контрольSHA256":$receipt["контрольSHA256"]}
        elif $byRead[.["регистр"]] != null and directRead(.["регистр"])
        then .["гостевоеИсполнение"] = {
          "сценарий":$receipt["сценарий"],"уровень":1,"слова":$byRead[.["регистр"]][1],
          "состояниеВосстановлено":true,
          "образSHA256":$receipt["образSHA256"],"контрольSHA256":$receipt["контрольSHA256"]}
        else . end)
    | .[if $state then "сверкаЗаписейСостоянияEL1" else "сверкаЗаписейСистемныхРегистровEL1" end] = $receipt
  end
end
