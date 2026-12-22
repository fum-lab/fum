# Первый вход — отдельная страница подтверждения, второй — две копии.
($ARGS.named.lookup == true) as $lookup |
if $lookup and ($ARGS.named|keys)!=["lookup"]
then error("Адрес графа определяется только по подтверждениям") else . end |
($ARGS.named.replay[0]."шаги"[0]."аргументы"."граф"."переменные" // [] |
  map(select(."имя" == "версияВыбора") | ."значение")) as $tags |
if ($tags|length)>1 or (($ARGS.named|has("revision")) and
    ($ARGS.named|has("replay") or .ordered or .adjacent))
then error("При повторе версия берётся только из графа выбора") else . end |
(if ($tags|length)==1 then $tags[0] else $ARGS.named.revision end) as $revision |
(($tags|length)==1 or ($ARGS.named|has("revision"))) as $tagged |
if $tagged and (($revision|type)!="number" or $revision!=($revision|floor) or
   $revision<1 or $revision>65535) then error("Недопустимая версия выбора") else . end |
($ARGS.named | has("digest")) as $bound |
(if $bound then $ARGS.named.digest else [] end) as $digest |
if $bound and (($tagged|not) or ($digest|type)!="array" or ($digest|length)!=8 or
   any($digest[]; type!="number" or .!=floor or .<0 or .>4294967295))
then error("Нужны версия и восемь слов SHA-256") else . end |
(if $lookup then 19 elif $tagged then 11+($digest|length) else 10 end) as $width |
(if $lookup or $bound then 40 else 24 end) as $size |
def v($n): ["переменная",$n];
def at($p;$i): ["путь",v("вход"),$p,$i];
def bind($n;$x): {"имя":$n,"значение":$x};
def check($x;$a;$b): ["потребовать-диапазон",$x,$a,$b];
def eq($a;$b): ["равно",$a,$b];
def requireTrue($x): check(["если",$x,1,0];1;1);
def row($p;$start): ["массив"]+[range($width) as $i | at($p;$start+$i)];
def word($i): ["путь",v("запись"),$i];
def issuing: eq(v("режим");0);
def allBits:
  if length == 1 then .[0] else
    (length/2|floor) as $mid |
    ["побитовое-и",(.[0:$mid]|allBits),(.[$mid:]|allBits)]
  end;
def matches($start):
  [range($width) as $i | ["если",eq(word($i);at(1;$start+$i)),1,0]] | allBits;
def field($name;$i): ["путь",v($name),$i];
def validate($name):
  def get($i): field($name;$i);
  bind("метки"+$name;["массив",requireTrue(eq(get(0);["умножить",2,v("номер")])),
    requireTrue(eq(get(1);get(0))),requireTrue(eq(get(9);v("номер"))),
    (if $lookup then requireTrue(eq(get(10);check(at(0;10);1;65535)))
     elif $tagged then requireTrue(eq(get(10);$revision)) else empty end),
    (range(11;$width) as $i | requireTrue(eq(get($i);
      if $lookup then check(at(0;$i);0;4294967295) else $digest[$i-11] end)))]),
  bind("поля"+$name;["массив"]+[range(2;9) as $i | check(get($i);0;[2,2,2,2,1,5,4][$i-2])]),
  bind("ожидание"+$name;["если",eq(get(8);4),2,
    check(get(["сложить",2,get(8)]);2;2)]);
def receipt($name;$offset):
  bind($name;row(0;$offset)),validate($name),
  bind("дубль"+$name;["массив"]+[range($width;$size) as $i |
    requireTrue(eq(at(0;$offset+$i);if $i<2*$width then field($name;$i-$width) else 0 end))]);
# Порядок следствий при накоплении наблюдений и необратимом отзыве.
def precedes($a;$b):
  def old($i): field($a;$i);
  def new($i): field($b;$i);
  bind("наблюдения"+$a;[range(2;6) as $i |
    ["если",eq(old($i);2),1,["если",eq(old($i);new($i)),1,0]]] | allBits),
  bind("запрос"+$a;["если",eq(old(8);4),1,["если",eq(old(8);new(8)),1,
    ["если",eq(new(["сложить",2,old(8)]);2),0,1]]]),
  bind("порядок"+$a;["если",["меньше",old(6),new(6)],0,
    ["побитовое-и",v("наблюдения"+$a),v("запрос"+$a)]]);
# Отправка и приём добавляют по единице, отзыв возможен один раз.
def rank($name):
  def known($i): ["если",eq(field($name;$i);2),0,2];
  ["сложить",
    ["сложить",["сложить",known(2),known(3)],["сложить",known(4),known(5)]],
    ["сложить",["если",eq(field($name;8);4),0,1],["вычесть",1,field($name;6)]]];
