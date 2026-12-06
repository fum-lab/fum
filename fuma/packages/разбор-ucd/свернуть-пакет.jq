def v($name): ["переменная", $name];
def at($x; $key): ["путь", $x, $key];
def opt($x; $key): ["путь-или-null", $x, $key];
def b($name; $value): {"имя":$name,"значение":$value};
def eq($a; $b): ["равно",$a,$b];
def lt($a; $b): ["меньше",$a,$b];
def sub($a; $b): ["вычесть",$a,$b];
def add($a; $b): ["сложить",$a,$b];
def ifelse($c; $a; $b): ["если",$c,$a,$b];
def exists($value): ["не-null",$value];
def nil: ["null"];
def yes: ["истина"];
def no: ["ложь"];
def call($site; $name; $input): ["вызвать",$site,$name,1,$input];
def mapof($input; $var; $body): ["отобразить",$input,$var,$body];
def graph($bindings; $result):
  {"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":$bindings,"результат":$result};
def definition($name; $type; $bindings; $result):
  {"идентификатор":$name,"версия":1,"вход":$type,"выход":"объект","граф":graph($bindings;$result)};
def lengthof($x): ["число-графем",$x];
def cut($x; $from; $to):
  at(["заменить-графемы", at(["заменить-графемы",$x,$to,lengthof($x),""]; "текст"),0,$from,""]; "текст");
def ends($name; $suffix; $length):
  ifelse(lt(lengthof($name); $length); no;
    eq(cut($name; sub(lengthof($name); $length); lengthof($name)); $suffix));
def refusal($code): {"отказ":$code,"смещение":v("смещение")};
def asciihex($byte):
  ifelse(lt($byte; 48); 0;
    ifelse(lt($byte; 58); 1; ifelse(lt($byte; 65); 0; ifelse(lt($byte; 71); 1; 0))));
def input($key): at(v("вход"); $key);
def raw_fields: input("поля");
def codebytes: at(raw_fields; 0);
def decode($record):
  definition("разметить-запись-UCD";"объект";
    [
      b("смещение"; input("смещение")),
      b("полей"; ["длина",raw_fields]),
      b("код"; ifelse(eq(v("полей"); 15); codebytes; ["массив"])),
      b("длина-кода"; ["длина",v("код")]),
      b("допустимых-цифр"; ["сумма",mapof(v("код");"байт";asciihex(v("байт")))]),
      b("разбор"; ifelse(input("строка");
        ifelse(eq(v("полей");15);
          ifelse(lt(v("длина-кода");4); refusal("hex");
            ifelse(lt(6;v("длина-кода")); refusal("hex");
              ifelse(eq(v("длина-кода");v("допустимых-цифр"));
                call("запись";$record."идентификатор";raw_fields);refusal("hex"))));
          refusal("fields")); refusal("line"))),
      b("получен-код"; exists(opt(v("разбор");"кодоваяТочка"))),
      b("имя"; ifelse(v("получен-код"); at(v("разбор");"имя");"")),
      b("метка-first"; ifelse(lt(9;lengthof(v("имя")));
        ifelse(eq(cut(v("имя");0;1);"<");ends(v("имя");", First>";8);no);no)),
      b("метка-last"; ends(v("имя");", Last>";7)),
      b("метка"; ifelse(v("метка-first");cut(v("имя");1;sub(lengthof(v("имя"));8));v("имя")))
    ];
    ifelse(v("получен-код"); {
      "номер":at(v("разбор");"кодоваяТочка"),
      "скаляр":at(v("разбор");"скаляр"),
      "смещение":v("смещение"),"first":v("метка-first"),"last":v("метка-last"),
      "имя":v("имя"),"метка":v("метка"),
      "поля":at(v("разбор");"поля"),
      "свойства":(["массив"]+[range(2;15) as $index | at(at(v("разбор");"поля");$index)])
    };v("разбор")));
def fold:
  v("запись") as $row | v("перед") as $previous |
  definition("свернуть-запись-UCD";"объект";
     [
       b("запись";input("запись")),
       b("перед";input("перед")),
       b("смещение";at($row;"смещение")),
       b("предыдущий-код";ifelse(exists($previous);opt($previous;"номер");nil)),
       b("ожидается-last";ifelse(exists(v("предыдущий-код"));at($previous;"first");no)),
       b("порядок";ifelse(exists(v("предыдущий-код"));lt(v("предыдущий-код");at($row;"номер"));yes)),
       b("совпали-концы";ifelse(v("ожидается-last");
         ifelse(eq(at($row;"имя");["соединить","<",at($previous;"метка"),", Last>"]);
           eq(at($previous;"свойства");at($row;"свойства"));no);no)),
       b("строка";["массив",at($row;"номер"),at($row;"скаляр"),at($row;"поля")]),
       b("начало";ifelse(v("совпали-концы");at($previous;"номер");at($row;"номер"))),
       b("метка";ifelse(v("совпали-концы");at($previous;"метка");at($row;"имя"))),
       b("интервал";["соединить-массивы",["массив",v("начало"),at($row;"номер"),v("метка")],at($row;"свойства")]),
       b("совпала-пара";ifelse(v("совпали-концы");yes;
         ifelse(v("ожидается-last");no;ifelse(at($row;"last");no;yes)))),
       b("обрыв";ifelse(input("последняя");at($row;"first");no))
     ];
     ifelse(v("порядок");
       ifelse(v("совпала-пара");ifelse(v("обрыв");refusal("range");{
         "строка":v("строка"),"интервал":ifelse(at($row;"first");nil;v("интервал"))
       });refusal("range"));
       refusal("order")));
. as $record
| .["идентификатор"] = "свернуть-пакет-UnicodeData"
| .["определения"] = [{
    "идентификатор":$record."идентификатор", "версия":$record."версия",
    "вход":"массив", "выход":"объект", "граф":$record."шаги"[0]."аргументы"."граф"
  }, decode($record), fold]
| .["шаги"] = [{
  "идентификатор":"свернуть-пакет-UnicodeData",
  "оператор":"вычислить-JSON",
  "аргументы":{"граф":graph(
    [
      b("строки";input("строки")),
      b("разбор";mapof(v("строки");"строка";ifelse(exists(v("строка"));
        call("разметка";"разметить-запись-UCD";v("строка"));nil))),
      b("номера";["префиксные-суммы",mapof(v("строки");"строка";1)]),
      b("последний";sub(["длина",v("строки")];1))
    ];
    mapof(v("номера");"номер";ifelse(lt(0;v("номер"));ifelse(lt(v("последний");v("номер"));nil;
      (at(v("разбор");v("номер")) as $row |
        ifelse(exists(opt($row;"отказ"));$row;
          call("свёртка";"свернуть-запись-UCD";{
            "запись":$row,"перед":at(v("разбор");sub(v("номер");1)),
            "последняя":ifelse(input("конец");eq(v("номер");v("последний"));no)
          }))));nil)))}
}]
