include "кодировка-a64";
def switchCases:
    {"--vz-переключение-векторов-el1":{
      register:"VBAR_EL1",destination:"VBAR_EL1",
      accesses:[["d538c014",true],["d518c015",false],["d538c016",true],["d518c014",false]],
      result:{"метки":[1,2],"классИсключения":21}},
     "--vz-переключение-ttbr0-el1":{
      register:"TTBR0_EL1",destination:null,
      accesses:[["d5382018",true],["d5182019",false],["d5382000",true],["d5182018",false],["d5182000",false]],
      result:{"значения":[7,11,7],"физическиеСтраницыСверены":true}},
     "--vz-переключение-ttbr1-el1":{
      register:"TTBR1_EL1",destination:null,
      accesses:[["d538203b",true],["d5182038",false],["d5382038",true],["d5182039",false],["d5382020",true],["d518203b",false]],
      result:{"значения":[7,11,7],"физическиеСтраницыСверены":true}}};
def readAccess: ."операция"=="A64.MRS";
def switchAccess($case):
    ."регистр" == $case.register and ."именаКодировок" == [$case.register]
    and ."условиеНаличия" == true and (."операция" | IN("A64.MRS","A64.MSRregister"));
def attachSwitch($catalog; $receipt):
    $receipt."сценарий" as $scenario
    | switchCases[$scenario] as $case
    | ($case.accesses | map(.[0])) as $words
    | if $case == null
         or ($receipt | del(."кодировки",."образSHA256",."контрольSHA256")) !=
             ({"сценарий":$scenario,"уровень":1,"слова":$words,
              "состояниеВосстановлено":true,"подменаОтклонена":true} + $case.result)
         or $receipt."кодировки" != [$case.accesses[] as [$word,$read] | $catalog |
                decodeA64Word(["A64","control","systemmove",
                  (if $read then "MRS_RS_systemmove" else "MSR_SR_systemmove" end)]; $word)]
         or $receipt."образSHA256" == $receipt."контрольSHA256"
         or any([$receipt."образSHA256",$receipt."контрольSHA256"][];
                type != "string" or (test("^[0-9a-f]{64}$") | not))
         or ([."деталиСистемныхДоступов"[] | select(switchAccess($case)) | ."операция"] | sort)
             != ["A64.MRS","A64.MSRregister"]
         or any(."деталиСистемныхДоступов"[]; switchAccess($case) and
             (."гостевоеИсполнение" != null or ."правилаПоEL".EL1."ветвь" !=
                {"тип":"AST.Assignment","имя":null,"назначение":(if readAccess then "X" else $case.destination end)}))
      then error("Неверная квитанция переключения регистра EL1")
      else ."деталиСистемныхДоступов" |= map(
          if switchAccess($case) then
              readAccess as $read
              | [$case.accesses[] | select(.[1]==$read) | .[0]] as $pair
              | ."гостевоеИсполнение" = ($receipt | {"сценарий","уровень","состояниеВосстановлено",
                    "образSHA256","контрольSHA256","слова":$pair} + $case.result)
          else . end)
      end;
reduce $actual[] as $receipt (.; attachSwitch($catalog[0];$receipt))
| if ($actual|length) == 0 then . else ."проверкиПереключенийEL1VZ" = $actual end
