include "кодировка-a64" {search:"./"};
def cases:
  [
    ["AFSR0_EL1","AFSR0_EL1","без-изменения",["d5385102","d5185103","d5385104","d5185102","d5385105"]],
    ["AFSR1_EL1","AFSR1_EL1","изменилось",["d5385122","d5185123","d5385124","d5185122","d5385125"]],
    ["AMAIR_EL1","AMAIR_EL1","изменилось",["d538a302","d518a303","d538a304","d518a302","d538a305"]],
    ["SPSel","PSTATE.SP","изменилось",["d5384202","d5184203","d5384204","d5184202","d5384205"]]
  ];
def direct:
  ."именаКодировок" == [."регистр"] and ."условиеНаличия" == true;
def targets:
  [cases[] as [$register,$destination,$behavior,$words]
   | {register:$register,op:"A64.MSRregister",destination:$destination,
      behavior:$behavior,words:[$words[1],$words[3]]}]
  + [{register:"SPSel",op:"A64.MRS",destination:"X",
      behavior:"изменилось",words:["d5384202","d5384204","d5384205"]}];
def accessKey: [."регистр",."операция"] | @json;
if ($actual|length) == 0 then .
else
 $actual[0] as $receipt
 | INDEX(targets[]; [.register,.op] | @json) as $targets
 | [cases[][3][]] as $words
 | (cases | map({key:.[0],value:.[2]}) | from_entries) as $observations
 | if ($actual|length) != 1
      or ($receipt|del(."образSHA256",."контролиSHA256",."кодировки")) !=
        {"сценарий":"--vz-биты-системных-регистров-el1","уровень":1,"бит":0,"слова":$words,
         "состояниеВосстановлено":true,"чтениеПослеЗаписи":$observations}
      or ($receipt."контролиSHA256"|length) != 4
      or ([$receipt."образSHA256",$receipt."контролиSHA256"[]]|unique|length) != 5
      or any([$receipt."образSHA256",$receipt."контролиSHA256"[]][]; type!="string" or (test("^[0-9a-f]{64}$")|not))
      or $receipt."кодировки" != [range(20) as $i | $catalog[0] |
           decodeA64Word(["A64","control","systemmove",
             (if ($i % 5) | IN(1,3) then "MSR_SR_systemmove" else "MRS_RS_systemmove" end)]; $words[$i])]
      or ([."деталиСистемныхДоступов"[]|select(direct and $targets[accessKey]!=null)|accessKey]|sort) != ($targets|keys)
      or any(."деталиСистемныхДоступов"[];
           $targets[accessKey] as $target | direct and $target!=null and
           (."гостевоеИсполнение"!=null or ."правилаПоEL".EL1."ветвь" !=
             {"тип":"AST.Assignment","имя":null,"назначение":$target.destination}))
   then error("Неверная квитанция бита системных регистров EL1")
   else ."деталиСистемныхДоступов" |= map(
      $targets[accessKey] as $target
      | if direct and $target!=null then
        ."гостевоеИсполнение"=($receipt | {"сценарий","уровень","бит","образSHA256","контролиSHA256",
          "состояниеВосстановлено","слова":$target.words,"чтениеПослеЗаписи":$target.behavior})
        else . end)
    | ."проверкаБитаСистемныхРегистровEL1VZ"=$receipt
   end
end
