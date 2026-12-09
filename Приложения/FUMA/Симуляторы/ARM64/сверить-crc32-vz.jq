include "кодировка-a64";

def crc32bCode:
    encodeA64Word(["A64","dpreg","dp_2src","CRC32B_32C_dp_2src"];
        {C:"0",sz:"00",Rm:"01110",Rn:"01100",Rd:"01100"});

def verifyCRC($receipt):
    crc32bCode as $code
    | if ($receipt | length) != 1 then error("Нужна одна квитанция CRC32 Apple VM") else $receipt[0] end
    | if ."сценарий" != "--vz-crc32" or ."слово" != $code."слово"
         or ."уровень" != 1 or ."подменаОтклонена" != true or ."прямаяКодировка" != true
         or (has("остановкаPSCI") and ."остановкаPSCI" != {"функция":"84000008","слово":"d4000002"})
         or ."вход" != "123456789" or ."результат" != "cbf43926"
         or ."образSHA256" == ."контрольSHA256"
         or ([."образSHA256", ."контрольSHA256"] | any(.[]; type != "string" or (test("^[0-9a-f]{64}$") | not)))
      then error("Неверная квитанция CRC32 Apple VM") else . + {"кодировка":$code} end;

if $ARGS.named.encode == true then crc32bCode | ."слово"
else verifyCRC($ARGS.named.receipt // [])
end
