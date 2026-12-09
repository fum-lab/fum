include "кодировка-a64" {search:"./"};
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
         or ($receipt | del(."кодировки",."образSHA256",."контрольSHA256",."проверкаTCR",."проверкаSCTLR")) !=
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
def controlWrite($register):
    ."регистр" == $register and ."операция" == "A64.MSRregister"
    and ."именаКодировок" == [$register] and ."условиеНаличия" == true;
def attachControl($catalog; $receipt; $register; $key; $scenario; $words; $effect):
    $receipt[$key] as $control
    | if $receipt."сценарий" != $scenario then
          if $control == null then . else error("Посторонняя квитанция " + $register) end
      else
        if ($control | del(."контрольSHA256")) != ({"слова":$words} + $effect)
             or ($control."контрольSHA256" | type != "string" or (test("^[0-9a-f]{64}$") | not))
             or ($control."контрольSHA256" | IN($receipt."образSHA256",$receipt."контрольSHA256"))
             or ([$words[] as $word | $catalog |
                    decodeA64Word(["A64","control","systemmove","MSR_SR_systemmove"]; $word)
                    | ."слово"] != $words)
             or ([."деталиСистемныхДоступов"[] | select(controlWrite($register) and ."гостевоеИсполнение" == null and
                   ."правилаПоEL".EL1."ветвь" == {"тип":"AST.Assignment","имя":null,"назначение":$register})] | length) != 1
          then error("Неверная квитанция записи " + $register)
          else ."деталиСистемныхДоступов" |= map(
              if controlWrite($register) then ."гостевоеИсполнение" = ($control + ($receipt | {"сценарий","уровень","образSHA256","состояниеВосстановлено"}))
              else . end)
          end
      end;
reduce $actual[] as $receipt (.;
  if $receipt."сценарий" == "--vz-fpen-el1" then
    if ($receipt | del(."проверкаFPEN",."образSHA256")) !=
        {"сценарий":"--vz-fpen-el1","уровень":1,"состояниеВосстановлено":true}
        or ($receipt."образSHA256" | type != "string" or (test("^[0-9a-f]{64}$") | not))
    then error("Неверный образ пробы FPEN")
    else attachControl($catalog[0];$receipt;"CPACR_EL1";"проверкаFPEN";"--vz-fpen-el1";
        ["d5181056","d5181054"];{"классИсключения":7,"значение":7})
    end
  else attachSwitch($catalog[0];$receipt) | attachControl($catalog[0];$receipt;"TCR_EL1";"проверкаTCR";"--vz-переключение-ttbr1-el1";
    ["d518205c","d518205a"];{"верхняяТрансляция":[false,true,false]})
  | attachControl($catalog[0];$receipt;"SCTLR_EL1";"проверкаSCTLR";"--vz-переключение-ttbr0-el1";
    ["d518101b","d518101a"];{"трансляция":[true,false,true]})
  end)
| if ($actual|length) == 0 then . else ."проверкиПереключенийEL1VZ" = $actual end
