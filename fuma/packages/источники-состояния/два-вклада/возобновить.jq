# Связать три графа FUMA с отдельными пространствами имён.
def var($name): ["переменная", $name];
def at($name;$i): ["путь", var($name), $i];
def words($name;$n): [range($n) as $i | at($name;$i)];
def bind($name;$value): {"имя":$name,"значение":$value};
def stage($op;$name;$args;$event):
  ($op."шаги"[0]."аргументы"."граф") as $g |
  def scoped: walk(if type == "array" and .[0] == "переменная"
                   then .[1] = ($name + .[1]) else . end);
  [bind($name+"вход"; ["массив", ["массив"]+$args, $event])]
  + [$g."переменные"[] | bind($name+."имя"; ."значение"|scoped)]
  + [bind($name; $g."результат"|scoped)];

def stage($op;$name;$args): stage($op;$name;$args;["массив",0]);
if (length != 3 and length != 4) or any(.[]; (."шаги"|length) != 1 or ."определения" != [])
then error("Нужны три оператора и необязательное сопоставление версий") else . end |
. as $ops | (length == 4) as $versioned |
(if $versioned and $ops[3]."версия" == 3 then 3 else 2 end) as $width | .[0] |
."идентификатор" = (if $versioned then "возобновить-версию-решения" else "возобновить-решение" end) | ."версия" = (if $versioned then ($width+1) else 2 end) |
."шаги"[0]."идентификатор" = "возобновить" |
."шаги"[0]."аргументы"."граф" |= (
  ."переменные" = (
    [bind("снимок"; at("вход";0)),
     bind("исходноеУсловие"; ["потребовать-диапазон",at("снимок";4),0,1])]
    + (if $versioned then
         stage($ops[3];"метка";[range(22;22+$width) as $i | at("снимок";$i)];at("вход";1))
         + [bind("условие"; ["вычесть",1,["побитовое-и",at("метка";0),1]])]
       else
         [bind("отзыв"; ["потребовать-диапазон",["путь",var("вход"),1,0],0,1]),
          bind("условие"; ["если",["равно",var("отзыв"),1],0,var("исходноеУсловие")])]
       end)
    + stage($ops[0];"связь";words("снимок";4)+[var("условие"),at("снимок";5)])
    + [bind("конфликт"; ["равно",at("связь";4),3])]
    + ((stage($ops[1];"модель";words("связь";4))
      + stage($ops[2];"выбор";words("связь";4)+words("модель";4)+[at("связь";5),var("условие")]))
      | map(."значение" = ["если",var("конфликт"),0,."значение"]))
  ) |
  ."результат" = (["массив"]+words("снимок";4)+[var("условие"),at("снимок";5)]
    + words("связь";6)
    + [range(10) as $i | ["если",var("конфликт"),0,at("выбор";$i)]]
    + (if $versioned then words("метка";$width) else [] end))
)
