def directTLBI($name; $effect):
  .["регистр"] == ("TLBI " + $name) and .["операция"] == "A64.TLBI"
  and .["именаКодировок"] == [$name] and .["условиеНаличия"] == true
  and .["гостевоеИсполнение"] == null
  and .["правилаПоEL"].EL1."ветвь"."имя" == $effect;

if ($actual|length)==0 then .
else
  (if $kind=="asid" then [
    ["ASIDE1","d5088758","AArch64_TLBI_ASID"], ["ASIDE1IS","d5088358","AArch64_TLBI_ASID"],
    ["ASIDE1OS","d5088158","AArch64_TLBI_ASID"], ["VMALLE1OS","d508811f","AArch64_TLBI_VMALL"]
  ] elif $kind=="range" then [
    ["RVAE1","d5088638","AArch64_TLBI_RVA"], ["RVAE1IS","d5088238","AArch64_TLBI_RVA"],
    ["RVAE1OS","d5088538","AArch64_TLBI_RVA"], ["RVALE1","d50886b8","AArch64_TLBI_RVA"],
    ["RVALE1IS","d50882b8","AArch64_TLBI_RVA"], ["RVALE1OS","d50885b8","AArch64_TLBI_RVA"],
    ["RVAAE1","d5088678","AArch64_TLBI_RVAA"], ["RVAAE1IS","d5088278","AArch64_TLBI_RVAA"],
    ["RVAAE1OS","d5088578","AArch64_TLBI_RVAA"], ["RVAALE1","d50886f8","AArch64_TLBI_RVAA"],
    ["RVAALE1IS","d50882f8","AArch64_TLBI_RVAA"], ["RVAALE1OS","d50885f8","AArch64_TLBI_RVAA"]
  ] else [
    ["VAE1","d5088738","AArch64_TLBI_VA"], ["VAE1IS","d5088338","AArch64_TLBI_VA"],
    ["VAE1OS","d5088138","AArch64_TLBI_VA"], ["VALE1","d50887b8","AArch64_TLBI_VA"],
    ["VALE1IS","d50883b8","AArch64_TLBI_VA"], ["VALE1OS","d50881b8","AArch64_TLBI_VA"],
    ["VAAE1","d5088778","AArch64_TLBI_VAA"], ["VAAE1IS","d5088378","AArch64_TLBI_VAA"],
    ["VAAE1OS","d5088178","AArch64_TLBI_VAA"], ["VAALE1","d50887f8","AArch64_TLBI_VAA"],
    ["VAALE1IS","d50883f8","AArch64_TLBI_VAA"], ["VAALE1OS","d50881f8","AArch64_TLBI_VAA"]
  ] end) as $cases
  | [$cases[][1]] as $words
  | $actual[0] as $receipt
  | .["деталиСистемныхДоступов"] as $access
  | if ($actual|length)!=1 or $receipt["сценарий"]!=(if $kind=="asid" then "--vz-tlbi-asid-el1" elif $kind=="range" then "--vz-диапазонные-tlbi-el1" else "--vz-адресные-tlbi-el1" end)
       or $receipt["страниц"]!=(if $kind=="range" then 2 else null end)
       or $receipt["уровень"]!=1 or $receipt["PARСверён"]!=true
       or $receipt["подменаОтклонена"]!=true or $receipt["слова"]!=$words
       or $receipt["значения"]!=([7]+[range($cases|length)|if .%2==0 then 11 else 7 end])
       or [$receipt["кодировки"][]["слово"]]!=$words
       or any($receipt["кодировки"][];
          .["путь"]!=["A64","control","systeminstrs","SYS_CR_systeminstrs"]
          or .["поля"].Rt!=(if .["слово"]=="d508811f" then "11111" else "11000" end))
       or $receipt["образSHA256"]==$receipt["контрольSHA256"]
       or any([$receipt["образSHA256"],$receipt["контрольSHA256"]][];
          type!="string" or (test("^[0-9a-f]{64}$")|not))
       or any($cases[]; . as [$name,$word,$effect] |
          ([$access[] | select(directTLBI($name;$effect))] | length)!=1)
    then error("Неверная квитанция адресных TLBI на EL1")
    else
      INDEX($cases[]; "TLBI "+.[0]) as $byRegister
      | .["деталиСистемныхДоступов"] |= map(
          $byRegister[.["регистр"]] as $entry
          | if $entry!=null and directTLBI($entry[0];$entry[2])
            then .["гостевоеИсполнение"]={
              "сценарий":$receipt["сценарий"],"уровень":1,"слово":$entry[1],
              "PARСверён":true,"образSHA256":$receipt["образSHA256"],
              "контрольSHA256":$receipt["контрольSHA256"]}
            else . end)
      | .[if $kind=="asid" then "сверкаTlbiAsidEL1" elif $kind=="range" then "сверкаДиапазонныхTlbiEL1" else "сверкаАдресныхTlbiEL1" end]=$receipt
    end
end
