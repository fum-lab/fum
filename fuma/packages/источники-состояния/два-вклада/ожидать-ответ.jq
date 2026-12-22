# Один отправленный запрос переживает пересмотр условия.
def v($n): ["переменная",$n];
def field($i): ["путь",v("вход"),0,$i];
def event($i): ["путь",v("вход"),1,$i];
def bind($n;$x): {"имя":$n,"значение":$x};
def check($x;$a;$b): ["потребовать-диапазон",$x,$a,$b];
def kind($i): ["равно",v("вид"),$i];
def pending: v("ожидание");
def matchSession($value):
  check(["если",["равно",$value,v("сеанс")],1,0];1;1);
($ARGS.named.session // false) as $session |
if ."идентификатор" != "возобновить-решение" or ."версия" != 2
then error("Нужен граф возобновления решения второй версии") else . end |
."идентификатор" = "ожидать-ответ" | ."версия" = (if $session then 2 else 1 end) |
."шаги"[0]."аргументы"."граф" |= (
  walk(if . == v("вход") then v("подготовка") else . end) |
  ."переменные" = ([
    bind("вид";check(event(0);0;3)),
    (if $session then
       bind("сеанс";check(event(3);1;65535)),
       bind("сеансСнимка";matchSession(field(23))),
       bind("сеансОтвета";["если",kind(3),matchSession(event(4)),check(event(4);0;0)])
     else empty end),
    bind("ожидание";check(field(22);0;4)),
    bind("нетОтвета";["если",["равно",pending,4],2,check(field(pending);2;2)]),
    bind("адрес";["если",kind(3),check(event(1);0;3),check(event(1);0;0)]),
    bind("бит";["если",kind(3),check(event(2);0;1),check(event(2);0;0)]),
    bind("получатель";["если",kind(3),
      check(["если",["равно",v("адрес"),pending],pending,4];0;3),4]),
    bind("подготовка";["массив",
      ["массив"] + [range(4) as $i |
        ["если",["равно",v("получатель"),$i],v("бит"),field($i)]]
        + [field(4),field(5)],
      ["массив",["если",kind(1),1,0]]])
  ] + ."переменные") |
  ."результат" += [["если",kind(2),
    check(["если",["равно",pending,4],
      ["если",v("конфликт"),4,["путь",v("выбор"),5]],4];0;3),
    ["если",kind(3),4,pending]]] + (if $session then [v("сеанс")] else [] end)
)
