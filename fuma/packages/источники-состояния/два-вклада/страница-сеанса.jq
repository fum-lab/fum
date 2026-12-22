# Страница 1 хранит два одинаковых слова 2 × номер + признак подготовки.
def v($n): ["переменная",$n];
def at($p;$i): ["путь",v("вход"),$p,$i];
def bind($n;$x): {"имя":$n,"значение":$x};
def check($x;$a;$b): ["потребовать-диапазон",$x,$a,$b];
def eq($a;$b): ["равно",$a,$b];
def requireTrue($x): check(["если",$x,1,0];1;1);
def code($n): eq(v("команда");$n);
def half($x): ["разделить-неотрицательные-вниз",$x,2];
($ARGS.named.history // false) as $history |
($ARGS.named.mirror // false) as $mirror |
(."шаги"[0]."аргументы"."граф"."переменные" | any(.[]; ."имя" == "версияВыбора")) as $tagged |
if $tagged and ($mirror != true) then error("Версия выбора требует двух копий") else . end |
($ARGS.named | has("digest")) as $bound |
(if $bound then $ARGS.named.digest else [] end) as $digest |
if $bound and (($tagged|not) or ($digest|type)!="array" or ($digest|length)!=8 or
   any($digest[]; type!="number" or .!=floor or .<0 or .>4294967295))
then error("Нужны версия и восемь слов SHA-256") else . end |
(if $tagged then 11+($digest|length) else 10 end) as $width |
if $mirror and ($history != true or $mirror != true) then error("Для копий требуется история") else . end |
def page($words): ["массив",1,["массив"]+$words];
def source($i): if $history then at(1;(if $i<6 then $i+2 else $i-14 end)) else at(0;$i) end;
def indices: range(6),22,23;
def pair($x): page([$x,$x]+
  (if $history then [indices as $i | source($i)] else [] end));
def current:
  if $history then ["массив"]+[range(6) as $i | source($i)]+[range(16)|0]+[source(22),source(23)]
  else ["путь",v("вход"),0] end;
if ."идентификатор" != "ожидать-ответ" or ."версия" != 2
then error("Требуется ожидание с проверкой сеанса") else . end |
."идентификатор" = "страница-сеанса" | ."версия" = (if $bound then 5 elif $tagged then 4 elif $mirror then 3 elif $history then 2 else 1 end) |
."шаги"[0]."аргументы"."граф" |= (
  walk(if . == v("вход") then v("пакет") else . end) |
  ."переменные" = ([
    (if $mirror then bind("сверка";["массив"]+[range($width) as $i |
      requireTrue(eq(at(1;$i);at(1;64+$i)))]) else empty end),
    bind("меткаДиска";check(at(1;0);2;131071)),
    bind("копия";requireTrue(eq(at(1;1);v("меткаДиска")))),
    bind("номер";half(v("меткаДиска"))),
    bind("команда";check(at(2;1);0;(if $history then 13 else 12 end))),
    bind("цельСеанса";check(at(2;0);1;65535)),
    bind("проверкаНомера";requireTrue(eq(v("цельСеанса");
      ["если",code(0),["сложить",v("номер"),1],v("номер")]))),
    bind("фаза";requireTrue(eq(["побитовое-и",v("меткаДиска"),1];
      ["если",code(13),0,["если",["меньше",10,v("команда")],1,0]]))),
    bind("переход";["если",code(0),1,["если",code(12),requireTrue(eq(source(23);v("номер"))),0]]),
    bind("новыйСнимок";["если",code(11),eq(1;1),eq(v("переход");1)]),
    bind("ответПары";["если",["меньше",v("команда"),3],0,["если",["меньше",10,v("команда")],0,1]]),
    bind("данныеПары";["если",eq(v("ответПары");1),["вычесть",v("команда"),3],0]),
    bind("пакет";["массив",
      ["если",v("новыйСнимок"),["массив",2,2,2,2,0,source(5)]+[range(16)|0]+[4,v("номер")],current],
      ["массив",["если",["меньше",10,v("команда")],0,["если",code(0),0,["если",code(1),2,["если",code(2),1,3]]]],
        half(v("данныеПары")),["побитовое-и",v("данныеПары"),1],v("номер"),
        ["если",eq(v("ответПары");1),v("номер"),0]]])
  ] + ."переменные") |
  ."результат" as $result |
  ["массив",0,$result] as $publish |
  def update($data): ["если",code(0),pair(["сложить",v("меткаДиска"),3]),
    ["если",code(12),pair(["вычесть",v("меткаДиска"),1]),$data]];
  def compact($values): page([v("меткаДиска"),v("меткаДиска")]+$values);
  if $mirror then
    ."переменные" += [
      bind("расчёт";$result),
      bind("запись";update(compact([indices as $i | ["путь",v("расчёт"),$i]]))),
      (if $tagged then
        bind("версияСеанса";["если",code(11),1,requireTrue(eq(at(1;10);v("версияВыбора")))]),
        (if $bound then bind("содержимоеСеанса";["массив"]+[range(8) as $i |
          ["если",code(11),1,requireTrue(eq(at(1;11+$i);$digest[$i]))]]) else empty end),
        bind("слова";["соединить-массивы",["путь",v("запись"),1],["массив",v("версияВыбора")]+$digest])
       else bind("слова";["путь",v("запись"),1]) end)] |
    ."результат" = ["если",code(13),["массив",0,v("расчёт")],
      ["массив",1,["соединить-массивы",v("слова"),["массив"]+[range($width;64)|0],v("слова")]]]
  else
    ."результат" = update(if $history then ["если",code(13),$publish,
      compact([indices as $i | $result[$i+1]])] else $publish end)
  end
)
