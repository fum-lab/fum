include "кодировка-a64" {search:"./"};

def rejected($path; $fields; $reason):
    (try (encodeA64Word($path; $fields) | false)
     catch (type == "string" and startswith($reason)))
    | if . then true else error("Ожидался отказ: " + $reason) end;

["A64","dpreg","addsub_shift","ADD_64_addsub_shift"] as $path
| {"shift":"00","Rm":"00001","imm6":"000000","Rn":"00000","Rd":"01011"} as $fields
| (encodeA64Word($path; $fields) as $encoded
   | $encoded."слово" == "8b01000b" and decodeA64Word($path; "8b01000b") == $encoded)
  and (encodeA64Word($path; $fields + {"Rm":"00010"}) | ."слово" == "8b02000b")
  and rejected($path; $fields + {"sf":"0"}; "Подмена фиксированных битов")
  and rejected($path; $fields + {"Rd":"1011"}; "Нужно двоичное значение")
  and rejected($path; $fields | del(.Rn); "Нужно двоичное значение")
  and rejected($path; $fields + {"Rz":"00000"}; "Поля не соответствуют")
  and rejected(["A64","нет"]; $fields; "Нужен единственный путь основной формы")
