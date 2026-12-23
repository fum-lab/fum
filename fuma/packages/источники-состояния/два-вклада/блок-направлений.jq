# Восемь семибитных кодов или семь байтов, младшие биты первыми.
def sourceArray: ["переменная","вход"];
def counted: $ARGS.named.counted == true;
def v($n): ["переменная",$n];
def bind($n;$x): {"имя":$n,"значение":$x};
def mode($a;$b): ["если",["равно",v("режим"),0],$a,$b];
def element($i):
  if counted then ["путь",v("входСНулями"),$i]
  else ["путь",sourceArray,$i] end;
def bounded($x;$max): ["потребовать-диапазон",$x,0,$max];
def sumTree:
  if length==1 then .[0] else (length/2|floor) as $k |
    ["сложить",(.[0:$k]|sumTree),(.[$k:]|sumTree)] end;
def word($bits;$count):
  [range($count) as $i | ["умножить",pow(2;$bits*$i),
      bounded(element($i);if $bits==7 then 124 else 255 end)]] | sumTree;
def splitWord($bits;$count):
  ["массив"] + [range($count) as $i |
    ["побитовое-и",["разделить-неотрицательные-вниз",
      ["переменная","блок"],pow(2;$bits*$i)],pow(2;$bits)-1] |
    if $bits==7 then bounded(.;124) else . end];
def choose($pack;$unpack):
  if counted then mode($pack;$unpack)
  else ["если",["равно",["переменная","размер"],8],$pack,$unpack] end;
def setup:
  if counted then [
    bind("форма";["потребовать-диапазон",["длина",sourceArray],3,3]),
    bind("режим";bounded(["путь",sourceArray,0];1)),
    bind("коды";bounded(["путь",sourceArray,1];8)),
    bind("байты";["разделить-неотрицательные-вниз",["сложить",7,["умножить",7,v("коды")]],8]),
    bind("нужно";mode(v("коды");v("байты"))),
    bind("длина";["потребовать-диапазон",["длина",["путь",sourceArray,2]],v("нужно"),v("нужно")]),
    bind("выдать";mode(v("байты");v("коды"))),
    bind("входСНулями";["соединить-массивы",["путь",sourceArray,2],["массив",0,0,0,0,0,0,0,0]])
  ] else [bind("размер";["потребовать-диапазон",["длина",sourceArray],7,8])] end;
def result: choose(splitWord(8;7);splitWord(7;8));
def finish:
  if counted then [
    bind("предел";[range(9) as $i | ["если",["равно",v("коды"),$i],pow(128;$i),0]] | sumTree),
    bind("заполнение";bounded(["разделить-неотрицательные-вниз",v("блок"),v("предел")];0)),
    bind("данные";result)
  ] else [] end;
{
  "схема":"fum.определение-оператора.2",
  "идентификатор":(if counted then "блок-с-длиной" else "блок-направлений" end),
  "версия":1,
  "правила":[],
  "определения":[],
  "шаги":[{
    "идентификатор":"преобразование",
    "оператор":"вычислить-JSON",
    "аргументы":{"граф":{
      "схема":"fuma.граф-JSON.2",
      "числа":"целые64-без-дробей",
      "переменные":(setup + [bind("блок";choose(word(7;8);word(8;7)))] + finish),
      "результат":(if counted then ["соединить-массивы"] + [range(8) as $i |
        ["если",["меньше",$i,v("выдать")],["массив",["путь",v("данные"),$i]],["массив"]]]
        else result end)
    }}
  }]
}