def replayChoice($graph):
  bind("прошлое";["массив",["массив"]+[range(2;8) as $i | field("А";$i)],["массив",0]]),
  ($graph."переменные"[] | walk(if . == v("вход") then v("прошлое") else . end)),
  bind("отправка";["если",eq(field("А";8);4),["меньше",field("Б";8),4],eq(0;1)]),
  bind("выбранныйАдрес";["если",v("конфликт"),4,$graph."результат"[18]]),
  bind("проверкаВыбора";["если",v("отправка"),
    requireTrue(eq(field("Б";8);v("выбранныйАдрес"))),1]);
($lookup or ($ARGS.named.adjacent // false)) as $adjacent |
($ARGS.named | has("replay")) as $replay |
($ARGS.named.advance == true) as $advance |
if $advance and ($bound and $replay and $adjacent | not)
then error("Продолжение требует повтора с отпечатком и проверкой соседства") else . end |
($ARGS.named.replay[0] // {}) as $op |
if $replay and ($adjacent != true or ($ARGS.named.replay|length) != 1 or
  $op."идентификатор" != "возобновить-решение" or $op."версия" != 2 or
  ($op."шаги"[0]."аргументы"."граф"."результат"|length) != 23)
then error("Для повтора нужен один граф возобновления версии 2 и проверка соседства") else . end |
(($ARGS.named.ordered // false) or $adjacent) as $ordered |
{
  "схема":"fum.определение-оператора.2",
  "идентификатор":(if $lookup then "адрес-графа-сеанса" else "подтверждение-сеанса" end),"версия":(
    if $advance then 9 elif $lookup then 1 elif $bound then (if $replay then 8 else 7 end)
    elif $tagged then (if $replay then 6 else 5 end)
    elif $replay then 4 elif $adjacent then 3 elif $ordered then 2 else 1 end),
  "правила":[],"определения":[],
  "шаги":[{"идентификатор":"сверить","оператор":"вычислить-JSON","аргументы":{"граф":{
    "схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей",
    "переменные":[
      bind("номер";check(at(2;0);1;65535)),
      (if $ordered then
      bind("режим";if $adjacent then check(at(2;1);1;9) else check(at(2;1);2;2) end),
      (if $advance then receipt("А";$size),bind("Б";row(1;0)),validate("Б")
       else receipt("А";0),receipt("Б";$size) end),
      bind("цель";requireTrue(eq(field("А";7);field("Б";7)))),
      precedes("А";"Б"),
      (if $adjacent then
      bind("рангА";rank("А")),bind("рангБ";rank("Б")),
      bind("направление";check(v("порядокА");1;1)),
      bind("соседство";requireTrue(eq(["сложить",v("рангА"),1];v("рангБ")))),
      bind("граница";requireTrue(eq(v(if $advance then "рангА" else "рангБ" end);v("режим")))),
      (if $replay then replayChoice($op."шаги"[0]."аргументы"."граф") else empty end),
      bind("запись";v("Б"))
      else
      precedes("Б";"А"),
      bind("сравнимы";check(["сложить",v("порядокА"),v("порядокБ")];1;2)),
      bind("запись";["если",eq(v("порядокА");1),v("Б"),v("А")])
      end)
      else
      bind("режим";check(at(2;1);0;1)),
      bind("запись";["если",issuing,row(1;0),row(0;0)]),
      bind("подтверждение";["массив"]+[range($size) as $i |
        requireTrue(eq(at(0;$i);if $i<2*$width then ["если",issuing,0,word($i%$width)] else 0 end))]),
      validate("запись")
      end),
      (if $lookup then empty else
      bind("первая";matches(0)),bind("вторая";matches(64)),
      bind("совпадения";["сложить",v("первая"),v("вторая")]),
      bind("допуск";if $advance then check(v("совпадения");2;2)
        else ["если",issuing,check(v("совпадения");2;2),check(v("совпадения");1;2)] end) end)],
    "результат":(if $lookup then ["массив",1,["массив"]+[range(11;19) as $i | word($i)]]
      elif $advance then ["массив",0,["соединить-массивы",v("А"),v("А"),["массив",0,0],
        v("Б"),v("Б"),["массив",0,0]]]
      else ["если",issuing,
      ["массив",0,["соединить-массивы",v("запись"),v("запись"),["массив"]+[range(2*$width;$size)|0]]],
      ["массив",1,["соединить-массивы",v("запись"),["массив"]+[range($width;64)|0],v("запись")]]] end)
  }}}]
}
