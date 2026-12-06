include "кодировка-a64";

. as $catalog
| if ($receipt | length) != 1 then error("Нужна одна квитанция CRC32 Apple VM") else $receipt[0] end
| if ."сценарий" != "--vz-crc32"
     or ."уровень" != 1 or ."подменаОтклонена" != true
     or ."вход" != "123456789" or ."результат" != "cbf43926"
     or ."образSHA256" == ."контрольSHA256"
     or ([."образSHA256", ."контрольSHA256"] | any(.[]; type != "string" or (test("^[0-9a-f]{64}$") | not)))
  then error("Неверная квитанция CRC32 Apple VM") else . end
| ."слово" as $word
| ($catalog | decodeA64Word(["A64","dpreg","dp_2src","CRC32B_32C_dp_2src"]; $word)) as $code
| if ($code."поля" | {C,sz,Rm,Rn,Rd}) != {C:"0",sz:"00",Rm:"01110",Rn:"01100",Rd:"01100"}
  then error("Проба не соответствует CRC32B W12, W12, W14")
  else . + {"кодировка":$code} end
