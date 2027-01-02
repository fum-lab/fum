include "правила-типов";
include "запись";
import "типы-интерфейса" as $interfaces;

# BEGIN TYPE CORE
def guarded_shape:
  if type=="array" and length==4 and .[0]=="если" and
     (.[3]|type)=="array" and .[3][0]=="массив" and all(.[3][1:][];type=="number" or .==["массив"]) and
     .[1]==["равно",["длина",.[2]],(.[3]|length)-1]
  then .[3][1:]|map(if type=="number" then "целое" else "массив" end) else null end;


def static_path:
  type=="array" and .[0]=="путь" and fuma_path_length(length-2) and
  all(.[2:][]; type=="string" or (exact_safe_integer and .>=0 and .<9007199254740991));

# Альтернативы служат переносу требований. Они не доказывают равенство значений.
def mapped_position:
  type=="array" and .[0]=="отобразить" and (.[3]|static_path) and
  (.[3]|length)==3 and .[3][1]==["переменная",.[2]] and (.[3][2]|type=="number");
def origin_options:
  if type=="object" and has("options") then .options[] else . end;
# Запасное значение не доказывает доступность пути в другой ветви.
def merged_options:
  [.[]|origin_options] |
  if fuma_sources(map(if type=="array" then "путь" elif type=="object" and has("expr") then "сборка" else "нет" end))
  then {options:unique} else null end;

# Разрешаем только запрошенную часть сборки, в области видимости её создания.
def resolve_argument($env;$keys):
  if type=="array" and .[0]=="переменная" then
    $env[.[1]] as $saved |
    if ($keys|length)==0 or $saved==null then $saved
    else [$saved|origin_options|
      if type=="array" then .+$keys
      elif .==null then null
      else .scope as $scope | .expr|resolve_argument($scope;$keys) end] |
      if ($saved|type)=="object" and ($saved|has("options")) then merged_options else .[0] end end
  elif guarded_shape!=null then null
  elif type=="array" and .[0]=="если" then
    [.[2:4][]|resolve_argument($env;$keys)]|merged_options
  elif static_path then . as $read | .[1]|resolve_argument($env;$read[2:]+$keys)
  elif $keys==[] then
    if type=="object" or mapped_position or (type=="array" and (.[0]|IN("массив","соединить-массивы"))) then
      {expr:.,scope:(reduce (..|arrays|select(.[0]=="переменная")|.[1]|strings) as $name
        ({}; .[$name]=$env[$name]))}
    else null end
  elif type=="object" and ($keys[0]|type)=="string" and has($keys[0]) then
    .[$keys[0]]|resolve_argument($env;$keys[1:])
  elif type=="array" and .[0]=="массив" and ($keys[0]|type)=="number" and $keys[0]+1<length then
    .[$keys[0]+1]|resolve_argument($env;$keys[1:])
  else null end;

def reference_origin($env):
  if static_path or (type=="array" and .[0]=="переменная") then resolve_argument($env;[]) else null end;
def origin($env):
  reference_origin($env) | if type=="array" then . else null end;
# Обе проверки используют область видимости на момент создания каждой связки.
def binding_origins:
  reduce ."переменные"[]? as $v ({"вход":[]};
    . as $env | .[$v."имя"]=($v."значение"|resolve_argument($env;[])));

# Вход графа области требования. Неизвестный адрес отличается от корня глубины 0.
def source_depth: if .==null then -1 else length end;

# Равенство полей при построении конкретного массива в данном выражении.
# Путь указывает на конструктор, включая ветвь условия или аргумент вызова.
def equal_fields:
  def groups($env;$prefix):
    ([],paths(arrays)) as $p | getpath($p) | arrays | select(.[0]=="массив") |
    [.[1:] | to_entries[] | (.value|origin($env)) as $source |
      select($source!=null) | {index:.key,source:$source}] |
    group_by(.source)[] | select(length>1) |
    {at:($prefix+$p),fields:map(.index)};
  if ."схема"!="fuma.граф-JSON.2" then error("Нужен граф FUMA") else
    ."результат" as $result |
    reduce (."переменные"//[]|to_entries[]) as $v
      ({env:{"вход":[-1]},facts:[]};
       .env as $env | $v.value."значение" as $expr |
       .facts+=[$expr|groups($env;["переменные",$v.key,"значение"])] |
       .env[$v.value."имя"]=(($expr|origin($env))//[$v.key])) |
    .env as $env | .facts+[$result|groups($env;["результат"])]
  end;

# Адрес относительно всего файла. Обходим только выражения графа.
# END TYPE CORE
def call_paths:
  def graphs:
    if ."схема"=="fuma.граф-JSON.2" then []
    elif ."схема"=="fum.определение-оператора.2" then
      (."шаги"|keys_unsorted[]|["шаги",.,"аргументы","граф"]),
      ((."определения"//[])|keys_unsorted[]|["определения",.,"граф"])
    else error("Неизвестная схема исходника") end;
  graphs as $g | getpath($g) |
  if ."схема"!="fuma.граф-JSON.2" then error("Неизвестная схема графа") else
    (["результат"],((."переменные"//[])|keys_unsorted[]|["переменные",.,"значение"])) as $p |
    getpath($p) | ([],paths(arrays)) as $q | getpath($q) | arrays |
    select(.[0]=="вызвать") |
    if length==5 then $g+$p+$q else error("Форма вызова") end
  end;

def find_call($name;$version):
  call_paths as $p | getpath($p) |
  select(.[2]==$name and .[3]==$version) | [$p,.[1]];

def read_call($p;$name;$version):
  if any(find_call($name;$version); .[0]==$p) then
    getpath($p) as $v | ($v|fuma_text) as $t |
    if ($t|fuma_read)==$v then $t else error("Потеря выражения") end
  else error("Нет вызова по этому адресу") end;

# Строка индекса хранит точную версию и путь. Выражение раскрываем по запросу.
def call_rows($file):
  call_paths as $p | getpath($p) |
  {target:.[2:4],file:$file,path:$p,site:.[1]};

def calls_for($target;$detail):
  . as $doc | call_rows(input_filename) |
  select(.target==$target) |
  if $detail then
    .path as $p | [.file,$p,($doc|read_call($p;$target[0];$target[1]))]
  else [.file,.path,.site] end;

# Номера относятся только к сохранённому списку одного запроса, начиная с нуля.
def select_calls($indices):
  . as $rows |
  if ($indices|type)!="array" or ($rows|type)!="array" then error("Нужны списки")
  elif any($indices[]; (exact_safe_integer|not) or .<0 or .>=($rows|length))
  then error("Номер вне списка")
  else [$indices[] as $i | $rows[$i][2]] end;

# Свободные имена с учётом параметра отображения.
def call_refs($bound):
  if type=="object" then .[]|call_refs($bound)
  elif type!="array" then empty
  elif .[0]=="переменная" then .[1] | select(fuma_free_name([.,$bound]))
  elif (.[0]|IN("отобразить","преобразовать-дерево")) then
    .[2] as $x | (.[1]|call_refs($bound)),(.[3]|call_refs($bound+[$x]))
  elif (.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) then
    .[3:5] as $locals |
    (.[1],.[2] | call_refs($bound)), (.[5]|call_refs($bound+$locals))
  elif .[0]=="обойти-множество-целых" then
    .[4:6] as $locals |
    (.[1],.[3] | call_refs($bound)), (.[6]|call_refs($bound+$locals))
  else .[1:][]|call_refs($bound) end;

# Привязки в порядке определения, условия и параметры снаружи внутрь, вызов.
def call_context($p;$name;$version):
  def text_exact:
    . as $v | fuma_text | if fuma_read==$v then . else error("Потеря контекста") end;
  read_call($p;$name;$version) as $text |
  . as $doc | ($p|index("переменные")//index("результат")) as $i |
  getpath($p[:$i]) as $g | ($g."переменные"//[]) as $vars |
  (if $p[$i]=="переменные" then $p[$i+1] else ($vars|length) end) as $end |
  reduce range($i+1;($p|length)) as $j
    ({bound:["вход"],refs:[],frames:[]};
      ($doc|getpath($p[:$j])) as $v |
      if ($v|type)!="array" then .
      elif ($v[0]|IN("свернуть-массив","свернуть-массивы-дерева")) and $p[$j]==5 then
        .bound as $b | .refs+=[($v[1],$v[2])|call_refs($b)] |
        .bound+=$v[3:5] |
        .frames+=[[$v[0],($v[1]|text_exact),($v[2]|text_exact),$v[3],$v[4]]]
      elif $v[0]=="обойти-множество-целых" and $p[$j]==6 then
        .bound as $b | .refs+=[($v[1],$v[3])|call_refs($b)] |
        .bound+=$v[4:6] |
        .frames+=[[$v[0],($v[1]|text_exact),$v[2],($v[3]|text_exact),$v[4],$v[5]]]
      elif ($v[0]=="если" and ($p[$j]==2 or $p[$j]==3)) or
           (($v[0]|IN("отобразить","преобразовать-дерево")) and $p[$j]==3) then
        .bound as $b | .refs+=[$v[1]|call_refs($b)] |
        if $v[0]=="преобразовать-дерево" then .bound+=[$v[2]] | .frames+=[[$v[0],$v[2],($v[1]|text_exact)]]
        elif $v[0]=="отобразить" then .bound+=[$v[2]] | .frames+=[[$v[2],($v[1]|text_exact)]]
        else .frames+=[[$p[$j],($v[1]|text_exact)]] end
      else . end) |
  .bound as $b | .refs+=[$doc|getpath($p)|call_refs($b)] | .defs=[] |
  reduce range($end-1;-1;-1) as $j (.;
    $vars[$j] as $v | $v."имя" as $n |
    if (.refs|index($n))==null then . else
      .refs=((.refs-[$n])+[$v."значение"|call_refs(["вход"])]|unique) |
      .defs=[[$n,($v."значение"|text_exact)]]+.defs end) |
  if .refs==[] then [.defs,.frames,$text] else error("Нет привязки: "+(.refs|join(","))) end;

def context_for($target):
  . as $doc | call_rows(input_filename) |
  select(.target==$target) | .path as $p |
  [.file,$p,($doc|call_context($p;$target[0];$target[1]))];

# Только предварительный просмотр. Оба снимка — [имя файла, исходный текст].
def preview_index($saved;$edit):
  def index_number:
    exact_safe_integer and .>=0;
  if .!=$saved or type!="array" or length!=2 or
     (.[0]|type)!="string" or .[0]=="" or (.[1]|type)!="string"
  then error("Сменился снимок") else .[1]|fromjson end |
  if ($edit|type)!="array" or ($edit|length)!=5 then error("Форма правки") else . end |
  $edit as [$p,$target,$rel,$old,$new] |
  if ($rel|type)!="array" or ($rel|length)==0 or
     (all(($rel[],$old,$new);index_number)|not) or $old==$new or
     ($target|type)!="array" or ($target|length)!=2
  then error("Нужна замена индекса") else . end |
  if any(find_call($target[0];$target[1]); .[0]==$p) then .
  else error("Нет выбранного вызова") end |
  ($p+[4]) as $arg |
  . as $doc |
  if any(range(0;($rel|length)); . as $i |
    ($doc|getpath($arg+$rel[:$i])) as $base |
    ($base|type)!="array" or $base[0]=="вызвать" or $rel[$i]>=($base|length))
  then error("Выход за границу аргумента") else . end |
  getpath($arg+$rel[:-1]) as $node |
  if ($node|type)!="array" or $node[0]!="путь" or $rel[-1]<2 or $node[$rel[-1]]!=$old
  then error("Не совпало поле пути") else setpath($arg+$rel;$new) end;

# Выбор по имени метода допускает только один вызов на снимке.
def preview_call($saved;$command):
  if .!=$saved then error("Сменился снимок")
  elif ($command|type)!="array" or ($command|length)!=5 then error("Форма команды")
  else . end |
  $command as [$target,$method,$rel,$old,$new] |
  if ($target|type)!="array" or ($target|length)!=2 or ($method|type)!="string"
  then error("Нужны цель и метод") else . end |
  [.[1]|fromjson|find_call($target[0];$target[1])|select(.[1]==$method)|.[0]] as $paths |
  if ($paths|length)!=1 then error("Нужен единственный вызов")
  else preview_index($saved;[$paths[0],$target,$rel,$old,$new]) end;

# Обход от проверенного адреса связки. Имя null обозначает результат графа.
def binding_uses_at($p;$follow):
  getpath($p[:-3]) as $g | $g."переменные" as $vars |
  $vars[$p[-2]]."имя" as $name |
  ([$vars[$p[-2]+1:][]|[."имя",."значение"]]+[[null,$g."результат"]]) |
  reduce .[] as $row ({active:{($name):true},uses:[]};
    .active as $seen |
    any($row[1]|call_refs([]); $seen[.]==true) as $hit |
    if $hit then .uses+=[$row] else . end |
    if $row[0]!=null then .active[$row[0]]=($follow and $hit) else . end) |
  [$name,.uses];

def call_uses($p;$follow):
  if $p[-3]!="переменные" or $p[-1]!="значение" or
     (any(call_paths; .==$p)|not) then error("Нужен вызов в отдельной связке") else . end |
  binding_uses_at($p;$follow) | .[1][][1] |= fuma_text;

def call_consumers($p): call_uses($p;false);
def call_descendants($p): call_uses($p;true);

# Каталог для выбора связки. Внешние входы также остаются в списке ссылок.
def binding_catalog:
  if (."шаги"|type)!="array" or (."шаги"|length)!=1
  then error("Нужен один шаг") else ."шаги"[0]."аргументы"."граф"."переменные" end |
  if type!="array" then error("Нужен массив связок") else . end |
  if any(.[]; ."имя"=="вход") then error("Нельзя переопределять вход") else . end |
  if length!=(map(."имя")|unique|length) then error("Неоднозначные имена") else . end |
  map(
    if (."имя"|type)!="string" or ."имя"=="" or (has("значение")|not)
       or (."значение"|type=="array" and (.[0]|type)!="string") then error("Нужны имя и выражение")
    elif has("описание") and (."описание"|type)!="string" then error("Описание должно быть строкой")
    else {"имя":."имя","операция":(."значение"|if type=="array" then .[0] elif type=="object" then "объект" else "литерал" end),
          "ссылки":([."значение"|call_refs([])]|unique)}
         + (if has("описание") then {"описание":."описание"} else {} end)
    end);

# Именованная связка единственного шага. Исполнение проверяется отдельно.
def binding_path($name):
  if (."шаги"|length)!=1 or ($name|type)!="string" then error("Нужен один шаг и имя") else . end |
  ["шаги",0,"аргументы","граф","переменные"] as $p |
  [getpath($p)|to_entries[]|select(.value."имя"==$name)|.key] as $hits |
  if ($hits|length)!=1 then error("Нужна единственная связка") else $p+[$hits[0],"значение"] end;

def binding_impact($name):
  binding_catalog as $catalog |
  binding_path($name) as $p |
  (binding_uses_at($p;true) | .[1] | map(.[0])) as $uses |
  {"прямые":[$catalog[]|select(."ссылки"|index($name))|."имя"],
   "зависимые":($uses - [null]),"результат":($uses|index(null)!=null)};

def binding_inputs($name):
  binding_path($name) as $p |
  reduce (getpath($p[:-2])[:($p[-2]+1)]|reverse[]) as $v
    ({refs:[$name],vars:[]};
     if (.refs|index($v."имя"))!=null then
       .refs=((.refs-[$v."имя"])+[$v."значение"|call_refs([])]|unique) |
       .vars=[$v]+.vars else . end) | .vars;

# Частичный вывод для выражений графа. null означает отсутствие сведений.
# BEGIN TYPE CORE
# Один обход для открытой формы и для проверки замкнутости листьев.
def valid_shape(leaf):
  def visit:
    if type!="array" then leaf else
      (.[1]|type=="array") as $list |
      (.[0]|if type=="string" then . else "" end) as $tag |
      fuma_shape_traversal([$tag,length==2,$list,(.[1]|type=="object"),
        ($tag=="варианты-массива" and fuma_valid_array_variants([length==2,$list,
          ($list and (.[1]|length)>0),($list and all(.[1][];type=="array"))]))]) as $mode |
      if $mode=="варианты" then all(.[1][][];visit)
      elif $mode=="поля" or $mode=="позиции" then all(.[1][];visit)
      else false end
    end;
  visit;
def valid_shape: valid_shape(true);
def has_length_kind:
  valid_shape and
  fuma_length_kind([
    (if type=="string" then . else "" end),
    (if type=="array" and (.[0]|type)=="string" then .[0] else "" end),
    (type=="object" and has("positions"))
  ]);

def scalar_kind:
  type=="string" and fuma_is_scalar(.);
def scalar_union:
  type=="object" and keys==["одинИз"] and
  (."одинИз"|type=="array" and all(.[];type=="string") and fuma_scalar_alternatives([fuma_scalar_names,.]));
def alternatives: if scalar_union then ."одинИз"[] else . end;
def scalar_mask:
  fuma_scalar_membership([fuma_scalar_names,[.[]|alternatives]]);
def mask_kind:
  fuma_restore_mask([.,fuma_scalar_names,[]])[-1];

# Граф получает только длины. Исходные типы с происхождением остаются без преобразований.
def forms_by_length($n;$yes):
  fuma_length_mask([$n,$yes,map(length)]) as $mask |
  [range(length) as $i | select($mask[$i]) | .[$i]];
def array_shapes:
  if type!="array" then error("Ожидался тип массива")
  elif (valid_shape|not) then error("Некорректная форма массива")
  elif .[0]=="массив" then .[1]
  elif .[0]=="варианты-массива" then .[1][]
  else error("Неизвестная форма массива") end;

# Для прямого чтения храним множество возможных путей от корня входа.
def at_position($i):
  . as $parent | (.positions[$i|tostring] // .element // "любое") as $child |
  if .originPaths==null then $child
  else fuma_paths([.originPaths,$i]) as $paths |
    if $child=="любое" then {parameter:true,originPaths:$paths}
    elif ($child|type)=="object" and ($child|has("minimum")) then $child+{originPaths:$paths}
    else $child end end;
def merge_origins:
  if length==1 then .[0]
  elif all(.[];type=="object" and has("originPaths")) and (map(del(.originPaths))|unique|length)==1
  then fuma_union([.[0].originPaths,[.[1:][]|.originPaths[]]]) as $group |
    .[0]+{originPaths:([fuma_first([$group[0]|to_entries[]|[.key,$group[1][.key],.value]])[][]]|sort)}
  else null end;
def join_arrays:
  [ .[]|array_shapes ] | unique | sort_by(length) |
  . as $shapes |
  if all(range(0; (.[-1]|length)); . as $i |
    [$shapes[] | select(length>$i) | .[$i]] | unique |
    length==1 or (merge_origins!=null) or
    (all(.[];type=="object" and (del(.originPaths)|keys)==["columns","minimum","positions"] and (.columns|length)>0) and
      (map(del(.minimum,.positions,.originPaths))|unique|length)==1) or
    (all(.[]; type=="array" and (.[0]|IN("массив","варианты-массива"))) and
      (join_arrays | type=="array")))
  then ["варианты-массива",$shapes]
  else error("Разные типы общей позиции ветвей") end;

def combine_positions:
  unique |
  if length==1 then .[0] else
    map(if scalar_kind or scalar_union then "скаляр"
        elif type=="array" and (.[0]|IN("массив","варианты-массива")) then "массив"
        else "прочее" end) as $classes |
    fuma_position_mode([$classes]) as $mode |
    if $mode=="маска" then scalar_mask | mask_kind
    elif $mode=="варианты" then join_arrays
    else merge_origins // error("Разные типы в диапазоне индекса") end
  end;

# Для массива решение узла равно локальному допуску И допуску всех детей.
def fixed_node(leaf;children):
  if type=="array" and length==2 and (.[0]|type)=="string" and (.[1]|type)=="array"
  then fuma_fixed([false,.[0],(.[1]|children)])
  else fuma_fixed([leaf,"",[]]) end;
def fixed_node(children): fixed_node(scalar_kind;children);
def fixed_nodes(nodes;leaf): all(nodes;fixed_node(leaf;[]));
def fixed_nodes(nodes): fixed_nodes(nodes;scalar_kind);
def fixed_kind(leaf):
  if fuma_fixed_stream then fixed_nodes(recurse(arrays | .[1] | arrays | .[]);leaf)
  else fixed_node(leaf;map(fixed_kind(leaf))) end;
def fixed_kind: fixed_kind(scalar_kind);

def vector_kind($input_rule; allowed):
  type=="object" and fuma_scalar_vector([
    keys==["element","minimum","positions"],
    (if (.minimum|exact_safe_integer and fabs<9007199254740991) then .minimum else -1 end),
    .positions=={}, (.element|allowed), $input_rule]);
def scalar_vector($input_rule): vector_kind($input_rule;scalar_kind);
# Один обход фиксированных позиций для вектора на любой глубине.
def result_vector:
  if type=="object" and has("element") then vector_kind(false;fixed_kind(scalar_kind or scalar_union or result_vector))
  else false end;

# Гарантия длины покрывает требование, когда содержит весь отрезок от нуля.
def covers_length($required):
  exact_safe_integer and ($required|exact_safe_integer) and
  fuma_range_contains([0,$required,0,.]);

def closed_kind:
  valid_shape(scalar_kind or scalar_union or result_vector);

# Первый вектор фактический, второй требуемый. Отсутствующий уровень
# обозначен числом −1, чтобы отличить его от нулевой границы.
def vector_layers($a;$b):
  def layers: [recurse(objects | select(has("element")) | .element)];
  ($a|layers) as $x | ($b|layers) as $y |
  {leaf:$x[-1],required:$y[-1],same:($x[-1]==$y[-1]),depth:(($x|length)==($y|length)),
   pairs:[range(0;([$x,$y]|map(length)|max)-1) as $i |
     [($x[$i]|objects|.minimum) // -1, ($y[$i]|objects|.minimum) // -1]]};

def accepts_result($actual):
  # Проверяем оба дерева один раз до сравнения их частей.
  def matches($actual):
    if scalar_union then
      ($actual | type=="string" or scalar_union) and
      fuma_accept_variants([([.]|scalar_mask), ([$actual]|scalar_mask)])
    elif .==$actual then true
    elif ($actual|type=="array" and .[0]=="варианты-массива") then ($actual[1]|length>0) and (. as $expected | all($actual[1][]; . as $row | $expected | matches(["массив",$row])))
    elif result_vector and ($actual|result_vector) then
      (vector_layers($actual;.) | .pairs | map(select(all(.[]; .>=0)))) as $pairs | [$pairs[] | "element"] as $path | fuma_vector_fits([(getpath($path)|matches($actual|getpath($path))),$pairs])
    elif result_vector and ($actual|type)=="array" and $actual[0]=="массив" then
      .element as $kind | .minimum as $n | ($actual[1]|length|covers_length($n)) and
      all($actual[1][]; . as $item | $kind|matches($item))
    elif type=="array" and .[0]=="объект" and ($actual|type)=="array" and $actual[0]=="объект" then
      .[1] as $fields | ($fields|keys)==($actual[1]|keys) and
        all($fields|keys[]; . as $key | $fields[$key]|matches($actual[1][$key]))
    elif type=="array" and (.[0]|IN("массив","варианты-массива")) and ($actual|type)=="array" and $actual[0]=="массив" then
      any(array_shapes; . as $shape | length==($actual[1]|length) and
        all(range(0;length); . as $i | $shape[$i]|matches($actual[1][$i])))
    else false end;
  closed_kind and ($actual|closed_kind) and matches($actual);

def bounded_integer: type=="object" and has("lower") and has("upper");
# Граф собирает маски от нулевого префикса до полной суммы.
def sum_prefix_types:
  map(if bounded_integer then "целое" else . end |
    if scalar_kind or scalar_union then [.]|scalar_mask
    else error("Неверный тип слагаемого") end) |
  fuma_sum_masks(.) |
  if length==0 then error("Неверный тип слагаемого") else map(mask_kind) end;

def int64_key:
  if type!="number" then null
  elif exact_safe_integer then floor|tostring
  elif ("9007199254740993"|fromjson|tostring)=="9007199254740993" then tostring
  else null end |
  if .==null then null else
    explode | fuma_int64_literal(.) | if .[0] then .[1] else null end
  end;

# Выражение уже проверено. Границы действуют при успешном вычислении.
def integer_range($env):
  if exact_safe_integer and fabs<9007199254740991 then {lower:.,upper:.}
  elif type!="array" then null
  elif .[0]=="сложить" and length==3 and .[2]==1 then
    (.[1]|integer_range($env)) as $r |
    if $r!=null and
       all(($r.lower,$r.upper); exact_safe_integer) and
       fuma_can_increment([$r.lower,$r.upper])
    then fuma_subtract_bounds([$r.lower,$r.upper,-1]) | {lower:.[0],upper:.[1]}
    else null end
  elif .[0]=="вычесть" and length==3 and
       all(.[1:][]; type=="array" and length==4 and .[0]=="если") and
       .[1][1]==.[2][1] then
    # Одно чистое условие выбирает обе левые или обе правые ветви.
    [.[1][2],.[2][2],.[1][3],.[2][3]] |
    if all(.[]; exact_safe_integer and .>=0 and .<9007199254740991)
    then fuma_paired_differences(.) | {lower:.[0],upper:.[1]}
    else null end
  elif .[0]=="побитовое-и" and length==3 then
    [.[1:][] | integer_range($env) |
      if all((.lower,.upper); exact_safe_integer and fabs<9007199254740991)
      then .lower,.upper else -1,-1 end] |
    fuma_and_bound(.) | if .<0 then null else {lower:0,upper:.} end
  elif .[0]=="если" and .[2]== -1 and
       (try ((.[1][1][1]|type)=="string" and (.[3][1][2]|type)=="number" and
         .[3][1][2]<9007199254740991 and (.[3][1][2]|exact_safe_integer) and
         fuma_guard([.,.[1][1][1],.[3][1][2]])) catch false) then
    {lower:-1,upper:(.[3][1][2]-1),nonnegative:0}
  elif .[0]=="вычесть" and (.[2]|type)=="number" and .[2]>=0 and .[2]<9007199254740991 and (.[2]|exact_safe_integer) then
    .[2] as $k | (.[1]|integer_range($env)) as $r |
    if $r!=null and $r.lower>=0 and $r.upper<9007199254740991 then
      fuma_subtract_bounds([$r.lower,$r.upper,$k]) | {lower:.[0],upper:.[1]}
    else null end
  elif .[0]=="если" and .[2]==-1 and (.[1]|type)=="array" and .[1][0]=="меньше" then
    # Только для сравнения сохраняем литерал целиком до проверки ключа Int64.
    (.[1][1:3] | map(if type=="number" then {lower:.,upper:.}
                      else integer_range($env) end)) as [$l,$r] |
    (.[3]|integer_range($env)) as $other |
    ([$l.lower,$l.upper,$r.lower,$r.upper] |
      # Все четыре ключа должны использовать одно и то же вложение порядка.
      if all(.[]; exact_safe_integer) then map([.,0,0]) else map(int64_key) end |
      if any(.[]; .==null) then [false,false] else fuma_compare_int64_bounds(.) end
    ) as [$always,$never] |
    if $always then {lower:-1,upper:-1}
    elif $never then $other
    elif $other!=null and $other.lower>=0 then {lower:-1,upper:$other.upper,nonnegative:$other.lower}
    else null end
  elif .[0]=="длина" and (.[1]|type)=="array" and .[1][0]=="переменная" then
    .[1][1] as $name | $env[$name] |
    if type=="array" and .[0]=="массив" then
      (.[1]|length) as $n | {lower:$n,upper:$n,lengthOf:$name}
    else null end
  elif .[0]=="переменная" then $env[.[1]] | if bounded_integer then . else null end
  elif .[0]=="потребовать-диапазон" and (.[2]|type)=="number" and (.[3]|type)=="number" then
    if .[2]>.[3] then error("Пустой диапазон") else {lower:.[2],upper:.[3]} end
  else null end;

def tail_info($defs):
  if type=="array" and .[0]=="если" and .[2]==-1 and (.[1]|type)=="array" and
     .[1][0]=="меньше" and (.[1][1]|type)=="array" and .[1][1][0]=="переменная" and
     (.[1][2]|type)=="number" and .[1][2]>=1 and .[1][2]<9007199254740991 and (.[1][2]|exact_safe_integer) then
    .[1][1] as $n | $defs[$n[1]] as $len |
    if ($len|type)=="array" and $len[0]=="длина" and ($len[1]|type)=="array" and $len[1][0]=="переменная" and
       (.[3]==["вычесть",$n,1] or ((.[3]|type)=="array" and .[3][0]=="если" and .[3][2]==-1 and .[3][3]==["вычесть",$n,1]))
    then {tailOf:$len[1][1],window:.[1][2]} else null end
  else null end;


# Для раскрытия имени нужна длина конкретной переменной.
def length_test($named):
  def operand:
    if type=="number" then "число"
    elif ($named|not) and type=="array" and length==2 and .[0]=="переменная" and
         (.[1]|type)=="string" then "переменная"
    elif type=="array" and length==2 and .[0]=="длина" and
      (($named|not) or ((.[1]|type)=="array" and (.[1]|length)==2 and
       .[1][0]=="переменная" and (.[1][1]|type)=="string")) then
      if ($named|not) and (.[1]|type)=="array" and .[1][0]=="путь" then "длина-поля" else "длина" end
    else "" end;
  if type=="array" and length==3 and (.[0]|type)=="string" then
    fuma_length_order([.[0],(.[1]|operand),(.[2]|operand)]) as $order |
    if $order=="прямой" then . elif $order=="обратный" then [.[0],.[2],.[1]] else null end
  else null end;
def environment_for($rules):
  if $rules==[] then {"вход":"любое"} else
    reduce $rules[] as $r ({};
      setpath(["вход"]+[$r.path[] | "positions",tostring];
        if $r.kind=="массив" then ($r|del(.path,.kind))+{positions:{}}
        elif $r.kind=="объект" then {fields:$r.fields,positions:($r.fields|map({key:.,value:"любое"})|from_entries)}
        elif ($r|has("upper")) then {lower:$r.lower,upper:$r.upper}
        else $r.kind end))
  end;
def merge_array_rules:
  ([.[].whenLength[]?]|unique) as $sizes |
  ([.[].columns[]? | .size as $n |
    select(((.kind // "целое")=="целое" and ($sizes|index($n))!=null and fuma_index([.index,.index,$n]))|not)]|unique) as $columns |
  (max_by(.minimum)|del(.whenLength,.shapes,.nested,.suffix,.columns)) +
  (if any(.[];has("suffix")) then {suffix:([.[].suffix[]?]|unique)} else {} end) +
  (if any(.[];has("nested")) then {nested:([.[].nested[]?]|unique)} else {} end) +
  (if any(.[];has("shapes")) then {shapes:([.[].shapes[]?]|unique)} else {} end) +
  ([.[] | select(has("element")) | .element] as $items |
   if $items==[] then {}
   elif all($items[];type=="object" and keys==["minimum","positions"]) then
     {element:{minimum:($items|map(.minimum)|max),
       positions:([$items[].positions|to_entries[]]|group_by(.key)|map(
         (if any(.[];.value!="с-длиной") and all(.[];.value|has_length_kind)
          then map(select(.value!="с-длиной")) else . end) |
         if fuma_uniform([.[0].value,map(.value)]) then .[0]
         else error("Несовместимые типы позиции элемента") end)|from_entries)}}
   elif $items[0]!=null and fuma_uniform([$items[0],$items]) then {element:$items[0]}
   else error("Несовместимые типы элементов массива") end) +
  (if $sizes==[] then {} else {whenLength:$sizes} end) +
  (if $columns==[] then {} else {columns:$columns} end);

def nested_array($n;$i):
  (.orEmpty // false) as $optional |
  .fromInput as $source |
  ([{path:[],kind:"массив",minimum:0},(.nested[]?|select(.outer==$n and .index==$i)|.rule)] |
   group_by(.path) | map(merge_array_rules) | environment_for(.)["вход"]) +
   (if $source==null then {} else {fromInput:($source+[{size:$n,index:$i}])} + (if $optional then {orEmpty:true} else {} end) end);

def branch_fact($yes):
  fuma_implication([$yes,(.[2,3] |
    if type=="array" and length==1 and (.[0]|type)=="string" then .[0] else "" end)]);
# Равенство двух массивов доказывает каждую длину только при совпадении всех признаков.
def length_group:
  type=="array" and length==3 and .[0]=="равно" and
  all(.[1:][]; type=="array" and .[0]=="массив") and
  fuma_length_group([(.[1][1:]|map(length_test(true)!=null)),(.[2][1:]|map(.==["истина"]))]);
# Равенство массивов доказывает равенство соответствующих позиций только в истинной ветви.
def length_facts:
  if length_group then [.[1][1:][] | length_test(true)]
  elif type=="array" and length==3 and .[0]=="равно" and
       all(.[1:][]; type=="array" and .[0]=="массив") and (.[1]|length)==(.[2]|length) then
    [range(1;.[1]|length) as $i | ["равно",.[1][$i],.[2][$i]] | length_test(true) | select(.!=null)]
  else [] end;
def fits_interface($kind;$position):
  valid_shape and
  fuma_type_match([$kind,({string:"строка",array:"массив",object:"объект"}[type] // ""),
    (if type=="string" then . elif type=="array" and (.[0]|type)=="string" then .[0] else "" end),
    (if type=="object" then [has("fields"),has("minimum"),has("element")] else [false,false,false] end),
    $position]);
def fits_interface($kind): fits_interface($kind;false);

def branch_environment($env;$yes):
  length_facts as $facts |
  if $facts!=[] then
    if $yes then reduce $facts[] as $test ($env; . as $scope | $test|branch_environment($scope;true))
    else $env end
  else
  if type=="array" and length==4 and .[0]=="если" and (.[1]|length_test(true)) then
    branch_fact($yes) as $fact |
    if $fact=="?" then $env else .[1]|branch_environment($env;$fact=="да") end
  else
  if type=="array" and length==3 and .[0]=="равно" and
     (.[1]==["массив"] or .[2]==["массив"]) then
    (if .[1]==["массив"] then .[2] else .[1] end) as $v |
    if ($v|type)=="array" and $v[0]=="переменная" and
       ($env[$v[1]]|type)=="array" and $env[$v[1]][0]=="варианты-массива"
    then ["равно",["длина",$v],0] else . end
  else . end |
  (length_test(false) // .) |
  . as $test |
  ($env | with_entries(.key as $name | .value |= ((strings | fuma_single_kind([.,
    fuma_kind_branches([$name,{"условие":$test},$yes,[true,true,true,true,true,true]])])) // .))) as $env |
  # Передаём правилу FUMA точную ссылку и привязываем ответ к существующей позиции.
  (if $yes and ($test|type)=="array" then
    reduce ([$test[1],(try $test[1][1] catch null),(try $test[2][1] catch null)][] |
      select(static_path and (.[1]|type)=="array" and .[1][0]=="переменная" and
             (.[1]|length)==2 and (.[1][1]|type)=="string" and all(.[2:][];type=="number"))) as $path
      ($env; . as $scope | ([$path[1][1]]+[$path[2:][] | 1,.]) as $at |
       if (try getpath($at) catch null)=="любое" and all(range(1;$at|length;2); . as $end |
            $scope|getpath($at[:$end])|type=="array" and .[0]=="массив") then
         setpath($at;fuma_single_kind(["любое",fuma_kind_branches([$path[1][1],
           {"условие":$test,"ссылка":$path},$yes,[true,true,true,true,true,true]])]))
       else . end)
   else $env end) as $env |
  # Фиксированная позиция получает ту же гипотезу, что и именованный вектор.
  if type=="array" and length==3 and .[0]=="равно" and (.[2]|exact_safe_integer) and
     (.[1]|type)=="array" and .[1][0]=="длина" and (.[1][1]|static_path) and
     (.[1][1][1]|type)=="array" and .[1][1][1][0]=="переменная" and
     all(.[1][1][2:][];type=="number") then
    .[1][1] as $path |
    ([$path[1][1]]+[$path[2:][] | 1,.]) as $at |
    (try ($env|getpath($at)) catch null) as $source |
    if ($source|result_vector) and all(range(1; $at|length; 2); . as $end |
         $env|getpath($at[:$end])|type=="array" and .[0]=="массив") then
      (["равно",["длина",["переменная","поле"]],$test[2]] |
        branch_environment({"поле":$source};$yes)) as $scope |
      $env|setpath($at;$scope."поле")
    else $env end
  elif $yes and type=="array" and length==3 and .[0]=="равно" and
     (.[1]|type)=="array" and .[1][0]=="длина" and (.[1][1]|static_path) and
     (.[1][1][1]|type)=="array" and .[1][1][1][0]=="переменная" and
     all(.[1][1][2:][];type=="string") then
    .[1][1] as $path | (.[2]|integer_range($env)) as $r |
    ([$path[1][1]]+[$path[2:][] | "positions",.]) as $at |
    (try ($env|getpath($at)) catch null) as $source |
    if ($source|type)=="object" and ($source.minimum|exact_safe_integer) and
       ($r|bounded_integer) and $r.lower>$source.minimum
    then $env|setpath($at+["minimum"];$r.lower) else $env end
  elif ($yes|not) and type=="array" and .[0]=="равно" and (.[2]|type)=="array" then
    $env | with_entries(
      if (.value|type)=="object" and .value.checked==true and
         (.value.bounds as $bounds |
          fuma_strict_index_bound([$test[1],$test[2],["переменная",$bounds.index],
            ["переменная",$bounds.size],["длина",["переменная",$bounds.array]]] | map(tojson)))
      then .value.strictIndex=true else . end)
  elif type=="array" and .[0]=="равно" and (.[2]|type)=="number" and
     (.[2]|exact_safe_integer) then
    .[2] as $n | (.[1]|integer_range($env)) as $r |
    (if (.[1]|type)=="array" and .[1][0]=="длина" and (.[1][1]|type)=="array" and
        .[1][1][0]=="переменная" then .[1][1][1] else null end) as $name |
    (if (.[1]|type)=="array" and .[1][0]=="переменная" then $env[.[1][1]] else null end) as $code |
    (if ($code|type)=="object" then $code else {} end) as $facts |
    fuma_code_refinement([$yes,$n,($facts|bounded_integer),($facts.lower // 0),($facts.upper // 0),
      ($facts.tagOf!=null),($facts.tag==$n),
      ($name!=null and ($env[$name]|type)=="object" and
       $env[$name].minimum==0 and $env[$name].element!=null)]) as $mode |
    if $mode=="диапазон" then
      $env | .[$test[1][1]].lower=($code.nonnegative // 0) | . + ($code.selected // {})
    elif $mode=="метка" then
      $env | .[$code.tagOf]=$code.other |
      if $code.bounds!=null then .[$test[1][1]].checked=true else . end
    elif $mode=="непустой" then
      $env | .[$name].minimum=1
    elif $name!=null and ($env[$name]|type)=="object" and
         ($env[$name].minimum|exact_safe_integer and fabs<9007199254740991) and
         ($n|fabs)<9007199254740991 then
      $env[$name] as $source |
      fuma_length_bound([$yes,$source.minimum,$n,any($source.whenLength[]?;.==$n)]) as $bound |
      fuma_position_agreement([$bound,
        [($source.columns[]?|select(.size==$n)|[.index as $i | ($source|at_position($i)),(.kind // "целое"),.index]),
         ($source.nested[]?|select(.outer==$n)|.index as $i |
          [($source.positions[$i|tostring] // $source.element // "любое"|if fits_interface("массив") then "массив" else . end),"массив",$i])],
        $n,($source.element // "любое"),
        [($source.positions // {})|to_entries[]|[.value,fuma_position_number(.key|explode)]]]) as $mode |
      $env | if $mode=="конфликт" then error("Несовместимые типы позиции при заданной длине")
      elif $mode=="целые" then
        .[$name]={minimum:$n,positions:{},element:"целое",whenLength:[$n]}
      elif $mode=="позиции" then
        .[$name].minimum=$n |
        reduce ($source.nested[]?|select(.outer==$n)|.index) as $i (.;
          ($source.positions[$i|tostring] // $source.element // "любое") as $old |
          ($source|nested_array($n;$i)|.positions|=with_entries(
             .key as $key | (($old|objects|.positions[$key]) // null) as $a | .value as $b |
            fuma_position_minimum([($a|type=="object" and .=={minimum:.minimum,positions:{}}),
              ($b|type=="object" and keys==["minimum","positions"]),
              (($a|objects|.minimum)//0),(($b|objects|.minimum)//0)]) as $min |
            if $min == -1 then . else .value.minimum=$min end)) as $child |
          fuma_nested_length([( $old | if type=="object" then "вектор" elif type=="array" then .[0] else "нет" end),
            ($old|if type=="object" then .minimum elif type=="array" then ([array_shapes|length]|min) else 0 end),
            $child.minimum, ($child=={minimum:$child.minimum,positions:{}}),
            ($old|type=="object" and keys==["minimum","positions"]),$old==$child,
            (($old|objects|.positions)//{}),
            ((($old|objects|.positions)//{})|to_entries|map(.value=($child.positions[.key] // $child.element // "любое"))|from_entries),fuma_position_conditions([($child|keys),$child.positions]),
            ((($old|objects|.positions)//{})|to_entries|map(.value as $a | ($child.positions[.key] // $a) as $b |
              [$a==$b,($a|type=="object" and .=={minimum:.minimum,positions:{}}),($b|type=="object" and has("minimum") and has("positions")),
               (($a|objects|.minimum)//0),(($b|objects|.minimum)//0)]))]) as $action |
          .[$name].positions[$i|tostring]=(if $action=="сохранить" then $old
            elif $action=="принять" then $child elif $action=="увеличить" then $old+{minimum:$child.minimum}
            elif $action=="поднять" then $child+{minimum:$old.minimum}
            elif $action=="дополнить" then $child+{positions:($old.positions+$child.positions)}
            elif $action=="дополнить-с-подъёмом" then $child+{minimum:$old.minimum,positions:($old.positions+$child.positions)}
            else error("Не доказано уточнение вложенной формы") end)) |
        reduce ($source.columns[]?|select(.size==$n)) as $c (.; .[$name].positions[$c.index|tostring]=($c.kind // "целое"))
      else . end
    elif $name!=null and ($env[$name]|type)=="array" and $env[$name][0]=="варианты-массива" then
      ($env[$name][1]|forms_by_length($n;$yes)) as $kept |
      if ($kept|length)==0 then $env
      else $env | .[$name]=(if ($kept|length)==1 then ["массив",$kept[0]] else ["варианты-массива",$kept] end) end
    elif ($yes|not) or $r.lengthOf==null or $n<=$r.upper then $env
    else $env[$r.lengthOf] as $source |
      # Эта ветвь недостижима. Проверяем её при заявленной длине,
      # сохраняя проверку операций и индексов без выделения массива.
      if ($source|type)=="array" and $source[0]=="массив" and
         ($source[1]|length)==$r.upper and ($source[1]|unique|length)==1
      then $env | .[$r.lengthOf]={minimum:$n,positions:{},element:$source[1][0]}
      else $env end
    end
  elif ($yes|not) and type=="array" and .[0]=="меньше" and .[2]==0 and (.[1]|type)=="array" and
       .[1][0]=="переменная" and ($env[.[1][1]]|type)=="object" and $env[.[1][1]].tailOf!=null then
    .[1][1] as $name | $env | .[$name].valid=true
  elif type=="array" and .[0]=="меньше" and (.[1]|type)=="array" and .[1][0]=="переменная"
     and (.[2]|type)=="number" and ($env[.[1][1]]|bounded_integer) then
    .[1][1] as $name | .[2] as $limit | $env[$name] as $r |
    if $limit<=$r.lower or $limit>$r.upper then $env
    elif $yes then $env | .[$name].upper=($limit-1)
    elif $limit>=0 then $env | .[$name].lower=([$limit,($r.nonnegative // $limit)]|max)
    else $env | .[$name].lower=$limit end
  else $env end end end;

def matches_shape($shape):
  . as $items | length==($shape|length) and
    all(range(0;length); . as $i | $shape[$i]=="любое" or ($items[$i]|fits_interface($shape[$i];true)));

def interface_kind:
  . as $name | first($interfaces[0][] | select(."имя"==$name) | ."тип") // error("Неизвестный тип определения");

# Для общей гарантии учитываем также уточнения отдельных позиций.
def uniform_kind($kind):
  fuma_uniform([$kind, (if type=="array" then .[1]
                        else [.element,.positions[]?] end)]);

# Ограничиваем объём входа до разложения ключа на коды.
def position_number:
  (if type=="string" and length<=16 then fuma_position_number(explode) else -1 end) |
  if .<0 then error("Некорректный номер позиции") else . end;
def row_requirement:
  type=="object" and (.minimum as $bound |
  keys==["minimum","positions"] and
  ($bound|exact_safe_integer and .>=0) and (.positions|type=="object") and
  all(.positions|to_entries[];
    ((.key|try position_number catch -1) as $i | fuma_index([$i,$i,$bound])) and
    (.value|scalar_kind or .=="с-длиной" or scalar_vector(true))));
def common_vector($a;$b):
  # Сериализация проверенной фиксированной формы: арности в прямом обходе,
  # −1 для скаляра и его альтернатив, −2 для вложенного вектора, 0 для пустого массива.
  def arities: [recurse(arrays | .[1][]) |
    if type=="array" then .[1]|length elif type=="object" and has("element") then -2 else -1 end];
  # После проверки формы адреса JSON совпадают. Пустые узлы остаются в каркасе.
  def paired:
    .[0] as $a | .[1] as $b |
    fuma_join_leaves([($a | path(recurse(arrays | .[1][]) | select(type!="array"))) as $p |
      [$p,[$a|getpath($p)|alternatives],[$b|getpath($p)|alternatives]]]) as [$edits,$first] |
    # Граф FUMA назначает одинаковым спискам один слот в пределах пакета.
    reduce range(0; $edits|length) as $i ({tree:$a,types:[]};
      $first[$i] as $slot |
      (.types[$slot] // ($edits[$i][1]|scalar_mask|mask_kind)) as $kind |
      .types[$slot]=$kind | .tree |= setpath($edits[$i][0]; $kind)) | .tree;
  vector_layers($a;$b) |
  .leaf as $left | .required as $right |
  fuma_vector_leaf([.depth, (.same or ($left|accepts_result($right))),
                            (.same or ($right|accepts_result($left))),
                            ($left|arities), ($right|arities)]) as $index |
  if $index>=0 then
    fuma_vector_bounds(.pairs) as $bounds |
    ([$left,$right] | if $index==2 then paired else .[$index] end) as $leaf |
    reduce ($bounds|reverse[]) as $n ($leaf;{minimum:$n,positions:{},element:.})
  else {minimum:fuma_vector_bounds([.pairs[0]])[0],positions:{}} end;

# Привязка «общие-гарантии-позиций» к двум фиксированным формам.
def join_branch_arrays:
  . as [$a,$b] |
  if $a[0]=="массив" and $b[0]=="массив" and ($a[1]|length)==($b[1]|length) then
    [range(0; $a[1]|length) as $i |
      select($a[1][$i]!=$b[1][$i] and ($a[1][$i]|result_vector) and ($b[1][$i]|result_vector)) |
      vector_layers($a[1][$i];$b[1][$i]) | [$i,[(.leaf|tojson),(.required|tojson),.pairs]]] as $slots |
    if $slots==[] then join_arrays else
      fuma_position_bounds($slots|map(.[1])) as $answer |
      if $answer[0] then
        reduce ($answer[1]|to_entries[]) as $item (.;
          ($slots[$item.key][0]) as $i |
          (reduce ($item.value[1]|reverse[]) as $n ($item.value[0]|fromjson;{minimum:$n,positions:{},element:.})) as $v |
          .[0][1][$i]=$v | .[1][1][$i]=$v) |
        if .[0]==.[1] then .[0] else join_arrays end
      else join_arrays end
    end
  else join_arrays end;

def matches_vector($v):
  . as $item | $v | result_vector and accepts_result($item);

def accepts_elements($element):
  if $element==null then true
  elif ($element|type)=="array" and $element[0]=="массив" and ($element|closed_kind) then
    all((if type=="array" then .[1][] else (.element,.positions[]) end);
      . as $row | $element|accepts_result($row))
  elif ($element|result_vector) then
    all((if type=="array" then .[1][] else (.element,.positions[]) end);
      matches_vector($element))
  elif ($element|row_requirement) then
    all((if type=="array" then .[1][] else (.element,.positions[]) end);
      . as $row | .==$element or
      ((if type=="array" and .[0]=="массив" then (.[1]|length)
        elif result_vector then .minimum else -1 end) as $bound |
       ($bound|covers_length($element.minimum)) and
       all($element.positions|to_entries[]; (.key|position_number) as $i |
         fuma_index([$i,$i,$bound]) and
         (($row|if type=="array" then .[1][$i] else at_position($i) end) as $actual |
         if .value=="с-длиной" then ($actual|has_length_kind)
         elif (.value|scalar_vector(true)) then .value as $v | $actual|matches_vector($v)
         else $actual==.value end))))
  else uniform_kind($element) end;
# Выпущено из допуска элемента соединения. Повтор выпуска в Документация/перенос-Swift-на-FUMA.md
def uniform_fixed($kind): ($kind|closed_kind or row_requirement) and accepts_elements($kind);

def checked_element:
  .element as $kind |
  if $kind==null then "любое"
  elif accepts_elements($kind)
  then $kind else error("Неоднородные позиции массива") end;

def open_input_form:
  (strings | fuma_open_object(.)[0] // fuma_iteration_source(.)[0]) // .;

def check_input($rules;$declared):
  if ($declared|valid_shape|not) or
     ($declared|type=="object" and has("minimum") and (.minimum|covers_length(0)|not))
  then error("Некорректная форма входа") else . end |
  # Закрытый объект и вход с известными полями проверяются по одной таблице.
  (if ($declared|type)=="array" and $declared[0]=="объект"
   then {fields:($declared[1]|keys),positions:$declared[1]}
   else ($declared|open_input_form) end) as $declared |
  if ($declared|type)=="array" and $declared[0]=="варианты-массива" then
    reduce ($declared|array_shapes) as $shape (.;check_input($rules;["массив",$shape]))
  else
  reduce $rules[] as $r (.;
    if ($r.path|length)>0 then
      $r.path[0] as $i |
      ($declared |
       if type=="object" and has("fields") and ($i|type)=="string" then .positions[$i]
       elif ($i|exact_safe_integer|not) then null
       elif type=="array" and .[0]=="массив" and fuma_index([$i,$i,(.[1]|length)]) then .[1][$i]
       elif type=="object" and has("minimum") and fuma_index([$i,$i,.minimum]) then
         .positions[$i|tostring] // (if result_vector then .element else null end)
       else null end) as $child |
      try check_input([$r|.path|=.[1:]];$child)
      catch error("Контракт нарушает требование "+($r|tostring))
    else $declared as $actual |
    # Промежуточный элемент может быть открытым. Требование контракта проверяем до выборки.
    if (if $r.kind=="массив" and $r.element!=null and ($r.element|closed_kind or row_requirement|not) then false
        elif $r.kind=="массив" and ($actual|type)=="object" then
          ($actual.minimum|covers_length($r.minimum)) and
          ($actual|accepts_elements($r.element)) and
          (($r.shapes//[])-($actual.shapes//[])==[]) and (($r.whenLength//[])-($actual.whenLength//[])==[]) and
          (($r.nested//[])-($actual.nested//[])==[]) and
          all((($r.columns//[])-($actual.columns//[]))[]; . as $c |
            fuma_conditional_position([$c.size,$c.index,($c.kind // "целое"),$actual.minimum,($actual|at_position($c.index)),true])) and
          (($r.suffix//[])-($actual.suffix//[])==[])
        elif $r.kind=="массив" then ($actual|type)=="array" and $actual[0]=="массив" and ($actual[1]|length|covers_length($r.minimum))
          and ($actual|accepts_elements($r.element))
          and all($r.columns[]?; . as $c | fuma_conditional_position([$c.size,$c.index,($c.kind // "целое"),($actual[1]|length),($actual[1][$c.index] // ""),false]))
          and all($r.suffix[]?; . as $s |
            ($actual[1]|length)<$s.window or
            ($actual[1][-1-$s.back] | type=="array" and (.[0]|IN("массив","варианты-массива")) and
             all(array_shapes; length!=$s.size or .[$s.index]=="целое")))
          and all($r.shapes[]?; . as $shape | length!=($actual[1]|length) or ($actual[1]|matches_shape($shape)))
          and all($r.nested[]?; . as $guard |
            .outer!=($actual[1]|length) or
            (check_input([$guard.rule];$actual[1][$guard.index])|true))
          and (($r.whenLength // [] | index($actual[1]|length))==null or all($actual[1][];.=="целое"))
        elif $r.kind=="объект" then ($actual|type)=="object" and ($actual|has("fields")) and
          all($r.fields[]; . as $key | $actual.positions|has($key))
        elif $r.kind=="с-длиной" then ($actual|has_length_kind)
        else ($r.kind|scalar_kind) and $actual==$r.kind end) then .
    else error("Контракт нарушает требование "+($r|tostring)) end end) end;

def guarded_read:
  if type=="array" and length==4 and .[0]=="если" and
     (.[2]|type)=="array" and (.[2]|length)==3 and .[2][0]=="путь" and
     (.[2][1]|type)=="array" and (.[2][1]|length)==2 and .[2][1][0]=="переменная" and
     (.[2][1][1]|type)=="string" and (.[1]|type)=="array" and
     all((.[1][2],.[2][2]);exact_safe_integer and fabs<9007199254740991)
  then fuma_guarded_read([.[1],.[2][1][1],.[1][2],.[2][2],
    (if (.[3]|type)=="number" then "целое" elif (.[3]|type)=="string" then "строка" elif .[3]==["массив"] then "массив" else "" end)])
  else "" end;

# Может ли каждый результат этой ветви использоваться при указанной форме?
# Для пустого массива проверяем условные требования без переноса происхождения.
def within_shape($wide):
  . as $actual |
  if any((.,$wide); type=="object" and has("minimum") and (.minimum|covers_length(0)|not)) then false
  elif .==$wide then true
  elif .==["массив",[]] and ($wide|type)=="object" and $wide.minimum==0 and $wide.positions=={} and
       ($wide|keys-["minimum","positions","nested","columns","shapes","whenLength","suffix"])==[]
  then try (check_input([$wide|del(.positions)+{path:[],kind:"массив"}];$actual)|true) catch false
  elif ($wide|scalar_union) then $wide|accepts_result($actual)
  elif ($wide|result_vector) then matches_vector($wide)
  elif ($wide|type)=="array" and $wide[0]=="массив" and
       type=="array" and .[0]=="массив" and (.[1]|length)==($wide[1]|length)
  then all(range(0;($wide[1]|length)); . as $i | $actual[1][$i]|within_shape($wide[1][$i]))
  elif ($wide|type)=="object" and ($wide|keys)==["minimum","positions"] then
    (if type=="array" and .[0]=="массив" then
       {minimum:(.[1]|length),positions:(.[1]|to_entries|map(.key|=tostring)|from_entries)}
     elif type=="object" and has("minimum") and has("positions") then .
     else null end) as $shape |
    $shape!=null and ($shape.minimum|covers_length($wide.minimum)) and
    all($wide.positions|keys[]; . as $key |
      ($shape.positions|has($key)) and ($shape.positions[$key]|within_shape($wide.positions[$key])))
  else false end;

def common_prefix($a;$other):
  if ($a|result_vector) and ($other|result_vector) then common_vector($a;$other)
  else
  (if ($other|type)=="array" then
     {minimum:($other[1]|length),positions:($other[1]|to_entries|map(.key|=tostring)|from_entries)}
   else $other end) as $b |
  {minimum:fuma_prefix([$a.minimum,$b.minimum,0,false])[0],
   positions:([(($a.positions+$b.positions)|keys[]) as $key |
     ($key|position_number) as $i |
     ($a|at_position($i)) as $left |
     ($b|at_position($i)) as $right |
     ([$left,$right]|unique|merge_origins) as $merged |
     select(fuma_prefix([$a.minimum,$b.minimum,$i,($merged!=null and $merged!="любое")])[1]) |
     {key:$key,value:$merged}]|from_entries)} +
  (if ($a|result_vector) and $other==["массив",[]] then {element:$a.element}
   else {} end) +
  (if $a.whenLength!=null and $b.whenLength!=null then
     {whenLength:(($a.whenLength-($a.whenLength-$b.whenLength))|unique)} else {} end)
  end;
# Свидетельство состава отделено от пути прямого чтения.
def origin_leaves:
  if type=="array" and .[0]=="объект" then .[1][]|origin_leaves
  elif type=="array" then array_shapes[]|origin_leaves
  elif type=="object" and has("originComposition") then .originComposition.parts[]|origin_leaves
  elif type=="object" then
    [closed_kind,has("minimum"),(.fromInput|type=="array"),
     (.originPaths|type=="array" and length>0),.parameter==true]
  else [closed_kind,false,false,false,false] end;
def record_composition($op;$parts):
  if type=="object" and has("minimum") then
    del(.originComposition,.originPaths,.fromInput) |
    if fuma_composition_origin([$op,[$parts[] | [closed_kind,fuma_result_origin([origin_leaves])]]])
    then .originComposition={operation:$op,parts:$parts} else . end
  else . end;

# FUMA выбирает сторону для каждой пары. Оба варианта получают только общие гарантии.
def bind_common_prefixes:
  def form:
    if type=="object" and has("minimum") and has("positions") then (if result_vector then "вектор" else "префикс" end)
    elif type=="array" then .[0] else "прочее" end;
  . as [$a,$b] |
  if $a[0]=="массив" and $b[0]=="массив" then
    fuma_open_array_side([range(0;([$a[1],$b[1]]|map(length)|min)) as $i |
      if $a[1][$i]==$b[1][$i] then ["прочее","прочее"] else [($a[1][$i]|form),($b[1][$i]|form)] end]) as $sides |
    reduce ($sides|to_entries[]|select(.value!="пропуск")) as $slot (.;
      $slot.key as $i |
      (if $slot.value=="слева" then common_prefix($a[1][$i];$b[1][$i])
       elif $slot.value=="справа" then common_prefix($b[1][$i];$a[1][$i])
       else error("Неизвестная сторона открытого массива") end | record_composition("выбор";[$a[1][$i],$b[1][$i]])) as $common |
      .[0][1][$i]=$common | .[1][1][$i]=$common)
  else . end;


# Ветка отказа может заменить входной массив только пустым значением.
def optional_source($a;$b):
  if ($a|type)=="array" and $a[0]=="массив" and ($b|type)=="array" and $b[0]=="массив" and
     ($a[1]|length)==($b[1]|length) and any($a[1][];type=="object" and has("fromInput"))
  then [$a[1]|to_entries[]|.key as $i|.value as $v|$b[1][$i] as $other|
    fuma_optional([$v==$other, ($v|type=="object" and has("fromInput")), $other==["массив",[]],
      (($v|type)=="object" and ($other|within_shape($v|del(.fromInput,.orEmpty))))])] as $actions |
    if any($actions[]; .== -1) then null
    else ["массив",[$a[1]|to_entries[]|.key as $i|.value|if $actions[$i]==1 then .orEmpty=true else . end]] end
  else null end;
def impossible_call($env):
  # Вызов получает ровно те массивы, длины которых сравнивает условие.
  type=="array" and length==4 and .[0]=="если" and (.[2]|type)=="array" and .[2][0]=="вызвать" and (.[2]|length)==5 and
     (.[2][4]|type)=="array" and .[2][4][0]=="массив" and
     (.[1]|type)=="array" and (.[1][2]|type)=="array" and .[1][2][0]=="массив" and
     (.[2][4]|length)==(.[1][2]|length) and
     .[1]==["равно",(["массив"]+(.[2][4][1:]|map(["длина",.]))),.[1][2]] and
     (. as $expr | any(range(1;($expr[2][4]|length)); . as $i |
       $expr[1][2][$i] as $n |
       ($n|type)=="number" and ($n|exact_safe_integer) and ($n|fabs)<9007199254740991 and
       (($expr[1][1][$i]|integer_range($env)) as $r |
       $r.lengthOf!=null and fuma_length_condition([$r.lower,$r.upper,$n])=="невозможно")));

def binding_rows:
  map(."значение" as $e |
    if ($e|type=="array" and length==2 and .[0]=="переменная")
    then [."имя",true,$e[1]] else [."имя",false,""] end);
def body_kind($initial; evaluate):
  . as $body |
  (."переменные"|map({key:."имя",value:."значение"})|from_entries) as $defs |
  ((."переменные"|length)==($defs|length)) as $unique |
  # Один проход по связкам. Номера принадлежат только исходному сканированию.
  (reduce (."переменные"[] | select($unique)) as $v ({};
    $v."значение" as $e | $v."имя" as $key |
    if ($e|type)!="array" or ($e[1]|type)!="array" then .
    elif $e[0]=="префиксные-суммы" and $e[1][0]=="отобразить" and
         ($e[1][1]|type)=="array" and $e[1][1][0]=="переменная" and ($e[1][3]|type)=="number"
    then .[$key]={base:$e[1][1][1],tail:1,step:$e[1][3]}
    elif $e[0]=="отобразить" and ($e[3]|type)=="array" and $e[3][0]=="потребовать-диапазон" and
         $e[3][2]==0 and ($e[3][3]|type)=="array" and $e[3][3][0]=="переменная" and $e[3][3][1]!=$e[2] and
         ($defs[$e[3][3][1]]|type)=="array" and $defs[$e[3][3][1]][0]=="длина" and
         ($defs[$e[3][3][1]][1]|type)=="array" and $defs[$e[3][3][1]][1][0]=="переменная"
    then .[$key]={base:$key,tail:0,checkedBase:$defs[$e[3][3][1]][1][1]}
    elif $e[1][0]!="переменная" then .
    elif $e[0]=="соединить-массивы" then
      (.[$e[1][1]] // {base:$e[1][1],tail:0}) as $source |
      ([$e[2:][]|select(type=="array" and .[0]=="массив")|length-1]|add // 0) as $extra |
      .[$key]={base:$source.base,tail:($source.tail+$extra),direct:$e[1][1],extra:$extra,mapped:true}
    elif ($e[0]|IN("отобразить","индекс-равных","префиксные-суммы")) then
      (.[$e[1][1]] // {base:$e[1][1],tail:0}) as $source |
      .[$key]=({base:$source.base,tail:fuma_min_length([$e[0],$source.tail]),mapped:true} +
        (if $source.direct!=null then {direct:$source.direct,extra:fuma_min_length([$e[0],$source.extra])} else {} end))
    else . end)) as $lengths |
  ($unique and all($defs|keys[]; . as $key | $initial|has($key)|not)) as $stable |
  # Диагностика сопоставляет условия объявления и результата в их областях.
  def condition_trace($name):
    def ref: if type=="array" and length==4 and .[0]=="если" and
      (.[1]|type)=="array" and (.[1]|length)==2 and .[1][0]=="переменная" and
      (.[1][1]|type)=="string" then .[1][1] else null end;
    if $stable and $name!=null and ($defs[$name]|ref)!=null and ($body."результат"|ref)!=null then
      $body."переменные" as $rows | ($rows|map(."имя")|index($name)) as $i |
      {branchesByResultCondition: [true,false] | map(fuma_scoped_condition([
        ($defs[$name]|ref),($body."результат"|ref),.,
        ($rows[:$i]|reverse|binding_rows),($rows[$i:]|reverse|binding_rows)]))}
    else {} end;
  def expand_guard($env):
    (if $stable and type=="array" and .[0]=="если" and (.[1]|type)=="array" and
        .[1][0]=="переменная" and (.[1][1]|type)=="string" then
       .[1][1] as $id | $defs[$id] as $guard |
       if $env[$id]=="логическое" and
          (($guard|length_test(true)) or ($guard|length_facts!=[]) or (($guard|type)=="array" and $guard[0]=="если" and ($guard[1]|length_test(true))))
       then .[1]=$guard else . end
     else . end);
  def checked_expression($env;$name;$guards):
    expand_guard($env) |
    . as $expr |
    (if $stable and $name==null and ($expr|type)=="array" and $expr[0]=="если" then
       condition_trace($body."переменные"[3]."имя").branchesByResultCondition[0] as $selection |
       if $selection!=null then fuma_repeat_result_read([$body."переменные",{"результат":$expr},true,$selection]) else null end
     else null end) as $repeat |
    (if ($guards|length)>0 and ($expr|type)=="array" and $expr[0]=="если" then
       fuma_direct_tag_test([{"условие":$expr[1]},$stable]) as [$ok,$id,$code] |
       if $ok and $guards[$id].tagOf==$id and ($code|exact_safe_integer)
       then $guards[$id]+{code:$code} else null end
     else null end) as $direct |
    try ({expr:.,direct:$direct,env:$env,lengths:$lengths,binding:(if $stable then $name else null end),repeatRead:$repeat,final:($name==null)}|evaluate)
    catch if type=="object" and has("operation") then
      error(.+{binding:$name}+(if .operation=="если" then condition_trace($name) else {} end))
    else error(.) end;
  def checked_expression($env;$name): checked_expression($env;$name;{});
  # Две проверки с одним кодом отказа доказывают 0 ≤ индекс ≤ длина.
  def limits($defs;$tag):
    . as $e | (try $e[1][1] catch null) as $i |
    (try $e[3][1][1] catch null) as $n |
    if ($i|type)=="array" and ($n|type)=="array" and
       $i==["переменная",$i[1]] and $n==["переменная",$n[1]] and
       $e[1]==["меньше",$i,0] and $e[2]==["массив",$tag] and
       ($e[3]|type)=="array" and $e[3][0]=="если" and
       $e[3][1]==["меньше",$n,$i] and $e[3][2]==["массив",$tag] then
      $defs[$n[1]] as $len |
      if ($len|type)=="array" and $len[0]=="длина" and
         ($len[1]|type)=="array" and $len[1][0]=="переменная"
      then {index:$i[1],size:$n[1],array:$len[1][1]} else null end
    else null end;
  # Отбрасываем только ответы с тем же исключённым кодом.
  # Каждое оставшееся подвыражение проверяется в окружении своей ветви.
  def excluding($tag;$env;$name):
    if type=="array" and .[0]=="если" then
      . as $expr |
      (first((2,3) | select(($expr[.]|type)=="array" and
        $expr[.][0]=="массив" and $expr[.][1]==$tag)) // null) as $i |
      if $i==null then checked_expression($env;$name)
      else (expand_guard($env)|.[1]|branch_environment($env;$i==3)) as $next |
        .[5-$i]|excluding($tag;$next;$name)
      end
    else checked_expression($env;$name) end;

  (reduce ."переменные"[] as $v ({scope:$initial,guards:{},choices:{}};
    if $v."имя"=="вход" then error("Нельзя переопределять вход") else . end |
    .scope as $env | $v."имя" as $name | $v."значение" as $e |
    (.guards as $guards | $e|checked_expression($env;$name;$guards)) as $kind |
    .scope |= with_entries(if (.value|type)=="object" and .value.tagOf==$name then .value="целое" else . end) |
    # После исключения −1 у индекса известна выбранная ветвь каждой связанной строки.
    (try $e[1][1][1] catch null) as $index |
    if $unique and ($index|type)=="string" and ($env[$index]|bounded_integer) and
       ($kind|type)=="array" and $kind[0]=="варианты-массива" and
       $e[0]=="если" and $e[1]==["равно",["переменная",$index],-1] and
       $e[2]==["массив"] and ($e[3]|type)=="array" and $e[3][0]=="путь" and
       ($e[3][1]|type)=="array" and $e[3][1][0]=="переменная" and
       $e[3][2]==["переменная",$index] then
      ($e[1]|branch_environment($env;false)) as $active |
      ($e[3]|checked_expression($active;$name)) as $row |
      .scope[$index].selected[$name]=$row
    else . end |
    del(.guards[$name]) |
    # У недостижимого вызова остаётся только литеральный ответ ветви отказа.
    if $unique and ($e|impossible_call($env)) then
      ($e[3] | if type=="array" and .[0]=="переменная" then $defs[.[1]] else . end) as $fallback |
      if ($fallback|type)=="array" and $fallback[0]=="массив" and
         ($fallback[1]|type)=="number" and ($fallback[1]|exact_safe_integer) and ($fallback[1]|fabs)<9007199254740991
      then .guards[$name]={lower:$fallback[1],upper:$fallback[1],fixedTag:true}
      else . end
    else . end |
    # Исключение литерального ответа оставляет все варианты другой ветви.
    if ($kind|type)=="array" and $kind[0]=="варианты-массива" and ($e|type)=="array" and $e[0]=="если" then
      (if ($e[2]|type)=="array" and $e[2][0]=="массив" then 2 else 3 end) as $i |
      if ($e[$i]|type)=="array" and $e[$i][0]=="массив" and ($e[$i][1]|type)=="number" and
         ($e[$i][1]|fabs)<9007199254740991 then
        ($e|excluding($e[$i][1];$env;$name)) as $other |
        if ($other|type)=="array" and ($other[0]|IN("массив","варианты-массива"))
        then .guards[$name]={tagOf:$name,tag:$e[$i][1],other:$other,
          bounds:(if $unique then $e|limits($defs;$e[$i][1]) else null end)} else . end
      else . end
    else . end |
    (if $kind=="целое" and ($e|type)=="array" and ($e|length)==3 and $e[0]=="путь" and
        $e[2]==0 and ($e[1]|type)=="array" and $e[1][0]=="переменная"
     then .guards[$e[1][1]] else null end) as $guard |
    # Сохраняем только уже проверенные числовые ветви и их псевдонимы.
    # Исходное выражение проверяется выше, подстановка нужна лишь для диапазона.
    .choices as $known |
    def choice:
      if type=="array" and length==2 and .[0]=="переменная" and (.[1]|type)=="string"
      then $known[.[1]] // . else . end;
    if $stable and $kind=="целое" then
      ($e|choice) as $candidate |
      if ($candidate|type)=="array" and ($candidate|length)==4 and $candidate[0]=="если" and
         all($candidate[2:][]; type=="number")
      then .choices[$name]=$candidate else . end
    else . end |
    ($e | if $stable and type=="array" and length==3 and .[0]=="вычесть"
          then [.[0],(.[1]|choice),(.[2]|choice)] else . end | integer_range($env)) as $range |
    (if $unique and $range!=null and ($e|type)=="array" and $e[0]=="потребовать-диапазон" and
        ($e[1]|type)=="array" and $e[1][0]=="длина" and ($e[1][1]|type)=="array" and
        $e[1][1][0]=="переменная" and ($range.lower|exact_safe_integer) and $range.lower<9007199254740991
     then $range+{checkedLengthOf:$e[1][1][1]} else $range end) as $range |
    .scope[$name]=($guard // $range // ($e|tail_info($defs)) // $kind))) as $state |
  ."результат"|checked_expression($state.scope;null;$state.guards);

# Значение извлекается только после решения FUMA о доступности позиции.
def path_access($known;$complete;$optional;read;$failure):
  fuma_path_access([$known,$complete,$optional]) as $action |
  if $action=="читать" then read
  elif $action=="пропуск-пути" then $action else error($failure) end;

# Проверяем включённый диапазон без материализации промежутков разреженного массива.
def variant_items($lo;$hi;$optional):
  [array_shapes | path_access(fuma_index([$lo,$hi,length]);true;$optional;
    .[$lo:($hi+1)][];"Индекс доступен не во всех ветвях")];
def index_type($index):
  if (valid_shape|not) then error("Некорректная форма таблицы") else . end |
  if any([$index.lower,$index.upper][]; exact_safe_integer|not)
  then error("Не доказан диапазон индекса") else . end |
  if type=="object" and has("minimum") and fuma_index([$index.lower,$index.upper,.minimum]) then
    (.positions // {} | to_entries | map(select((.key|position_number) as $i |
      fuma_range_contains([$i,$i,$index.lower,$index.upper]))) | map(.value)) as $known |
    if ($known|length)==($index.upper-$index.lower+1) then $known|combine_positions
    else ($known+[.element // "любое"])|combine_positions end
  elif type=="array" and .[0]=="массив" and fuma_index([$index.lower,$index.upper,(.[1]|length)])
  then .[1][$index.lower:($index.upper+1)]|combine_positions
  elif type=="array" and .[0]=="варианты-массива" then
    variant_items($index.lower;$index.upper;false) | combine_positions
  else error("Диапазон индекса выходит за таблицу") end;


def iteration_source: (strings | fuma_iteration_source(.)[0]) // .;
def minimum_for($source):
  fuma_min_length([.[0],($source.minimum // 0)]) |
  if .<0 then error("Не подтверждена минимальная длина") else . end;

def append_array_kind($kind):
  if ($kind|type)=="array" and $kind[0]=="массив" then
    ($kind[1]|length) as $size |
    if type=="object" then
      .element as $e |
      (if ($kind|uniform_fixed($e)) then .
       elif ($e|row_requirement) then
         # Новые записи могут сохранять длину без всех уточнений полей.
         .element.positions |= with_entries(. as $field |
           select($kind|accepts_elements({minimum:$e.minimum,positions:{($field.key):$field.value}}))) |
         .element as $common | if ($kind|accepts_elements($common)) then . else del(.element) end
       else del(.element) end) |
      .minimum=([.minimum+$size,9007199254740991]|min)
    elif (.[1]|length)+$size>262144 then error("Превышен предел развёртки формы соединения")
    else .[1]+=$kind[1] end
  elif ($kind|type)=="object" and ($kind|has("minimum")) then
    # После первого участка переменной длины смещения остальных неизвестны.
    # Требования к отдельной строке общие для обеих частей, длины пакетов складываются.
    (if result_vector and ($kind|result_vector) then
       common_prefix(.;$kind) as $shared | del(.element) + ($shared|{element}|select(.element!=null) // {})
     else
       $kind.element as $e |
       (uniform_fixed($e) and ($kind|uniform_fixed($e))) as $same |
       (if type=="array" then
          {minimum:(.[1]|length),positions:(.[1]|to_entries|map(.key|=tostring)|from_entries)}
        else . end) | (if $same then .element=$e else del(.element) end)
     end) |
    .minimum=([.minimum+$kind.minimum,9007199254740991]|min)
  elif result_vector and ($kind|type=="array" and .[0]=="варианты-массива") and ($kind[1]|length>0) and (.element as $e | all($kind[1][]; ["массив",.]|uniform_fixed($e))) then .minimum=([.minimum+($kind[1]|map(length)|min),9007199254740991]|min)
  else error("Нужна точная форма соединяемого массива") end;

# Слагаемые длины сохраняют кратность. null означает неизвестную зависимость.
def size_terms($functions):
  if type!="array" then [null]
  elif .[0]=="переменная" and length==2 and (.[1]|type)=="string" then [.[1]]
  elif .[0]=="массив" then [length-1]
  elif .[0]=="соединить-массивы" then [.[1:][] | size_terms($functions)[]]
  elif .[0]=="вызвать" and length==5 then
    ($functions[.[2:4]|tojson].lengthDelta // -1) as $delta |
    if $delta<0 then [null] else (.[4]|size_terms($functions))+[$delta] end
  else fuma_exact_delta([.[0],length-1]) as $delta |
    if $delta<0 then [null] else (.[1]|size_terms($functions))+[$delta] end end;
def index_terms($functions):
  if exact_safe_integer and .>=0 then [.]
  elif type!="array" then [null]
  elif .[0]=="сложить" and length==3 then [.[1:][] | index_terms($functions)[]]
  elif .[0]=="длина" and length==2 then .[1]|size_terms($functions)
  else [null] end;
def length_formula:
  if any(.[]; .==null) then null
  else ([.[]|numbers]|add // 0) as $offset |
    if $offset>9007199254740991 then null
    else {offset:$offset,terms:[.[]|strings]} end end;
def prefix_boundary($index;$functions):
  ($index|index_terms($functions)|length_formula) as $target |
  if $target==null or $target.terms==[] then null else
    ($target.terms|length) as $needed |
    # Нулевая граница означает, что ещё нет совпадения.
    reduce .[1:][] as $part ({terms:[],state:[0,0,false,$target.offset],matched:false};
      if .state[2] then . else
        ($part|size_terms($functions)|length_formula) as $delta |
        # Постоянные части меняют только остаток. Равенство с учётом
        # кратности проверяем при достижении нужного числа слагаемых.
        if ($delta.terms|length)>0 then
          .terms+=$delta.terms |
          .matched=((.terms|length)==$needed and fuma_equal_length_terms([.terms,$target.terms]))
        else . end |
        # Длины неотрицательны. Неизвестную часть обозначаем значением −1.
        .state=fuma_prefix_boundary([.state,($delta.offset // -1),(.terms|length),$needed,.matched])
      end) | .state[1] | if .==0 then null else . end
  end;

def prefix_boundary($index): prefix_boundary($index;{});
def joined_kind: reduce .[] as $kind (["массив",[]];append_array_kind($kind));

# Один обход аргумента. Сохраняем только наличие признаков для графа FUMA.
def refinement_flags:
  (type=="array" and .[0]=="массив") as $tuple |
  # Словарь полей сохраняет признак открытости, но его ключи принадлежат программе.
  def nodes:
    # Закрытый вектор уже проверен вместе с элементом. Его positions — служебное поле.
    if result_vector then empty
    elif type=="array" and length==2 and .[0]=="объект" and (.[1]|type=="object")
    then {}, (.[1][]|nodes)
    else ., (.[]? | nodes) end;
  fuma_refinement_flags([nodes |
    if type=="object" then
      (keys==["minimum","positions"]) as $shape |
      [has("fromInput"),has("originPaths"),$shape,($shape and (.positions|length)>0),$tuple]
    elif .=="любое" or .=="с-длиной" then [false,false,false,false,$tuple]
    else empty end]);

# Общие данные о длинах для вызова и специализации тела.
def length_evidence:
  if type=="array" and (.[0]|IN("массив","варианты-массива")) then
    [array_shapes|length] as $ns | [($ns|min // 0),$ns]
  elif type=="object" and (.minimum|exact_safe_integer and .>=0) then [.minimum,[]]
  else [0,[]] end;
def compare_evidence($sizes;$expected):
  if ($sizes|length)!=($expected|length) then "нет"
  else fuma_partial_lengths([range(0;($sizes|length)) as $i |
    $sizes[$i] as [$minimum,$variants] |
    [fuma_length_witness([$minimum,$expected[$i],$variants]),$expected[$i]]]) end;


# Форма исходника обязательна и для ветвей, исключённых по длине входа.
def validate_literals:
  def failure($location):
    ((."переменные"[]? | {binding:."имя",expr:."значение"}),
     {binding:null,expr:."результат"}) |
    .binding as $name | .expr | .. | select(type=="boolean" or .==null) |
    fuma_literal_failure([.==null,.==true]) + {binding:$name} + $location;
  (first((."шаги"[]?."аргументы"."граф" | failure({})),
         (."определения"[]? | [."идентификатор",."версия"] as $key |
          ."граф" | failure({definition:$key}))) // null) as $failure |
  if $failure==null then . else error($failure) end;

# Уточняем только индексы. В теле вложенной связки одноимённый ключ уже другой.
def literal_key_map:
  .[2] as $name | (.[1]|type)=="array" and .[1][0]=="массив" and (.[1]|length)>1 and
  all(.[1][1:][];type=="string") and
  any(.[3]|..|arrays; (.[0]|IN("путь","путь-или-null")) and any(.[2:][]; .==["переменная",$name]));
def bind_field($name;$key):
  if type=="object" then map_values(bind_field($name;$key))
  elif type!="array" then .
  elif (.[0]|IN("отобразить","преобразовать-дерево")) and .[2]==$name then .[1]|=bind_field($name;$key)
  elif (.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) and (.[3]==$name or .[4]==$name) then .[1:3]|=map(bind_field($name;$key))
  elif .[0]=="обойти-множество-целых" and (.[4]==$name or .[5]==$name) then .[1:4]|=map(bind_field($name;$key))
  else map(bind_field($name;$key)) |
    if .[0]=="путь" or .[0]=="путь-или-null" then
      .[2:] |= map(if .==["переменная",$name] then $key else . end)
    else . end
  end;

# Привязка графов FUMA к адресам выражений и представлению типов хоста.
def fold_binding($initial):
  . as $fold | .[4] as $name | .[5] as $step |
  [{"начало":.[2]},{"шаг":$step}] as $pair |
  fuma_step_fields($pair) as [$ok,$paths] | select($ok) |
  [$paths[] as $p | [$p,{"поле":[($step|getpath($p))]}]] as $samples |
  $samples[] as [$path,$box] | $box."поле"[0] as $read |
  (try (
    $read[1][1][2] as $slot |
    select(all(($slot,$read[1][2][2],$read[2]); exact_safe_integer and .>=0)) |
    $initial[1][$slot][1][0] as $record |
    select($record[0]=="массив") |
    fuma_fold_read_fields([$name,($initial[1]|length),($record[1]|length),($path[-1]-1),$read])[] |
    {fields:.,record:$record}
  ) catch empty) as $candidate |
  $candidate.fields as [$state,$index,$memory,$back] |
  fuma_fold_index_roles([{"свёртка":$fold},[$pair,$samples],$state,$index,$memory,$back]) |
  select(length>0) |
  ($initial | .[1][$memory]={minimum:0,positions:{},element:$candidate.record}) as $shape |
  select($shape|accepts_result($initial)) |
  {foldKind:$shape,foldRead:$read[1]};
def fuma_predict_shape($source): $source | walk(if .=="логическое" then ["массив",["строка"]] else . end);
# Привязка путей FUMA к позициям существующей среды.
# Маску даёт распознать-скаляр, разрешение на замену — скаляр-при-точной-длине.
def bind_exact_shape_scalars($n):
  reduce (.shapes[]? | . as $shape | map(scalar_kind) as $mask |
          to_entries[] | [.key,.value,$mask]) as [$i,$kind,$mask] (.;
    ($i|tostring) as $key |
    if fuma_exact_shape_scalar([$n,$mask,$i,{"тип":(.positions[$key] // .element // "любое")}])
    then .positions[$key]=$kind else . end);
def bind_field_lengths($steps):
  reduce $steps[] as $step (.;
    (["вход"]+[$step[0][] | "positions",tostring]) as $at |
    getpath($at) as $source |
    (["равно",["длина",["переменная","вход"]],$step[1]] |
       branch_environment({"вход":$source};true)."вход" | bind_exact_shape_scalars($step[1])) as $refined |
    if $source==null then . else setpath($at;$refined) end);
def evaluate_with_fields($rows;$catalog; evaluate):
    .direct as $direct | .env as $scope |
    .lengths as $lengths | .binding as $name | .repeatRead as $repeat | .expr |
    . as $expr | try ({expr:$expr,env:$scope,direct:$direct,lengths:$lengths} | evaluate) catch (
      . as $failure |
      if ($catalog|length)>0 and ($repeat[0] or
          (($failure|type)=="object" and $failure.operation=="если" and $name!=null)) then
        (if $repeat[0] then $repeat[1] else $name end) as $binding |
        (if $repeat[0] then $rows[3]."значение" else $expr end) as $read |
        fuma_conditional_read_route([$rows,$catalog,$binding]) as [$route,$answer,$alias] |
        if $route[0] then
          [$catalog,$route,$answer,$alias] as $args |
          fuma_input_field_by_tags($args) as $field |
          fuma_nested_field_by_tags($args) as $nested |
          fuma_branch_field_lengths([$rows,{"выражение":$read},true,$field,$nested]) as $plan |
          if $plan[0] then
            fuma_neighbor_field_by_tags($args + [$field]) as $neighbor |
            fuma_branch_field_lengths([$rows,{"выражение":$read},true,$field,$neighbor]) as $extra |
            fuma_field_minimum_by_tags([{"результат":$catalog[$route[1]]."граф"."результат"},$route,$field]) as $minimum |
            ($scope | bind_field_lengths($plan[1:] + (if $extra[0] then [$extra[3]] else [] end)) |
              .[$rows[0]."имя"] |=
                (if $minimum>0 and type=="array" and .[0]=="варианты-массива" then
                   [array_shapes | select(fuma_index([0,$minimum-1,length]))] as $kept |
                   if ($kept|length)==0 then .
                   elif ($kept|length)==1 then ["массив",$kept[0]]
                   else ["варианты-массива",$kept] end
                 else . end)) as $yes |
            (if $repeat[0] then $yes + {($binding):({expr:$read[2],env:$yes,lengths:$lengths} | evaluate)}
             else $yes end) as $active |
            try ({expr:$expr,env:$scope,active:$active,direct:$direct,lengths:$lengths} | evaluate)
            catch error((if type=="object" then . else {reason:.} end) +
              {conditionalFieldLength:{route:$route,field:$field,nested:$nested,neighbor:$neighbor,minimum:$minimum,binding:$binding,repeated:($repeat[0] // false)}})
          else error($failure) end
        else error($failure) end
      else error($failure) end);
def infer_with($env;$strict;$functions;$lengths;$tree;$context):
  def infer_kind($scope;$mode): infer_with($scope;$mode;$functions;{};$tree;null);
  def arity($n): if length==$n+1 then . else error("Неверное число аргументов") end;
  def needs($k):
    if .==null or .==$k then .
    elif $k=="целое" and type=="object" and has("upper") then "целое"
    else error("Неверный тип аргумента") end;
  . as $expr |
  if type=="number" then
    if exact_safe_integer or (int64_key!=null)
    then "целое" else error("Неточное число") end
  elif type=="string" then "строка"
  elif $strict and (type=="boolean" or .==null) then
    error(fuma_literal_failure([.==null,.==true]))
  elif $strict and type=="object" then ["объект",map_values(infer_kind($env;true))]
  elif type!="array" then null
  elif .[0]=="переменная" then arity(1)|$env[.[1]]|if type=="object" and has("foldKind") then .foldKind elif bounded_integer or (type=="object" and (has("tailOf") or has("tagOf") or has("indexTargets"))) then "целое" else . end
  elif .[0]=="ложь" or .[0]=="истина" then arity(0)|"логическое"
  elif .[0]=="null" then arity(0)|"пусто"
  # FUMA: выпустить-связь-множества
  elif .[0]=="множество-целых" or .[0]=="упорядочить-множество-целых" then
    (if .[0]=="множество-целых" then [.[0],(.[1:]|map(infer_kind($env;$strict))),""]
     else arity(2)|[.[0],[(.[1]|infer_kind($env;$strict))],.[2]] end) as $request |
    fuma_integer_set_kind($request) |
    if .=="вектор-целых" then if $strict then {minimum:0,positions:{},element:"целое"} else "массив" end
    elif .=="множество-целых" then .
    else error({reason:.,operation:$request[0]}) end
  elif .[0]=="массив" then (.[1:]|map(infer_kind($env;$strict))) as $children |
    if $strict then ["массив",$children] else "массив" end
  elif .[0]=="путь-при-совпадении" then
    fuma_match_path_kind([.[0],fuma_path_length(length-2)]) as $kind |
    if $kind=="любое" then (.[1:]|map(infer_kind($env;$strict))) as $checked | $kind
    else error({reason:$kind,operation:.[0]}) end
  elif $strict and (.[0]=="путь" or .[0]=="путь-или-null") then
    if fuma_path_length(length-2) then . else error("Нужно от одного до девяти индексов") end |
    # На границе A ++ B индекс длина(A) равен нулю относительно B.
    # Ограничение арности проверяется у каждого узла. Листья собираются
    # один раз после проверки дерева, с сохранением порядка и повторов.
    def parts:
      if type=="array" and .[0]=="соединить-массивы" then
        if length>65 then error("Нужно не более 64 массивов") else
          .[1:] | map(parts) as $children |
          {kind:($children|map(.kind)|joined_kind),children:$children}
        end
      else {kind:infer_kind($env;true),expr:.} end;
    def leaves: if has("children") then .children[] | leaves else . end;
    (if (.[1]|type)=="array" and .[1][0]=="соединить-массивы" then
       .[1]|parts|{kind,items:[leaves]}
     else null end) as $join |
    (if $join!=null then .[2] as $i |
       ["соединить-массивы",$join.items[].expr]|prefix_boundary($i;$functions)
     else null end) as $boundary |
    (if $boundary!=null then
       (.[2]|infer_kind($env;true)) as $checked_index |
       ($join.items[$boundary:]|map(.kind)) as $suffix |
       [(if ($suffix|length)==1 then $suffix[0] else $suffix|joined_kind end),[0]+.[3:]]
     elif $join!=null then [$join.kind,.[2:]]
     else [(.[1]|infer_kind($env;true)),.[2:]] end) as [$root,$indices] |
    (.[0]=="путь-или-null") as $optional |
    def open_read(integer): fuma_open_array_read([(. | strings // ""),$optional,integer]);
    reduce $indices[] as $i ([$root]; [.[] |
      if (valid_shape|not) then error("Некорректная форма источника пути")
      elif .=="пропуск-пути" then ($i|infer_kind($env;true)) as $checked | .
      elif ($i|type)=="string" then
        if type=="object" and has("fields") then
          path_access((.positions|has($i));false;$optional;.positions[$i];"Не подтверждено поле "+$i)
        elif type=="array" and .[0]=="объект" then
          path_access((.[1]|has($i));true;$optional;.[1][$i];"Не подтверждено поле "+$i)
        else error("Не подтверждено поле "+$i) end
      elif ($i|type)=="array" then
        ($i|infer_kind($env;true)) as $kind |
        (($i|integer_range($env)) // $kind) as $index |
        (if (try (($i[1][1]|type)=="string" and fuma_tail_offset($i)) catch false) then $env[$i[1][1]] else null end) as $tail |
        open_read($kind=="целое") as $open |
        if $open!="" then $open
        elif type=="object" and has("minimum") and
          $kind=="целое" and any($env[]; type=="object" and .foldRead==$expr)
        then checked_element
        elif ($tail|type)=="object" and $tail.checkedLengthOf!=null and
           ($expr|length)==3 and $expr[1]==["переменная",$tail.checkedLengthOf] and
           type=="object" and has("minimum") and $i[2]<9007199254740991 and
           fuma_index([0,($i[2]-1),$tail.lower])
        then checked_element
        elif ($tail|type)=="object" and $tail.valid and $i[2]<$tail.window and
           ($expr|length)==3 and $expr[1]==["переменная",$tail.tailOf] and type=="object" and has("minimum") then
          [.suffix[]? | select(.window==$tail.window and .back==$i[2])] as $cols |
          if $cols==[] then checked_element else {minimum:0,positions:{},columns:$cols} end
        elif type=="object" and has("minimum") and ($expr|length)==3 and
          any($env[]; type=="object" and .strictIndex==true and
            $i==["переменная",.bounds.index] and $expr[1]==["переменная",.bounds.array])
        then checked_element
        elif type=="object" and has("minimum") and ($expr|length)==3 and
          $i[0]=="переменная" and ($env[$i[1]]|type)=="object" and
          any($env[$i[1]].indexTargets[]?; $expr[1]==["переменная",.])
        then checked_element
        elif $optional and $kind=="целое" and
             ((type=="object" and has("minimum")) or (type=="array" and (.[0]|IN("массив","варианты-массива")))) then
          (if ($index|bounded_integer) then $index else {lower:-1,upper:9007199254740991} end) as $r |
          if $r.upper<0 then "пропуск-пути"
          elif type=="array" then
            array_shapes | . as $row |
            (if $r.lower<0 or $r.upper>=length then "пропуск-пути" else empty end),
            (range(([0,$r.lower]|max);([length,$r.upper+1]|min)) as $pos | $row[$pos])
          elif $r.lower>=0 and $r.upper<.minimum then index_type($r)
          elif .element!=null then (checked_element,"пропуск-пути")
          else error("Не доказан тип элемента массива") end
        elif ($index|bounded_integer|not) then error("Не доказан диапазон индекса")
        else index_type($index) end
      elif ($i|exact_safe_integer|not) then error("Нужен целый индекс")
      # Привязка шага FUMA к текущей форме. Пропуск сохраняется в обходе выше.
      elif open_read(true)!="" then
        if fuma_index_chain([["массив",0,false,$i]])[1]=="нет" then "пропуск-пути" else open_read(true) end
      elif type=="object" and has("minimum") then
        (if $optional then fuma_index_chain([["массив",.minimum,false,$i]]) else null end) as $proof |
        if $optional and $proof[0]!="безопасно" then error("Не подтверждена форма массива")
        elif $proof[1]=="нет" then "пропуск-пути"
        elif $proof[1]=="неизвестно" and .element!=null then (checked_element,"пропуск-пути")
        elif (fuma_index([$i,$i,.minimum])|not) then error("Индекс вне гарантированной части входа")
        else at_position($i) end
      elif type=="array" and .[0]=="варианты-массива" then
        variant_items($i;$i;$optional) |
        if index("пропуск-пути")!=null then .[]
        else combine_positions end
      elif .=="любое" then
        error({reason:"Индекс требует массива",operation:$expr[0],kind:.,index:$i,
          source:(if ($expr[1]|type)=="array" and $expr[1][0]=="переменная" then $expr[1][1] else null end)})
      elif type!="array" or .[0]!="массив" then error("Индекс требует массива")
      else path_access(fuma_index([$i,$i,(.[1]|length)]);true;$optional;.[1][$i];"Индекс за границей массива")
      end] | if length>1 then unique else . end) |
    map(if .=="пропуск-пути" then "пусто" else . end) |
    if length==1 then .[0] else combine_positions end
  elif $strict and .[0]=="вызвать" then
    (arity(4)|.[2:4]|tojson) as $key |
    if (.[1]|type)!="string" or .[1]=="" then error("Нет имени места вызова")
    elif ($functions|has($key)|not) then error({operation:"вызвать",target:$key})
    else $functions[$key] as $fn | (.[4]|infer_kind($env;true)) as $actual |
      if ($actual|fits_interface($fn.arg)) then check_input($fn.rules;$actual) |
        # Точный путь через массивы сохраняет типы всех полей выбранной ветви.
        (if $fn.arms==null then [] else
          [$fn.arms[0].paths[] as $path |
            reduce $path[] as $i ($actual;
              if type=="array" and .[0]=="массив" then .[1][$i] else null end) |
            length_evidence] as $evidence |
          ($evidence|map(. as [$min,$ns] |
            if fuma_length_witness([$min,$min,$ns])==$min then $min else null end)) as $sizes |
          if ($sizes|index(null))!=null then
            # Последняя ветвь остаётся запасной, пока возможна хотя бы одна проверка.
            fuma_possible_arms([$fn.arms|to_entries[] |
              [.key,(if .value.sizes==[] then "да" else compare_evidence($evidence;.value.sizes) end)]]) |
            map(select(.>=0) | $fn.arms[.])
          else [$fn.arms[fuma_choose_arm([$sizes,($fn.arms|map(.sizes))])[-1]]] end
        end) as $possible |
        def specialize_body($inputKind):
          ."переменные" as $rows |
          body_kind({"вход":$inputKind}; evaluate_with_fields($rows;($fn.catalog // []);
            . as $ctx | .expr | infer_with($ctx.env;true;$functions;$ctx.lengths;$tree;$ctx)));
        def specialize:
          specialize_body($actual) |
          if fits_interface($fn.out) then . else error("Неверный тип уточнённого результата "+$key) end;
        if $fn.deferred==true then
          if fuma_open_argument_gate([
            ($actual|closed_kind),{"тип":$actual},
            (["массив",[$actual|arrays|.[1]|arrays|.[1:][]]]|closed_kind),
            $fn.body,($fn.body."переменные"[0]."имя" // "")
          ]) then $fn.body | specialize
          else error({operation:"вызвать",target:$key,reason:"Нужна замкнутая форма аргумента"}) end
        elif ($possible|length)==1 then $possible[0].body | specialize
        elif $fn.arms!=null and ($actual|refinement_flags|fuma_refine(.)) and
           (try (check_input($fn.original;$actual)|false) catch true) then
          # Внутри выбранной ветви восстанавливаем только доказанные требования пути.
          def narrow($path;$shape;$size):
            if $path==[] then
              if type=="array" and (.[0]|IN("массив","варианты-массива")) then
                if $size==null then . else
                  ([array_shapes]|forms_by_length($size;true)) as $rows |
                  if ($rows|length)==1 then ["массив",$rows[0]]
                  elif ($rows|length)>1 then ["варианты-массива",$rows]
                  else error("Нет формы требуемой длины") end end
              elif type=="object" and has("originPaths") then $shape+{originPaths:.originPaths} else $shape end
            elif type=="array" and .[0]=="массив" then .[1][$path[0]] |= narrow($path[1:];$shape;$size)
            elif type=="object" and has("positions") then .positions[$path[0]|tostring] |= narrow($path[1:];$shape;$size)
            else . end;
          ["варианты-массива",([$possible[] as $arm |
            (reduce $arm.guards[] as $guard ($actual;
              narrow($guard.path;$guard.shape;$arm.sizes[$arm.paths|index([$guard.path])]))) as $arg |
            $arm.body | specialize_body($arg) |
            array_shapes] | unique)]
        elif $fn.body!=null and ($actual|refinement_flags|fuma_refine(.)) then
          $fn.body | specialize
        else $fn.result end
      else error("Неверный тип входа вызова "+$key) end end
  elif $strict and .[0]=="преобразовать-дерево" then
    (arity(3)|.[1]|infer_kind($env;true)) as $source |
    .[2] as $local |
    (if ($local|type)=="string" then fuma_tree_mode([$local,($env|keys),.[3]==["переменная",$local]]) else "отказ" end) as $mode |
    if $mode=="отказ" then error("Нужно свободное имя узла")
    elif $mode=="источник" then $source
    else
      (.[3]|infer_with($env+{($local):"любое"};true;$functions;{};true;null)) as $base |
      (try [.[3][2][1],.[3][3][2][1]] catch []) as $labels |
      if $base=="любое" and ($source|valid_shape(scalar_kind)) and
         ($labels|length==2 and all(.[];type=="string")) then
        ([$local]+$labels+[.[3],{"форма":$source}]) as $request |
        fuma_predict_shape($request[4]) as $answer |
        if fuma_verify_leaf_shape($request+[$answer]) and ($answer."форма"|valid_shape(scalar_kind))
        then $answer."форма" else $base end
      else $base end
    end
  elif $strict and (.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) then
    (arity(5)|.[1]|infer_kind($env;true)|iteration_source) as $source |
    (.[2]|infer_kind($env;true)) as $initial |
    .[3] as $item | .[4] as $state | .[5] as $step |
    ($initial|closed_kind) as $closed |
    (if $closed then true else ($initial|valid_shape(scalar_kind or scalar_union or result_vector or .=="любое")) end) as $leaves |
    if $item==$state or any(($item,$state); type!="string" or .=="" or (. as $key|$env|has($key)))
    then error("Нужны два свободных имени свёртки")
    elif (fuma_accumulator_shape([$closed,($initial|type=="array"),$leaves,true])|not) then error("Не определена форма накопителя")
    else
      # Собираем надмножество форм всех посещаемых массивов.
      def visits:
        if scalar_kind or scalar_union then empty
        elif type!="array" then {minimum:0,positions:{}}
        elif .[0]=="объект" then .[1][] | visits
        else array_shapes | (["массив",.], (.[] | visits)) end;
      (if .[0]=="свернуть-массивы-дерева" then
         [$source|visits] | if length==0 then [{minimum:0,positions:{}}] else . end
       elif ($source|type)=="array" then [$source|array_shapes[]]
       elif ($source|type)=="object" and ($source|has("minimum")) then [$source|checked_element]
       else error("Свёртка требует массив") end) | unique |
      # Привязка к графу выбора элемента. Повторный вывод ниже проверяет его как инвариант.
      . as $kinds |
      (if $initial==["массив",[]] then
         fuma_empty_accumulator([$initial==["массив",[]],[
           $kinds[] as $kind |
           $step|infer_kind($env+{($item):$kind,($state):$initial};true) |
           (if result_vector then .element elif type=="array" then array_shapes[] else empty end) | tojson
         ]]) as [$found,$element] |
         if $found and ($element|fromjson|closed_kind) then {minimum:0,positions:{},element:($element|fromjson)} else $initial end
       else $initial end) as $initial |
      (if $closed and $expr[0]=="свернуть-массив" and ($initial|type)=="array" and $initial[0]=="массив"
       then first($expr|fold_binding($initial)) // null else null end) as $binding |
      ($binding.foldKind // $initial) as $initial |
      # Проверяем инвариант для каждого возможного типа элемента, включая поздние позиции.
      reduce .[] as $kind ($initial;
        ($step|infer_kind($env+{($item):$kind,($state):($binding // $initial)};true)) as $next |
        if fuma_accumulator_shape([$closed,($initial|type=="array"),$leaves,$next==$initial]) and
           (($closed|not) or $next==$initial or ($initial|accepts_result($next))) then .
        else error("Шаг свёртки меняет тип накопителя") end)
    end
  elif $strict and .[0]=="отобразить" then
    (arity(3)|.[1]|infer_kind($env;true)|iteration_source) as $source |
    .[2] as $name | .[3] as $body |
    ($env|with_entries(if (.value|type)=="object" and (.value.tailOf==$name or .value.checkedLengthOf==$name or .value.tagOf==$name or .value.bounds!=null or .value.indexTargets!=null) then .value="целое" elif (.value|type)=="object" then del(.value.selected) else . end)) as $env |
    if ($name|type)!="string" then error("Связка отображения должна быть именем")
    elif ($source|type)=="object" and ($source|has("minimum")) then
      # Номера 0…n применимы к отображению того же массива с непустым хвостом.
      ($source|checked_element) as $item |
      [select($item=="целое" and .[1][0]=="переменная") |
       $lengths[.[1][1]] as $scan | select($scan.step!=null or $scan.checkedBase!=null) |
       [$scan.base,($scan.step // 0),$name,($scan.checkedBase!=null),($scan.checkedBase // "")] as $request |
       $lengths|to_entries[] | select(fuma_scan_target([$request,
         [.key,(.value.mapped // false),.value.base,.value.tail,(.value.direct // ""),(.value.extra // 0)]])) |
       .key] as $targets |
      (if $targets==[] then $item else {indexTargets:$targets} end) as $binding |
      {minimum:minimum_for($source),positions:{},element:($body|infer_kind($env+{($name):$binding};true))}
    elif ($source|type)!="array" or $source[0]!="массив" then error("Нужна точная форма массива для отображения")
    elif (.[1]|type)=="array" and .[1][0]=="массив" and (.[1]|length)>1 and
         all(.[1][1:][]; exact_safe_integer and fabs<9007199254740991) then
      # У непустого литерала все значения известны. Проверяем тело один раз.
      .[1][1:] as $items |
      ($body|infer_kind($env+{($name):{lower:($items|min),upper:($items|max)}};true)) as $result |
      ["массив",($items|map($result))]
    elif literal_key_map then
      .[1][1:] as $keys |
      (reduce ($keys|unique[]) as $key ({};
        .[$key]=($body|bind_field($name;$key)|infer_kind($env+{($name):"строка"};true)))) as $results |
      ["массив",($keys|map($results[.]))]
    else
      ($source[1]|if length==0 then ["любое"] else unique end) as $types |
      ($types|map(. as $item | $body|infer_kind($env+{($name):$item};true))) as $results |
      ["массив",($source[1]|map(. as $item | $results[($types|index([$item]))]))]
    end
  elif $strict and .[0]=="соединить-массивы" then
    if length>65 then error("Нужно не более 64 массивов") else
      [.[1:][]|infer_kind($env;true)] as $parts |
      ($parts|joined_kind) | record_composition("соединение";$parts)
    end
  elif $strict and .[0]=="без-элемента" then
    (arity(2)|.[1]|infer_kind($env;true)) as $source |
    (.[2]|infer_kind($env;true)) as $index |
    .[2] as $i |
    (($i|type)=="array" and ($i|length)==3 and $i[0]=="вычесть" and
      $i[1]==["длина",.[1]] and (.[1]|type)=="array" and
      (.[1][0]=="переменная" or (.[1]|static_path))) as $relative |
    (if $relative then $i[2] else $i end | integer_range($env)) as $r |
    if ($source|result_vector) and $index=="целое" and ($r|bounded_integer) then
      fuma_removal_coordinates([$relative,$r.lower,$r.upper]) as $coordinates |
      fuma_removal_minimum([$source.minimum,$coordinates[]]) as $minimum |
      if $minimum<0 then error("Удаление за пределами гарантированной длины")
      else $source + {minimum:$minimum} end
    else error("Для удаления нужны однородный вектор и доказанный диапазон индекса") end
  elif $strict and .[0]=="индекс-равных" then
    (arity(1)|.[1]|infer_kind($env;true)) as $kind |
    if ($kind|type)=="array" and $kind[0]=="массив" then
      ["массив",($kind[1]|map("целое"))]
    elif ($kind|type)=="object" and ($kind|has("minimum")) then
      {minimum:minimum_for($kind),positions:{},element:"целое"}
    else error("Нужна точная форма массива для индексов равных") end
  elif $strict and (.[0]|IN("сумма","префиксные-суммы")) then
    (arity(1)|.[1]|infer_kind($env;true)) as $items |
    if ($items|type)=="object" and ($items|checked_element)=="целое" then
      if .[0]=="сумма" then "целое"
      else {minimum:minimum_for($items),positions:{},element:"целое"} end
    elif ($items|type)!="array" or $items[0]!="массив" then error("Нужна точная форма массива для суммы")
    else ($items[1]|sum_prefix_types) as $prefix |
      if .[0]=="сумма" then $prefix[-1] else ["массив",$prefix] end
    end
  elif fuma_value_result(.[0])!="" then
    fuma_value_result(.[0]) as $kind |
    (arity(1) | .[1] | infer_kind($env;$strict)) as $arg |
    if $arg==null then null else $kind end
  elif (fuma_string_signature(.[0])[0]!="") then
    fuma_string_signature(.[0]) as $sig |
    if length-1<$sig[4] or length-1>$sig[5] then error("Неверное число аргументов") else . end |
    (.[1]|infer_kind($env;$strict)|needs($sig[0])) as $arg |
    (if $sig[3]=="" then true
     elif $sig[3]=="аргумент" then (.[2]|infer_kind($env;$strict)|needs($sig[2])|.!=null)
     elif $sig[3]=="повтор" then [.[2:][] | infer_kind($env;$strict) | needs($sig[0]) | .!=null] | all
     elif $sig[3]=="пара-ASCII" then
       [.[2,3] | (infer_kind($env;$strict)|needs("целое")) as $code |
         integer_range($env) as $r |
         if $r!=null and ($r.upper<0 or $r.lower>127) then error("Нужны два кода ASCII")
         else $code!=null end] | all
     else
       .[2]|infer_kind($env;$strict) |
       if .==null then false
       elif fits_interface("массив") and accepts_elements($sig[3]) then true
       else error("Неверный тип аргумента") end end) as $parts |
    if $arg==null or ($parts|not) then null
    elif $sig[1]=="массив" then {minimum:0,positions:{},element:$sig[2]}
    else $sig[1] end
  elif .[0]=="длина" then
    (arity(1)|.[1]|infer_kind($env;$strict)) as $k |
    if $k==null or ($k|has_length_kind) then "целое"
    else error("Нет длины у аргумента") end
  elif .[0]=="если" then
    (arity(3)|.[1]|infer_kind($env;$strict)|needs("логическое")) as $condition |
    (if $strict and (.[1]|type)=="array" and .[1][0]=="равно" and
        (.[1][1]|type)=="array" and .[1][1][0]=="длина"
     then .[1][1]|integer_range($env) else null end) as $length |
    if $strict and impossible_call($env) and
       ((.[2][2:4]|tojson) as $key | ($functions|has($key)))
    then .[3]|infer_kind($env;true)
    elif $strict and (.[1]|type)=="array" and .[1][0]=="равно" and
         (.[1][1]|type)=="array" and .[1][1][0]=="переменная" and
         (.[1][2]|type)=="number" and (.[1][2]|exact_safe_integer) and (.[1][2]|fabs)<9007199254740991 and
         (.[2]|type)=="array" and .[2][0]=="вызвать" and (.[2]|length)==5 and
         ((.[2][2:4]|tojson) as $key | ($functions|has($key))) and
         ((.[1][1]|integer_range($env)) as $r | $r.fixedTag==true and
           fuma_exclude_tag([.[1],.[1][1][1],.[1][2],$r.lower]))
    then .[3]|infer_kind($env;true)
    elif $strict and guarded_shape!=null and
       ((.[2]|infer_kind($env;true)) as $actual |
        ($actual|type)=="array" and $actual[0]=="массив" and ($actual[1]|length)!=.[1][2])
    then .[3]|infer_kind($env;true)
    elif $length.lengthOf!=null and $length.upper==0 and
         (.[1][2]|type)=="number" and .[1][2]>0 and .[1][2]<9007199254740991
    then
      # Проверяем индексы даже в недостижимой ветви. Её условный
      # тип элемента не участвует в выводе результата.
      .[1][2] as $n |
      ($env|.[$length.lengthOf]={minimum:$n,positions:{},element:"целое"}) as $hypothesis |
      (.[2]|infer_kind($hypothesis;true)) as $checked |
      .[3]|infer_kind($env;true)
    elif $strict and (guarded_read=="массив") and ($env[.[2][1][1]]|type)=="object" then
      .[1][2] as $n | .[2][2] as $i | $env[.[2][1][1]] as $source |
      if any($source.shapes[]?; length==$n and .[$i]=="массив") then
        ($source|nested_array($n;$i)) as $child |
        if $child.minimum==0 then $child else error("Запасной массив короче требуемого") end
      else error("Не доказан тип вложенного массива") end
    elif $strict and (guarded_read=="целое") and ($env[.[2][1][1]]|type)=="object" and
       (. as $read | any($env[$read[2][1][1]].columns[]?; (.kind // "целое")=="целое" and .size==$read[1][2] and .index==$read[2][2]))
    then .[3]|infer_kind($env;true)|needs("целое")
    elif $strict and (guarded_read=="целое") and
       ((.[1][1]|integer_range($env)) as $r | $r!=null and $r.upper!=.[1][2])
    then .[3]|infer_kind($env;true)
    elif $strict and .[2]==["массив"] and (.[1]|type)=="array" and
         .[1][0]=="меньше" and .[1][2]==0 and (.[3]|type)=="array" and
         .[3][0]=="путь" and (.[3]|length)==3 and (.[3][2]|type)=="array" and
         .[3][2][0]=="вычесть" and .[3][2][1]==.[1][1] and
         ((.[1][1]|integer_range($env)) as $r | $r!=null and $r.upper<0)
    then (.[3][2]|infer_kind($env;true)|needs("целое")) as $offset |
         if (.[3][1]|infer_kind($env;true)|fits_interface("массив")) then ["массив",[]]
         else error("Индекс требует массива") end
    else
    def direct_tag($yes):
      $context.direct as $fact |
      if $fact!=null and fuma_code_refinement([$yes,$fact.code,false,0,0,true,$fact.tag==$fact.code,false])=="метка"
      then .[$fact.tagOf]=$fact.other else . end;
    (.[1]|branch_environment(($context.active // $env);true)|direct_tag(true)) as $yes |
    (.[1]|branch_environment($env;false)|direct_tag(false)) as $no |
    (.[2]|infer_with($yes;$strict;$functions;$lengths;$tree;null)) as $a | (.[3]|infer_with($no;$strict;$functions;$lengths;$tree;null)) as $b |
    def unresolved_branches:
      if $strict then
        error({reason:"Не выведен тип вложенного выражения",operation:"если",form:"array",
          branches:([$a,$b]|map(if type=="array" then .[0]
            elif type=="object" then
              if has("minimum") then "массив" elif has("fields") then "объект" else "уточнение" end
            else . end))})
      else null end;
    if all([$condition,$a,$b][];scalar_kind) then
      fuma_branch([$condition,$a,$b]) |
      if .=="разные-типы" then unresolved_branches elif .=="ошибка-условия" then error("Неверный тип аргумента") else . end
    elif $a==$b then $a
    elif $strict and fuma_join_top([$condition=="логическое",$a=="любое",$b=="любое",$tree]) then "любое"
    elif $strict and fuma_join_open_array([$condition=="логическое",($a|strings // ""),($a|fits_interface("массив")),
      ($b|strings // ""),($b|fits_interface("массив"))]) then "массив"
    elif $strict and guarded_shape!=null then
      guarded_shape as $fallback | ($fallback|length) as $n |
      (if ($a|type)=="object" then
         first($a.shapes[]? | select(length==$n and any(.[];.=="любое") and
           (.[0:] as $s | all(range($n); $s[.]=="любое" or $s[.]==$fallback[.])))) // $fallback
       else $fallback end) as $shape |
      if ($a|type)=="object" and
         (any($a.shapes[]?; .==$shape) or (all($shape[];.=="целое") and any($a.whenLength[]?;.==$n)))
      then ["массив",[range($n) as $i |
        if $shape[$i]=="массив" then
          ($a|nested_array($n;$i))
        else $shape[$i] end]]
      elif ($a|type)=="array" and $a[0]=="массив" then
        if ($a[1]|length)!=$n then $b
        elif ($a[1]|matches_shape($shape)) then $a else error("Несовместимые позиции массива") end
      else null end
    elif $strict and .[3]==["массив"] and (.[2]|type)=="array" and .[2][0]=="переменная" and
         (.[1]|type)=="array" and .[1]==["равно",["длина",.[2]],.[1][2]] and
         ($env[.[2][1]] as $source | ($source|type)=="object" and ($b|within_shape($source)))
    then $env[.[2][1]]
    elif $strict and (($a==["массив",[]] and ($b|type)=="object" and ($b|has("minimum"))) or
                      ($b==["массив",[]] and ($a|type)=="object" and ($a|has("minimum")))) then
      (if ($a|type)=="object" then $a else $b end) as $open |
      ["массив",[]] as $empty |
      (optional_source(["массив",[$open]];["массив",[$empty]]) | .[1][0]) //
      (if ($empty|within_shape($open)) then $open
       elif ($open.element|scalar_kind or scalar_union) and $open.positions=={} then
         {minimum:0,positions:{},element:$open.element}
       else common_prefix($open;$empty) end)
    elif $strict and optional_source($a;$b)!=null then optional_source($a;$b)
    elif $strict and optional_source($b;$a)!=null then optional_source($b;$a)
    elif $strict and ($a|within_shape($b)) then $b
    elif $strict and ($b|within_shape($a)) then $a
    elif $strict and ($a|type)=="array" and ($b|type)=="array" then [$a,$b] | bind_common_prefixes | if .[0]==.[1] then .[0] else join_branch_arrays end
    elif $strict and all([$a,$b][];type=="object" and has("minimum") and has("positions")) then common_prefix($a;$b)
    elif $strict and ($a|type)=="object" and ($a|has("minimum")) and ($b|type)=="array" and $b[0]=="массив" then common_prefix($a;$b)
    elif $strict and ($b|type)=="object" and ($b|has("minimum")) and ($a|type)=="array" and $a[0]=="массив" then common_prefix($b;$a)
    else unresolved_branches end end
  elif .[0]=="равно" then (arity(2)|.[1:]|map(infer_kind($env;$strict))) as $args | "логическое"
  else fuma_integer_arity(.[0]) as $count |
    if $count==0 then null else
    (arity($count)|.[1:]|map(infer_kind($env;$strict))) as $args |
    if ($args|length)==2 and all($args[];scalar_kind) then
      fuma_binary([.[0]]+$args) | if .=="ошибка-аргумента" then error("Неверный тип аргумента") else . end
    else ($args|map(needs("целое"))) as $checked |
      if .[0]=="меньше" then "логическое" elif all($checked[];.=="целое") then "целое" else null end end
    end end |
  if $strict and .==null then
    error({reason:"Не выведен тип вложенного выражения",
           operation:(if ($expr|type)=="array" and ($expr[0]|type)=="string" then $expr[0] else null end),
           form:($expr|type)})
  else . end;

def infer_with($env;$strict;$functions;$lengths;$tree): infer_with($env;$strict;$functions;$lengths;$tree;null);
def infer_with($env;$strict;$functions;$lengths): infer_with($env;$strict;$functions;$lengths;false);
def infer_with($env;$strict;$functions): infer_with($env;$strict;$functions;{});
def infer_kind($env;$strict): infer_with($env;$strict;{});
def binding_kind($env): infer_kind($env;false);

def binding_types($p;$next):
  (reduce getpath($p[:-2])[:$p[-2]][] as $v ({};
    . as $env | .[$v."имя"]=(try ($v."значение"|binding_kind($env)) catch null))) as $env |
  (try (getpath($p)|binding_kind($env)) catch null) as $old |
  ($next|binding_kind($env)) as $new |
  if $old!=null and $old!=$new then error("Не подтверждён тип связки: "+$old) else . end;

# END TYPE CORE
def constructor_order:
  reduce .answer[] as $row (["вход"];
    if ($row."ссылки"-.|length)>0 then error("Нарушен порядок зависимостей")
    else .+[$row."имя"] end);

def graph_order($catalog):
  ({answer:$catalog}|constructor_order) as $names |
  ([."шаги"[0]."аргументы"."граф"."результат"|call_refs([])]-$names|unique) as $missing |
  if $missing==[] then $names
  else error("Неизвестные имена в результате: "+($missing|tojson)) end;
def graph_order: graph_order(binding_catalog);

# Для составной замены наружу выходит только тип результата всего графа.
# Только для вывода типов. Полный набор чтений под общим условием
# равносилен чтениям из выбранного массива с запасными значениями.
# BEGIN TYPE CORE
def grouped_reads:
  # Подстановка длины только при однозначных именах без затенения.
  ([..|arrays|if (.[0]|IN("отобразить","преобразовать-дерево")) then .[2]
                elif (.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) then .[3],.[4]
                elif .[0]=="обойти-множество-целых" then .[4],.[5]
                else empty end] + (."переменные"|map(."имя")|group_by(.)|map(select(length>1)|.[0]))) as $shadow |
  # Канонический адрес вычисляется только для прямых ссылок и фиксированных путей.
  def alias_source:
    (if static_path then .[1] else . end) |
    select(type=="array" and length==2 and .[0]=="переменная" and (.[1]|type)=="string") | .[1];
  any(.. | arrays; .[0]=="без-элемента") as $removal |
  ([."переменные"[] | ."значение" as $v | select(($v|type)=="array" and
     ((($v[1]|type)=="array" and $v==["длина",["переменная",$v[1][1]]] and
       ([$v[1][1],."имя"]-$shadow|length)==2) or
      ($v[0]=="массив" and ($v|length)>1 and ([."имя"]-$shadow|length)==1 and
       (all($v[1:][];type=="string") or all($v[1:][]; exact_safe_integer and fabs<9007199254740991))) or
      ($removal and (."имя" as $id | any($v|alias_source; fuma_source_alias([$id,.,$shadow])))))) |
     {key:."имя",value:$v}]|from_entries) as $constants |
  def address($known):
    if type=="array" and length==2 and .[0]=="переменная" and (.[1]|type)=="string" and
       ($known[.[1]][0]|IN("переменная","путь")) then $known[.[1]] else . end;
  def expand_known($known):
    def resolve($op):
      if type=="array" and length==2 and .[0]=="переменная" and (.[1]|type)=="string" and
         $known[.[1]][0]==$op then $known[.[1]] else . end;
    # В правило FUMA передаются только источники из ветвей данного условия.
    def bind_length($sources):
      if type=="array" and length==2 and .[0]=="длина" then
        (.[1]|address($known)) as $target |
        if .[1]!=$target and fuma_source_member([($target|tojson),$sources]) then .[1]=$target else . end
      else . end;
    if $known=={} then . else walk(
      if type=="array" and length==3 and .[0]=="равно" then .[1:] |= map(resolve("длина"))
      elif type=="array" and length==4 and .[0]=="отобразить" then .[1] |= resolve("массив")
      elif type=="array" and .[0]=="без-элемента" and length==3 then
        .[1] |= address($known) | (.[1]|tojson) as $source |
        if (.[2]|type)=="array" and .[2][0]=="вычесть" and (.[2]|length)==3
        then .[2][1] |= bind_length([$source]) else . end
      elif $removal and type=="array" and .[0]=="если" and length==4 and (.[1]|length_test(false)) then
        ([.[2:] | .. | arrays | select(.[0]=="без-элемента") | .[1] | tojson]) as $sources |
        .[1][1:] |= map(bind_length($sources)) |
        (.[1]|length_test(false)|.[1][1]) as $field |
        if ($field|static_path) and fuma_source_member([($field|tojson),$sources]) then
          .[2:] |= walk(if static_path and .[1]!=$field and
            fuma_source_member([ (.[1]|address($known)|tojson), [($field|tojson)] ])
          then .[1]=$field else . end)
        else . end
      else . end) end;
  (if $constants=={} then . else
    (reduce ."переменные"[] as $v ({known:{},vars:[]};
      .known as $known | .vars+=[$v|."значение"|=expand_known($known)] |
      $v."имя" as $key | if $constants[$key]!=null then .known[$key]=($constants[$key]|address($known)) else . end)) as $state |
    ."переменные"=$state.vars | ."результат"|=expand_known($state.known)
  end) |
  # В равенствах копии для анализа ставим длину поля первой, числовой литерал последним.
  walk(length_test(false) // .) |
  ."переменные" as $vars |
  ([$vars[] | ."значение" as $v |
    select($v|length_test(true)) |
    {key:."имя",value:$v}] | from_entries) as $guards |
  if $guards=={} then . else
    ([$vars[] | ."значение" as $v |
      select(($v|type)=="array" and $v[0]=="если" and ($v[1]|type)=="array" and
             $v[1][0]=="переменная" and ($v[2]|type)=="array" and ($v[3]|type)=="number") |
      $guards[$v[1][1]] as $g | select($g!=null and
        $v==["если",["переменная",$v[1][1]],["путь",$g[1][1],$v[2][2]],$v[3]]) |
      {name:."имя",guard:$g,index:$v[2][2],fallback:$v[3]}] |
      group_by(.guard) | map(sort_by(.index) | .[0].guard[2] as $n |
        select(length==$n and map(.index)==[range(length)]) |
        (["массив"]+map(.fallback)) as $fallback |
        .[] | {key:.name,value:["путь",["если",.guard,.guard[1][1],$fallback],.index]}) |
      from_entries) as $reads |
    (reduce $vars[] as $var ({seen:{},vars:[]};
      $var."имя" as $k | $var."значение" as $expr |
      (try $expr[1][1] catch null) as $key |
      (if ($key|type)=="string" then .seen[$key] else null end) as $guard |
      .vars += [if $guard!=null and $expr[0]=="если" and $expr[1]==["переменная",$key] and
                   ($expr|.[1]=$guard|(guarded_read=="целое")) and ([$k,$key,$guard[1][1][1]]-$shadow|length)==3
                then $var|."значение"=($reads[$k] // ($expr|.[1]=$guard))
                else $var end] |
      .seen[$k]=$guards[$k])) as $state |
    ."переменные"=$state.vars
  end;

# FUMA задаёт начало и число дочерних выражений. −1 означает весь остаток.
def result_nodes($test;$array):
  recurse(select(type=="array" and (.[0]|type)=="string") |
    fuma_result_walk([.[0],$test,$array]) as [$start,$count] |
    .[$start:(if $count<0 then length else $start+$count end)][]) | arrays;

# До передачи в типизированное правило исключаем сравнения разных типов JSON.
def checked_ranges:
  def bound($key):
    if has($key)|not then ["нет",0]
    elif .[$key]|exact_safe_integer then ["целое",.[$key]]
    else ["ошибка",0] end;
  map(bound("lower") as $lo | bound("upper") as $hi |
    if .kind=="массив" and (.minimum|covers_length(0)|not) then
      error("Некорректная минимальная длина "+(.path|tostring))
    elif fuma_valid_bounds([.kind=="целое",$lo[0],$hi[0],$lo[1],$hi[1]]) then .
    else error("Некорректный диапазон индекса "+(.path|tostring)) end);
def merge_integer_rules:
  checked_ranges | map(select(has("upper"))) as $ranges |
  if $ranges==[] then .[0] else
    ($ranges|map([.lower,.upper])) as $pairs |
    fuma_intersect_bounds([$pairs[0],$pairs[1:]]) as [$lo,$hi,$empty] |
    $ranges[0] |
    if $empty then error("Пустое пересечение диапазонов "+(.path|tostring))
    else .lower=$lo | .upper=$hi end
  end;

def graph_requirements($infer_sums;$known;$contract;$output):
  # Одинаковые требования FUMA для прямых аргументов и именованных связок.
  def arguments_with_demand($expected):
    fuma_demand([.[0],fuma_integer_arity(.[0])!=0,($expected // "любое")]) as $args |
    . as $op | range(1;length) as $i |
    {expr:$op[$i],kind:$args[if $i==1 then 0 else 1 end],slot:$i};
  # Адаптер передаёт условие тому же уточнителю, что и вывод результата.
  def argument_contract($env;$slot):
    if $contract==null or .[0]!="если" then null else
      (.[1]|length_test(false)) as $test |
      (if ($test[1]|type)=="array" and $test[1][0]=="длина"
       then $test[1][1]|origin($env) else null end) as $path |
      fuma_requirement_scope([.[0],$slot,($contract|result_vector),
        ($path|source_depth),($env."вход"==[]),true]) as $scope |
      if $scope=="вход" then null
      else ($test | .[1][1]=(["переменная","вход"] | if $path==[] then . else ["путь",.]+$path end) |
        branch_environment({"вход":$contract};$scope=="да"))."вход" end
    end;
  def member($guards):
    if type=="array" and length==3 and .[0]=="путь" and (.[1]|type)=="array" and
       .[1][0]=="переменная" and (.[2]|type)=="number" and .[2]>=0 and (.[2]|exact_safe_integer) then
      $guards[.[1][1]] as $g |
      if $g!=null and $g.shape[.[2]]=="массив" then
        {path:$g.path,outer:($g.shape|length),index:.[2],parent:$g.parent}
      else null end
    else null end;
  def wrap_member($m):
    {path:$m.path,kind:"массив",minimum:0,nested:[{outer:$m.outer,index:$m.index,rule:.}]} |
    if $m.parent==null then . else .path=[] | wrap_member($m.parent) end;
  def argument($guards;$members):
    if type=="array" and .[0]=="переменная" then $members[.[1]] else member($guards) end;
  # Имя допуска раскрывается только для уникальных связок результата.
  def guarded_members($members;$defs):
    result_nodes(false;true) | select(.[0]=="если") |
    (if (.[1]|type)=="array" and .[1][0]=="переменная" then $defs[.[1][1]] else .[1] end) as $test |
    (if ($test|type)=="array" and $test[0]=="если" then
       (true,false) as $yes | select(($test|branch_fact($yes))=="да") |
       {guard:($test[1]|length_test(true)),branch:(if $yes then 2 else 3 end)}
     elif ($test|length_facts!=[]) then $test|length_facts[] | {guard:.,branch:2}
     else {guard:($test|length_test(true)),branch:2} end) as $proof |
    $proof.guard as $guard |
    select($guard!=null) | $guard[1][1] as $v | $guard[2] as $n |
    $members[$v[1]] as $m | select($m!=null and ($n|exact_safe_integer) and $n<9007199254740991) |
    .[$proof.branch] | result_nodes(true;true) |
    (if .[0]=="меньше" then .[1:][] | {read:.}
     elif .[0]=="вызвать" then
       $known[.[2:4]|tojson].rules as $rules |
       {read:.[4],rules:$rules},
       (.[4] as $arg | $rules[]? as $rule |
        (reduce $rule.path[] as $i ($arg;
          if .==$v then ["путь",$v,$i]
          elif type=="array" and .[0]=="массив" and ($i|type)=="number" and
               ($i|exact_safe_integer) and $i>=0 and $i<length-1 then .[$i+1]
          else null end)) as $read |
        {read:$read} +
        (if $rule.kind=="массив" then {rules:[$rule|.path=[]]}
         elif $rule.kind=="целое" and ($rule|keys)==["kind","path"] then {} else empty end))
     else empty end) |
    select((.read|type)=="array" and .read==["путь",$v,.read[2]]) |
    .read[2] as $i | select(($i|type)=="number" and ($i|exact_safe_integer) and fuma_index([$i,$i,$n])) |
    (if has("rules") then
       select(any(.rules[]?; .path==[] and .kind=="массив")) |
       .rules[] | select(.kind=="массив") |
       {nested:[{outer:$n,index:$i,rule:.}]}
     else {columns:[{size:$n,index:$i}]} end) |
    {path:[],kind:"массив",minimum:0} + . | wrap_member($m);
  def member_calls($guards;$members;$tuples):
    def transfer($rule):
      argument($guards;$members) as $m |
      if $m!=null then $rule | wrap_member($m)
      elif type=="array" and .[0]=="переменная" and $tuples[.[1]]!=null then
        $tuples[.[1]] as $items |
        $rule.nested[]? | select(.outer==($items|length)) |
        $items[.index] as $child | select($child!=null) | .rule | wrap_member($child)
      else empty end;
    result_nodes(false;false) | select(.[0]=="вызвать") |
    $known[.[2:4]|tojson].rules[]? as $rule | select($rule.kind=="массив") |
    .[4] |
    if type=="array" and .[0]=="массив" then
      . as $arg |
      (if $rule.path==[] then $rule.nested[]? | select(.outer==($arg|length)-1)
       elif ($rule.path|length)==1 and ($rule.path[0]|type)=="number" and $rule.minimum==0 then
         {index:$rule.path[0],rule:($rule|.path=[])}
       else empty end) |
      . as $entry | $arg[$entry.index+1] | transfer($entry.rule)
    elif type=="array" and .[0]=="переменная" and ($rule.path|length)==1 and $rule.minimum==0 then
      (["путь",.,$rule.path[0]]|member($guards)) as $m |
      select($m!=null) | $rule | .path=[] | wrap_member($m)
    else select($rule.path==[] and $rule.minimum==0) | transfer($rule) end;
  def project($env;$rule):
    (reference_origin($env)|origin_options) as $base |
    if ($base|type)=="array" then $rule | .path=$base+.path
    elif ($base|type)=="object" then $base.expr|project($base.scope;$rule)
    elif type=="object" and ($rule.path[0]|type)=="string" and has($rule.path[0])
    then .[$rule.path[0]]|project($env;$rule|.path|=.[1:])
    elif type=="array" and .[0]=="если" then .[2:4][]|project($env;$rule)
    elif type=="array" and .[0]=="массив" and ($rule.path[0]|type)=="number"
    then .[$rule.path[0]+1]|project($env;$rule|.path|=.[1:])
    elif mapped_position and $rule.path==[] and ($rule.element|scalar_vector(true) or scalar_kind) then
      .[3][2] as $i | .[1] | project($env;{path:[],kind:"массив",minimum:0,
        element:{minimum:($i+1),positions:{($i|tostring):$rule.element}}})
    elif type=="array" and .[0]=="соединить-массивы" and $rule.path==[] and $rule.element!=null then
      .[1:][] | project($env;{path:[],kind:"массив",minimum:0,element:$rule.element})
    elif type=="array" and .[0]=="массив" and $rule.path==[] and ($rule.element|row_requirement) then
      .[1:][] | $rule.element.positions as $fields |
      ($fields|to_entries[]) as $field | project($env;{path:[($field.key|position_number)]} +
        (if ($field.value|scalar_vector(true)) then {kind:"массив",minimum:0,element:$field.value.element}
         else {kind:$field.value} end))
    elif type=="array" and .[0]=="массив" and $rule.path==[] and $rule.kind=="массив" then
      (length-1) as $n |
      . as $items |
      (($rule.shapes // []) | forms_by_length($n;true)[] | to_entries[] | select(.value!="любое") | . as $item |
       $items[$item.key+1] | project($env;
         if $item.value=="массив" then {path:[],kind:"массив",minimum:0}
         else {path:[],kind:$item.value} end)),
      ($rule.nested[]? | select(.outer==$n) | . as $entry |
       $items[$entry.index+1] | project($env;$entry.rule)),
      ((($rule.element | select(scalar_kind)), (if any($rule.whenLength[]?;.==$n) then "целое" else empty end)) as $kind |
       .[1:][] | project($env;{path:[],kind:$kind}))
    else empty end;
  def constraints($env;$expected):
    if type=="object" then .[]|constraints($env;null) else
    select(type=="array") |
    (origin($env) as $path | select($path!=null and $expected!=null) |
      {path:$path,kind:$expected} +
      (if $expected=="объект" then {fields:[]} elif $expected=="массив" then {minimum:0} else {} end)),
    (if .[0]=="путь" then
       (select(length==3 and (.[2]|type)=="array" and .[2][0]=="переменная" and ($expected|scalar_kind)) |
        .[1] | project($env;{path:[],kind:"массив",minimum:0,element:$expected})),
       (origin($env) | select(.!=null) as $p | range(0;($p|length)) as $i |
         if ($p[$i]|type)=="string" then {path:$p[:$i],kind:"объект",fields:[$p[$i]]}
         else {path:$p[:$i],kind:"массив",minimum:($p[$i]+1)} end),
       (.[1:][]|constraints($env;null)),
       (select(length==3 and (.[1]|type)=="array" and .[1][0]=="массив") |
        (.[2]|origin($env)) as $key | select($key!=null) |
        if (.[1]|length)<2 then error("Пустая таблица")
        else {path:$key,kind:"целое",lower:0,upper:((.[1]|length)-2)} end)
     elif guarded_read=="строка" then . as $read | .[2][1]|origin($env)|select(.!=null)|
       {path:.,kind:"массив",minimum:0,columns:[{size:$read[1][2],index:$read[2][2],kind:($read|guarded_read)}]}
     elif guarded_read=="массив" and .[1][2]==1 and .[2][2]==0 and (.[2][1]|origin($env))!=null then
       .[2][1]|origin($env)|
       {path:.,kind:"массив",minimum:0,shapes:[["массив"]]}
     elif (guarded_read=="целое") then
       .[1][2] as $n | .[2][2] as $i |
       .[2][1]|origin($env)|select(.!=null)|
       {path:.,kind:"массив",minimum:0,columns:[{size:$n,index:$i}]}
     elif .[0]=="если" or fuma_integer_arity(.[0])!=0 or (.[0]|IN("массив","равно","путь-или-null")) then
       (. as $op | arguments_with_demand($expected) | .kind as $k | .slot as $slot |
        ($op|argument_contract($env;$slot)) as $local |
        .expr|constraints($env;if $k=="любое" then null else $k end) |
        if $local==null or $local==$contract then .
        else . as $rule | try (check_input([$rule];$local)|empty) catch $rule end),
       (select(.[0]=="если") | guarded_shape as $shape | select($shape!=null) | .[2]|origin($env)|select(.!=null) |
         {path:.,kind:"массив",minimum:0} +
         (if any($shape[];.=="массив") then {shapes:[$shape]} else {whenLength:[($shape|length)]} end))
     elif .[0]=="преобразовать-дерево" and length==4 then
       .[2] as $local | (.[1]|constraints($env;null)), (.[3]|constraints($env|del(.[$local]);null))
     elif .[0]=="свернуть-массивы-дерева" and length==6 then
       .[3:5] as $locals | (.[1]|constraints($env;null)), (.[2]|constraints($env;$expected)),
       (.[5]|constraints($env|del(.[$locals[0]],.[$locals[1]]);null))
     elif .[0]=="свернуть-массив" and length==6 then
       .[4] as $state | (.[2]|constraints($env;$expected)),
       # Адаптер к требованию шага на FUMA. Неизвестный тип оставляет общий обход.
       (select((.[5]|type)=="array" and (.[5]|length)==3 and (.[5][2]|exact_safe_integer)) |
        select(.[2]|type=="string" or type=="number" or .==["истина"] or .==["ложь"] or .==["null"]) |
        (.[2]|infer_kind({};true)) as $initial |
        select($initial|scalar_kind) |
        fuma_fold_demand([.[0],$initial,.[3],.[4],.[5]]) as $field |
        select($field!=[]) | .[1] | project($env;{path:[],kind:"массив",minimum:0,
          element:{minimum:($field[0]+1),positions:{($field[0]|tostring):$field[1]}}})),
       (["отобразить",.[1],.[3],.[5]] | constraints($env|del(.[$state]);null))
     elif .[0]=="отобразить" and (.[2]|type)=="string" then
       .[2] as $name | (.[1]|constraints($env;"массив")),
       (select((.[1]|type)=="array" and .[1][0]=="массив" and (.[1]|length)>1 and
               all(.[1][1:][];exact_safe_integer)) |
        .[3] | if type=="array" and .[0]=="равно" then .[1:][] else . end |
        select(type=="array" and .[0]=="путь" and length>3 and .[-1]==["переменная",$name]) |
        .[:-1] | select(static_path) | constraints($env|del(.[$name]);"массив")),
       (if literal_key_map then
          (.[1][1:]|unique[]) as $key | .[3] | bind_field($name;$key)
        else .[3] end | constraints($env|del(.[$name]);null)),
       (.[1] as $source | .[3] as $body |
        .[3]|constraints({($name):[]};null) |
        if .path==[] and .kind=="массив" and .minimum>0 and
           $body==["путь",["переменная",$name],.minimum-1] then
          {path:[],kind:"массив",minimum:0,element:{minimum:.minimum,positions:{}}}
        elif .path==[] and .kind=="массив" and .minimum==0 and (.element|scalar_kind) then
          {path:[],kind:"массив",minimum:0,element:{minimum:0,positions:{},element:.element}}
        elif (.kind|scalar_kind|not) and (.kind!="с-длиной" or .path==[]) then empty
        elif .path==[] then {path:[],kind:"массив",minimum:0,element:.kind}
        elif (.path|length)==1 and (.path[0]|exact_safe_integer and .>=0 and .<9007199254740991) and (has("upper")|not) then
          {path:[],kind:"массив",minimum:0,
           element:{minimum:(.path[0]+1),positions:{(.path[0]|tostring):.kind}}}
        else empty end | . as $rule | $source|project($env;$rule))
     elif (.[0]|IN("соединить-массивы","индекс-равных")) then .[1:][]|constraints($env;"массив")
     elif fuma_value_result(.[0])!="" then .[1]|constraints($env;null)
     elif (fuma_string_signature(.[0])[0]!="") then
       fuma_string_signature(.[0]) as $sig |
       (.[1]|constraints($env;$sig[0])),
       (select($sig[3]=="аргумент") | .[2] | constraints($env;$sig[2])),
       (select($sig[3]=="пара-ASCII") | .[2,3] | constraints($env;"целое")),
       (select($sig[3]=="повтор") | .[2:][] | constraints($env;$sig[0])),
       (select($sig[3]!="" and $sig[3]!="аргумент" and $sig[3]!="пара-ASCII" and $sig[3]!="повтор") | .[2] | constraints($env;"массив"),
         project($env;{path:[],kind:"массив",minimum:0,element:$sig[3]}))
     elif .[0]=="длина" then .[1]|constraints($env;"с-длиной")
     elif .[0]=="вызвать" then
       $known[.[2:4]|tojson] as $fn |
       .[4] | constraints($env;if $fn.arg=="JSON" then null else $fn.arg end),
       ($fn.rules[]? as $rule | project($env;$rule))
     elif (.[0]|IN("сумма","префиксные-суммы")) then
       (.[1]|constraints($env;null)),
       (select($infer_sums) | .[1]|origin($env)|select(.!=null) |
        {path:.,kind:"массив",minimum:0,element:"целое"})
     else empty end) end;
  ."шаги"[0]."аргументы"."граф" |
  grouped_reads | (."переменные"|map({key:."имя",value:."значение"})|from_entries) as $defs |
  fuma_result_demand([(."результат"[0]? // ""),$output]) as $demand |
  # Граф FUMA задаёт тип первого и остальных аргументов.
  def demanded($expected):
    if type=="object" then .[]|demanded("любое")
    elif type!="array" then empty
    elif .[0]=="переменная" then select($expected!="любое") | {name:.[1],kind:$expected}
    elif (.[0]|IN("свернуть-массив","свернуть-массивы-дерева")) then
      .[3:5] as $locals | (if .[0]=="свернуть-массив" then "массив" else "любое" end) as $source |
      (.[1]|demanded($source)), (.[2]|demanded($expected)),
      (.[5]|demanded("любое")|select(fuma_free_name([.name,$locals])))
    elif (.[0]|IN("отобразить","преобразовать-дерево")) then
      .[2] as $local | (.[1]|demanded("любое")), (.[3]|demanded("любое")|select(fuma_free_name([.name,[$local]])))
    else arguments_with_demand($expected) | .kind as $k | .expr|demanded($k) end;
  (if (."переменные"|length)!=($defs|length) then {} else
    reduce ([{expr:."результат"}]+([."переменные"[]|{expr:."значение",name:."имя"}]|reverse))[] as $item ({};
      (if $item.name==null then $demand else .[$item.name] // "любое" end) as $expected |
      reduce ($item.expr|demanded($expected)) as $use (.;
        if .[$use.name]!=null and .[$use.name]!=$use.kind then error("Несовместимые требования к связке "+$use.name)
        else .[$use.name]=$use.kind end))
  end) as $required |
  (if (."переменные"|length)==($defs|length) then $defs else {} end) as $stable |
  # Стираем только непосредственные аргументы равенства в копии для анализа.
  # Любое иное чтение связки или всей строки сохраняет исходное требование.
  def comparison_shape($name;$shape):
    ["переменная",$name] as $row |
    def read: type=="array" and length==3 and .[0]=="путь" and .[1]==$row
      and (.[2]|type)=="number";
    ([$defs|to_entries[] | select(.value|read) | ["переменная",.key]]) as $aliases |
    walk(if type=="array" and .[0]=="равно" and length==3 then
           .[1:] |= map(. as $arg | if read or any($aliases[];.==$arg) then null else . end)
         elif type=="array" and length==5 and .[0]=="вызвать" then
           $known[.[2:4]|tojson].rules as $rules |
           if ($rules|length)==1 and ($rules[0].shapes|length)==1 and
              $rules[0]=={path:[],kind:"массив",minimum:0,shapes:$rules[0].shapes} then
             $rules[0].shapes[0] as $fields |
             if .[4]==$row and ($shape|length)==($fields|length) then
               .[4]=["массив", (range(0;($fields|length)) | select($fields[.]!="любое") | ["путь",$row,.])]
             elif (.[4]|type)=="array" and .[4][0]=="массив" and (.[4]|length)==1+($fields|length) then
               .[4] |= (to_entries|map(if .key>0 and $fields[.key-1]=="любое" and (.value|read)
                                        then null else .value end))
             else . end
           else . end
         else . end) as $uses |
    ($uses | ."переменные" |= map(. as $v |
      if (."значение"|read) and (any($uses|..|arrays;.==["переменная",$v."имя"])|not)
      then ."значение"=null else . end)) |
    [..|arrays|select(read)|.[2]] as $keep |
    (walk(if read then null else . end)|any(..|arrays;.==$row)) as $whole |
    [$shape|to_entries[] | fuma_position_demand([$whole,.key,.value,$keep])];
  . as $body |
  (reduce ."переменные"[] as $v ({env:{"вход":[]},items:[],guards:{},members:{},tuples:{}};
    .env as $env |
    .items+=[$v."значение"|constraints($env;$required[$v."имя"]) |
      if (.whenLength!=null or .shapes!=null) and .path==[] and ($v."значение"|guarded_shape)!=null
         and $v."значение"[2]==["переменная","вход"] and ($stable|length)>0 then
        ($v."значение"|guarded_shape) as $original |
        ($body|comparison_shape($v."имя";$original)) as $shape |
        if $shape==$original then . else del(.whenLength) | .shapes=[$shape] end
      else . end] |
    # Для требований к позициям достаточно внутренней проверки с тем же отказом.
    $v."значение" as $raw |
    (if ($raw|type)=="array" and $raw[0]=="если" and ($raw[2]|guarded_shape)!=null and $raw[3]==$raw[2][3]
     then $raw[2] else $raw end) as $x |
    ($x|guarded_shape) as $shape |
    # После фильтра «длина равна n или пусто» только форма длины n
    # может требовать поля исходного элемента. Не переносим безусловные чтения.
    (if ($raw|type)=="array" and $raw[0]=="если" and $raw[3]==["массив"] and
        ($raw[2]|type)=="array" and $raw[2][0]=="если" then $raw[2] else $raw end) as $filter |
    .members as $prior | .guards as $known |
    if ($filter|type)=="array" and $filter[0]=="если" and $filter[3]==["массив"] and
       ($filter[1]|type)=="array" and ($filter[1][2]|exact_safe_integer and .>0) and
       $filter[1]==["равно",["длина",$filter[2]],$filter[1][2]]
    then .filtered[$v."имя"]={size:$filter[1][2],member:($filter[2]|argument($known;$prior))}
    else del(.filtered[$v."имя"]) end |
    .members as $current | .items+=[$x|guarded_members($current;$stable)] |
    if ($x|(guarded_read=="массив")) and .members[$x[2][1][1]]!=null then
      .members[$x[2][1][1]] as $m |
      .members[$v."имя"]={path:$m.path,outer:$x[1][2],index:$x[2][2],parent:$m}
    elif ($x|(guarded_read=="массив")) and $x[1][2]==1 and $x[2][2]==0 and ($x[2][1]|origin($env))!=null then
      .members[$v."имя"]={path:($x[2][1]|origin($env)),outer:1,index:0}
    elif ($x|(guarded_read=="целое")) then
      if .members[$x[2][1][1]]!=null then
        .members[$x[2][1][1]] as $m |
        .items+=[{path:[],kind:"массив",minimum:0,columns:[{size:$x[1][2],index:$x[2][2]}]} | wrap_member($m)]
      else . end |
      $defs[$x[2][1][1]] as $row |
      if ($row|type)=="array" and $row[0]=="если" and ($row[3]|type)=="array" and
         $row[3][0]=="путь" and (try (($row[3][2][1][1]|type)=="string" and fuma_tail_offset($row[3][2])) catch false) then
        $row[3][2] as $idx | ($defs[$idx[1][1]]|tail_info($defs)) as $tail |
        .members[$tail.tailOf // ""] as $m |
        if $m!=null and $idx[2]<$tail.window and $row[3][1]==["переменная",$tail.tailOf] then
          .items+=[{path:[],kind:"массив",minimum:0,suffix:[{window:$tail.window,back:$idx[2],
            size:$x[1][2],index:$x[2][2]}]} | wrap_member($m)]
        else . end
      else . end
    elif $shape!=null then
      ($x[2]|origin($env)) as $base |
      .guards as $guards | .members as $members |
      (if ($x[2]|type)=="array" and $x[2][0]=="переменная" then .filtered[$x[2][1]] else null end) as $filtered |
      (if $filtered!=null and $filtered.size==($shape|length) then $filtered.member
       else ($x[2]|argument($guards;$members)) end) as $m |
      if $base!=null then .guards[$v."имя"]={path:$base,shape:$shape}
      elif $m!=null then
        .guards[$v."имя"]={path:$m.path,shape:$shape,parent:$m} |
        .items+=[({path:[],kind:"массив",minimum:0} +
          (if any($shape[];.=="массив") then {shapes:[$shape]} else {whenLength:[($shape|length)]} end)) | wrap_member($m)]
      else . end
    elif ($x|type)=="array" and $x[0]=="вызвать" then
      .guards as $guards | .members as $members | .tuples as $tuples | .items+=[$x|member_calls($guards;$members;$tuples)]
    else .guards as $guards | .members[$v."имя"]=($x|member($guards)) end |
    # Сохраняем происхождение позиций на момент сборки именованного массива.
    .guards as $guards | .members as $members |
    if ($x|type)=="array" and $x[0]=="массив" then
      .tuples[$v."имя"]=($x[1:]|map(argument($guards;$members)))
    else del(.tuples[$v."имя"]) end |
    .env[$v."имя"]=($v."значение"|resolve_argument($env;[])))) as $state |
  ($state.items+[."результат"|
      (. as $read | arrays | .[2] | select(exact_safe_integer and .<9007199254740991) as $i |
       ($read[1]|arrays|.[1]|strings) as $name | ($stable[$name]|arrays) as $op |
       fuma_read_minimum([$i,fuma_source_minimum([($i+1),[fuma_min_length([$op[0],0])]]),$op[1],$read,$name])[]),
      guarded_members($state.members;$stable),constraints($state.env;if $demand=="любое" then null else $demand end),member_calls($state.guards;$state.members;$state.tuples)]) |
  group_by(.path) | map(
    (if any(.[];.kind!="с-длиной") and all(.[];.kind|has_length_kind)
     then map(select(.kind!="с-длиной")) else . end) |
    if (map(.kind)|unique|length)>1 then error("Несовместимые требования к входу "+(.[0].path|tostring))
    elif .[0].kind=="объект" then (map(.fields[])|unique) as $keys | .[0]+{fields:$keys}
    elif .[0].kind=="массив" then merge_array_rules
    elif any(.[];has("upper") or has("lower")) then merge_integer_rules
    else max_by(.minimum) end) |
  . as $rules | map(. as $r |
    if any($rules[]; has("element") and .path==$r.path[:-1] and
           ($r.path|length)>0 and .element!=$r.kind)
    then error("Тип позиции несовместим с типом элементов массива") else . end);

def graph_requirements($infer_sums;$known;$contract): graph_requirements($infer_sums;$known;$contract;"любое");
def graph_requirements($infer_sums;$known): graph_requirements($infer_sums;$known;null);

def data_kind($fields):
  if type=="array" then ["массив",map(data_kind($fields))]
  elif type=="object" and $fields=="выход" then ["объект",map_values(data_kind($fields))]
  elif type=="object" then
    (map_values(data_kind($fields)) | if $fields then {fields:keys,positions:.} else "объект" end)
  elif type=="boolean" then "логическое"
  elif type=="null" then "пусто"
  elif type=="string" or type=="number" then infer_kind({};true)
  else error("Неизвестный тип данных контракта") end;

def data_kind: data_kind(false);

# Привязка результата к графу «избыточность-позиций». Ошибочный ключ
# передаётся как −1, чтобы ни одна позиция не пропала при упаковке.
def canonical_vector_result:
  if type=="object" and (.positions|type=="object" and length>0) and
     (.positions={} | result_vector) then
    .element as $element |
    if fuma_redundant_positions([.minimum,
        (.positions|to_entries|map([(try (.key|position_number) catch -1),.value==$element]))])
    then .positions={} else . end
  else . end;

def graph_kind($initial;$functions;$catalog):
  # Только у результата с пустой ветвью отказа оба чтения требуют ненулевой маски.
  # Имена берём из связей графа. Незнакомая форма оставляет обычный вывод.
  def mask_ranges:
    def ref($x): $x==["переменная",$x[1]] and ($x[1]|type)=="string";
    try (
      ."результат" as $out | $out[1][1] as $mask |
      (."переменные"|map({key:."имя",value:."значение"})|from_entries) as $defs |
      $defs[$mask[1]] as $pick | $pick[2][1][1] as $bit |
      $pick[2][2][1] as $row | $defs[$row[1]] as $guard | $guard[2] as $plan |
      $defs[$plan[1]] as $call | $functions[$call[2:4]|tojson].rows as $rows |
      $out[3][2][2] as $no | $out[3][3][2] as $yes |
      $defs[$yes[1]][1] as $pair | $defs[$pair[1]] as $split |
      $split[2] as $first | $split[3][1] as $total |
      if ($defs|length)==(."переменные"|length) and
         all(($mask,$bit,$row,$plan,$no,$yes,$pair,$first);ref(.)) and
         $out==["если",["равно",$mask,0],["массив"],$out[3]] and
         $pick==["если",$pick[1],["если",["равно",$bit,0],["путь",$row,1],
           ["если",["равно",$bit,1],["путь",$row,2],0]],0] and
         $guard==["если",["равно",["длина",$plan],3],$plan,["массив",0,0,0]] and
         $call[0]=="вызвать" and ($rows|type)=="array" and
         $defs[$first[1]]==["путь",$row,0] and
         $split==["если",["равно",$bit,1],$first,["вычесть",$total,$first]] and
         ($total|type)=="number" and $total>=0 and $total<=65535 and
         $defs[$yes[1]]==["побитовое-и",$pair,$mask] and
         $defs[$no[1]]==["вычесть",$pair,$yes]
      then
        [$rows|forms_by_length(3;true)[]|fuma_mask_indices(.+[$total])] as $indices |
        if $indices==[] then {} else
          def bounds: {lower:min,upper:max};
          {($no[1]):([$indices[]|.[0,2]]|bounds),($yes[1]):([$indices[]|.[1,3]]|bounds)}
        end
      else {} end
    ) catch {};
  graph_order as $order |
  ."шаги"[0]."аргументы"."граф" |
  ."переменные" as $rows |
  grouped_reads | (if any($functions[];has("rows")) then mask_ranges else {} end) as $ranges |
  body_kind($initial;
    .env as $base |
    (if .final and all($ranges|keys[]; . as $k | ($initial|has($k)|not) and $base[$k]=="целое")
     then $base+$ranges else $base end) as $scope |
    .env=$scope | evaluate_with_fields($rows;$catalog;
      . as $ctx | .expr | infer_with($ctx.env;true;$functions;$ctx.lengths;false;$ctx))) |
  canonical_vector_result;
def graph_kind($initial;$functions): graph_kind($initial;$functions;(."определения" // []));

# Индекс хранится ключом. Большой индекс не требует заполнения промежутков.
def definition_key: [."идентификатор",."версия"]|tojson;
def definition_order:
  def key: definition_key;
  key as $root | (."определения" // []) as $defs |
  if ($defs|type)!="array" or ($defs|length)>32 or
     ($defs|map(key)|unique|length)!=($defs|length) or any($defs[];
       key==$root or (."идентификатор"|type)!="string" or ."идентификатор"=="" or
       (."версия"|type)!="number" or ."версия"<1 or ."версия">1000000 or
       (."версия"|exact_safe_integer|not) or ."граф"."схема"!="fuma.граф-JSON.2")
  then error("Некорректный набор определений") else . end |
  {pending:$defs,done:{},order:[]} |
  until(.pending==[];
    .done as $known |
    ([.pending[] | select(all(."граф"|..|arrays|select(.[0]=="вызвать");
      (.[2:4]|tojson) as $k | $known|has($k)))][0]) as $d |
    if $d==null then error("Цикл или отсутствующая версия определения")
    else .done[($d|key)]=true | .pending-=[$d] | .order+=[$d] end) | .order;

def located_failure($doc):
  (if type=="object" then . else {reason:.} end) |
  .definition //= [$doc."идентификатор",$doc."версия"];

# Разделяем только верхние проверки длины входа. Вложенные области имён
# и тела операторов остаются нетронутыми. null обозначает остальные длины.
def length_cases($known):
  def guard:
    if type=="array" and length==4 and .[0]=="если" and (.[1]|type)=="array" and
       (.[1][2]|type)=="number" and (.[1][2]|exact_safe_integer) and (.[1][2]|fabs)<9007199254740991 and
       fuma_input_branch([.[1],.[1][2],-1])=="нет"
    then .[1][2] else null end;
  def select_case($n;$sizes):
    guard as $k |
    if $k==null or ($sizes|index($k))==null then .
    elif fuma_input_branch([.[1],$k,($n // -1)])=="да" then .[2]
    else .[3]|select_case($n;$sizes) end;
  graph_order as $order |
  ."шаги"[0]."аргументы"."граф" |= grouped_reads |
  ([."шаги"[0]."аргументы"."граф"."переменные"[]."значение" |
    select(guard!=null and .[2]==["переменная","вход"] and (.[3]|guard)!=null) |
    recurse(select(guard!=null)|.[3]) | guard | numbers] | unique) as $sizes |
  if ($sizes|length)<2 then null else
    [($sizes[],null) as $n |
      ."шаги"[0]."аргументы"."граф"."переменные"[]."значение" |=
        select_case($n;$sizes) |
      graph_requirements(true;$known) as $rules |
      [$rules[] |
        (.path==[]) as $root |
        (if $root then (if .kind=="с-длиной" then 0 else .minimum end) else .path[0] end) as $i |
        (if $root then (keys-["path","kind","minimum"]|length)>0 else has("upper") end) as $extra |
        if ($i|type)!="number" or ($i|exact_safe_integer|not) or ($i|fabs)>=9007199254740991
        then error("Нужна точная позиция требования") else
          fuma_branch_requirement([($n // -1),$root,.kind,$i,$extra]) as $action |
          if $action=="учтено" then empty
          elif $action=="вложить" then {outer:$n,index:$i,rule:(.path|=.[1:])}
          else error("Требования не ограничены выбранной длиной") end
        end] as $nested |
      # Для точной длины раскрываем позиции в пределах бюджета форм.
      # В общей ветви длина остаётся неизвестной.
      (environment_for($rules) |
        if $n==0 or ($n!=null and fuma_shape_step([1,$n])>0) then
          ."вход" |= (if type=="object" and has("positions") then . else {positions:{}} end |
            ["массив",[range(0;$n) as $i | at_position($i)]])
        else . end) as $initial |
      {result:graph_kind($initial;$known),nested:$nested}] |
    {requirements:[{path:[],kind:"массив",minimum:0,nested:([.[].nested[]]|unique)}],
     result:["варианты-массива",([.[].result|array_shapes]|unique)]}
  end;

def compared_lengths($name):
  if type=="array" and length==4 and .[0]=="если" and
     (.[1]|type)=="array" and (.[1]|length)==3 and (.[1][0]|type)=="string" then
    .[1] | ["переменная",$name] as $v |
    fuma_length_operand([.[0],.[1]==$v,.[2]==$v]) as $side |
    (if $side==0 then null else .[$side] end) |
    if type=="array" and .[0]=="массив" and
       all(.[1:][];exact_safe_integer and .>=0 and .<9007199254740991)
    then .[1:] else null end
  else null end;

def length_vectors:
  ."переменные" as $vars | $vars[] as $v | $v."значение" as $e |
  select(($e|type)=="array" and $e[0]=="массив" and ($e|length)>1 and
         all($e[1:][];type=="array" and length==2 and .[0]=="длина") and
         ([$vars[]|select(."имя"==$v."имя")]|length)==1) | $v;

# Если длины измерены по прямым путям входа, переносим чтения целых
# позиций в условия соответствующего размера. Остальные требования сохраняем.
def vector_cases($known):
  def arms($name):
    compared_lengths($name) as $sizes |
    if $sizes==null then {expr:.,sizes:[]}
    else {expr:.[2],sizes:$sizes}, (.[3]|arms($name)) end;
  . as $doc | ."шаги"[0]."аргументы"."граф" as $g |
  first($g | length_vectors as $v |
    select((."переменные"|length)==1 and (."результат"|compared_lengths($v."имя"))!=null) |
    ($v."значение"[1:]|map(.[1])) as $reads |
    select(all($reads[]; type=="array" and .[0]=="путь" and .[1]==["переменная","вход"] and
      length>2 and all(.[2:][];exact_safe_integer and .>=0))) |
    ($reads|map(.[2:])) as $paths |
    select(($paths|unique|length)==($paths|length) and
      all($paths[]; . as $p | all($paths[]; .==$p or .[:($p|length)]!=$p))) |
    [."результат"|arms($v."имя") as $arm |
      $doc | ."шаги"[0]."аргументы"."граф"."результат"=$arm.expr |
      graph_requirements(true;$known) as $rules |
      {rules:$rules,sizes:$arm.sizes,doc:.}] as $parts |
    select(all($parts[]; .sizes==[] or (.sizes|length)==($paths|length))) |
    ($doc|graph_requirements(true;$known)) as $base |
    (reduce range($paths|length) as $i ($base;
      $paths[$i] as $path |
      [$parts[] | .sizes[$i] as $n | .rules[] |
        select(.path[:($path|length)]==$path and .kind!="с-длиной") |
        if $n!=null and .path==$path and .kind=="массив" and .minimum<=$n and keys==["kind","minimum","path"]
        then empty
        elif $n!=null and .path[:-1]==$path and .kind=="целое" and keys==["kind","path"] and
             fuma_index([.path[-1],.path[-1],$n])
        then {size:$n,index:.path[-1]} else null end] as $cols |
      if ($cols|length)>0 and ($cols|index(null))==null then
        map(if .path==$path then {path:$path,kind:"массив",minimum:0,columns:($cols|unique)}
            elif .path[:-1]==$path then empty else . end)
      else . end)) as $adjusted |
    select($adjusted!=$base) |
    [$parts[] as $part |
      ($adjusted + [$part.rules[] | select(.kind!="с-длиной")] |
        group_by(.path) | map(if .[0].kind=="массив" then merge_array_rules
          elif all(.[];.kind=="целое") then merge_integer_rules else .[0] end)) as $inputs |
      environment_for($inputs) as $env |
      {body:($part.doc."шаги"[0]."аргументы"."граф"|grouped_reads),
       sizes:$part.sizes,paths:$paths,
       guards:[$adjusted[] | select(has("columns") and (.path as $p | any($paths[];.==$p))) |
         .path as $p | {path:$p,shape:($env."вход"|getpath([$p[]|"positions",tostring]))}],
       result:($part.doc|graph_kind($env;$known))}] as $branches |
    select(all($branches[];.result|type=="array" and (.[0]|IN("массив","варианты-массива")))) |
    {requirements:$adjusted,original:$base,arms:($branches|map(del(.result))),result:["варианты-массива",([$branches[].result|array_shapes]|unique)]}
  ) // null;

def local_signatures($dynamic):
  # После ограничения x интервалом [0,n) и запасным −1 достаточно n+1 случаев.
  # Любая неизвестная зависимость отменяет уточнение целиком.
  def finite_rows:
    def small: exact_safe_integer and fabs<=65535;
    def value($env):
      if small then .
      elif type!="array" then error("Неизвестный литерал")
      elif .[0]=="переменная" and length==2 then
        $env[.[1]] // error("Зависимость вне интервала")
      elif .[0]=="если" and length==4 then
        (.[1]|value($env)) as $c |
        if $c==true then .[2]|value($env) elif $c==false then .[3]|value($env)
        else error("Неизвестное условие") end
      elif .[0]=="массив" then [.[1:][]|value($env)]
      elif length==3 then
        (.[1]|value($env)) as $a | (.[2]|value($env)) as $b |
        if .[0]=="равно" then $a==$b
        elif ($a|small) and ($b|small) then
          if .[0]=="меньше" then $a<$b
          elif .[0]=="умножить" then $a*$b
          elif .[0]=="побитовое-и" and $a>= -1 and ($b|IN(1,2,4,8,16,32,64,128)) then
            if $a<0 or (($a/$b|floor)%2)==1 then $b else 0 end
          else error("Неизвестная операция") end
        else error("Неизвестные операнды") end
      else error("Неизвестное выражение") end;
    try (
      ."переменные" as $vars | $vars[1]."значение" as $e |
      if ($e|type)!="array" or $e[0]!="если" then null else
      $e[3][1][2] as $n | ["переменная",$vars[0]."имя"] as $x |
      if ($n|small) and $n>0 and $n<=256 and
         $e==["если",["меньше",$x,0],-1,["если",["меньше",$x,$n],$x,-1]] and
         ($vars|map(."имя")|unique|length)==($vars|length) and
         ($vars|length)<=32 and ([..|arrays]|length)<=256 then
        ."результат" as $out |
        [range(-1;$n) as $i |
          (reduce $vars[2:][] as $v ({($vars[1]."имя"):$i};
            . as $env | .[$v."имя"]=($v."значение"|value($env)|if small then . else error("Неизвестная связка") end))) as $env |
          $out|value($env) |
          if type=="array" and all(.[];small) then . else error("Нет целой строки") end] | unique
      else null end end
    ) catch null;
  def key: definition_key;
  # Предложение от единственного места вызова. check_input проверяет его при вызове.
  . as $program |
  # Привязка проекций вызывающих графов к правилам FUMA.
  def supplied_fields($target;$initial):
    [$program."шаги"[0]."аргументы",$program."определения"[]? |
      ."граф" as $g | fuma_call_sites([$target."идентификатор",$target."версия",$g]) as $sites |
      select($sites!=[]) | {g:$g,sites:$sites,names:[$g."переменные"[]?."имя"]}] as $contexts |
    reduce $initial.fields[] as $field ($initial;
      if .positions[$field]!="любое" then . else
        fuma_common_dimensions([$contexts[] | . as $c |
          (first($c.g."переменные"[]? |
            select((."значение"|type)=="object" and (."значение"|has($field))) |
            select(fuma_source_visible([."имя",$c.names,$c.g])) |
            select(fuma_field_source([$c.g,$c.sites,."имя",$field])) |
            fuma_map_dimensions({"выражение":."значение"[$field]})) // [false,0,0])]) as $size |
        if $size[0] then .positions[$field]={minimum:$size[1],positions:{},element:{minimum:$size[2],positions:{}}}
        else . end end);
  def supplied_element($target;$pos):
    [$program."шаги"[0]."аргументы", $program."определения"[]? |
      . as $caller | ."граф" | .. | arrays |
      select(.[0]=="вызвать" and (.[2:4]|tojson)==$target) |
      {caller:$caller,arg:.[4]}] |
    if length!=1 or (.[0].arg|type)!="array" or .[0].arg[0]!="массив" then null
    else .[0].caller as $caller | .[0].arg[$pos+1] |
      (if type=="array" and .[0]=="переменная" then
         .[1] as $name | [$caller."граф"."переменные"[]? | select(."имя"==$name) | ."значение"] |
         if length==1 then .[0] else null end
       else . end) |
      if type!="array" then null
      elif length==3 and .[0]=="путь" and .[1]==["переменная","вход"] and
           (.[2]|type)=="number" and .[2]>=0 and .[2]<9007199254740991 and (.[2]|exact_safe_integer) and
           $caller."идентификатор"!=null then supplied_element(($caller|key);.[2])
      elif (.[0]|type)=="string" then fuma_string_signature(.[0]) |
        if .[1]=="массив" then .[2] else null end
      else null end
    end;
  reduce definition_order[] as $d ({};
      . as $known | try (
      ($d."вход"|interface_kind) as $arg | ($d."выход"|interface_kind) as $out |
      {"шаги":[{"аргументы":{"граф":$d."граф"}}]} as $doc |
      ($doc|length_cases($known) // vector_cases($known)) as $cases |
      ($cases.requirements // ($doc|graph_requirements(true;$known;null;$out) | map(
        if .kind=="с-длиной" and (.path|length)==1 and (.path[0]|type)=="number" and
           (.path[0] as $i | ["путь",["переменная","вход"],$i] as $src |
            [$d."граф"."переменные"[]? | select(."значение"==$src) | ["переменная",."имя"]] as $refs |
            any($d."граф"|..|arrays; .[0]=="путь-или-null" and (.[1] as $x | $x==$src or any($refs[]; .==$x)))) then
          supplied_element(($d|key);.path[0]) as $element |
          if $element==null then . else .+{kind:"массив",minimum:0,element:$element} end
        else . end))) as $rules |
      fuma_definition_input([$arg, ([$rules[] | select(.path==[]) | .kind][0] // ""),
        ($arg|has_length_kind), any($rules[];has("upper"))]) as $decision |
      if $decision=="конфликт" then error({conflict:true,reason:("Тело противоречит типу входа определения "+($d|key))})
      elif $decision=="диапазон" then error("Нужна проверка диапазона аргумента вызова")
      elif $decision!="допуск" then error("Неизвестный результат проверки входа определения") else . end |
      ($cases.result // ($doc |
        (if $rules!=[] and ($arg=="JSON" or $rules[0].kind!="с-длиной") then environment_for($rules)."вход"
         elif $arg=="JSON" then "любое" else ($arg|open_input_form) end) as $initial |
        try graph_kind({"вход":$initial};$known;$program."определения") catch
          (. as $failure |
           if ($initial|type)=="object" and $initial.fields!=null and ($failure|type)=="object" and $failure.kind=="любое" and $failure.operation=="путь-или-null" then
             supplied_fields($d;$initial) as $fields |
             if $fields==$initial then error($failure) else $doc|graph_kind({"вход":$fields};$known) end
           else error($failure) end))) as $result |
      if ($result|fits_interface($out)|not) then
        error({conflict:(($result|closed_kind) and (any($result|alternatives; .==$out)|not)),reason:("Неверный тип выхода определения "+($d|key))})
      else ($d."граф"|finite_rows) as $rows |
        ($d."граф"."результат"|size_terms($known)|length_formula|
          fuma_call_delta([(.terms // []),(.offset // -1)])) as $delta |
        .[($d|key)]=({arg:$arg,result:$result,rules:$rules} +
        (if $delta>=0 and fuma_free_name(["вход",[$d."граф"."переменные"[]?."имя"]])
         then {lengthDelta:$delta} else {} end) +
        (if $rows==null then {} else {rows:$rows} end) +
        (if ($result|closed_kind|not) then
           {body:($d."граф"|grouped_reads),out:$out,catalog:$program."определения"} +
           (if $cases.arms!=null then {arms:$cases.arms,original:$cases.original} else {} end)
         else {} end)) end)
      catch (located_failure($d) |
        if $dynamic and .conflict!=true then $known else error(.) end));

def local_signatures: local_signatures(false);

def shape_signature($known):
  length_cases($known) // (vector_cases($known)|del(.arms,.original)) // (
    graph_requirements(true;$known) as $rules | environment_for($rules) as $initial |
    {requirements:$rules,result:graph_kind($initial;$known)});


def input_requirements($infer_sums): local_signatures as $known |
  (if $infer_sums then (length_cases($known) // vector_cases($known)).requirements else null end) // graph_requirements($infer_sums;$known);
def input_requirements: input_requirements(true);

def check_bounds($rules;$value):
  reduce ($rules|checked_ranges|.[]|select(has("upper"))) as $rule (.;
    ($value|getpath($rule.path)) as $n |
    if ($n|type)=="number" and ($n|exact_safe_integer) and fuma_range_contains([$n,$n,$rule.lower,$rule.upper])
    then . else error("Вход вне диапазона индекса") end);

def check_bounds($value): check_bounds(input_requirements;$value);

def checked_specialization($declared):
  ."шаги"[0]."аргументы"."граф" as $body |
  $body."результат" as $expr |
  if ($declared|type)!="array" or $declared[0]!="массив" or
     ($expr|type)!="array" or $expr[0]!="если" then . else
    ($expr[1]|length_test(true)) as $guard |
    if $guard==null or ($guard[2]|exact_safe_integer|not) then . else
      ($body | binding_origins) as $env |
      ($declared[1]|length) as $n |
      ($guard[1][1]|origin($env)) as $path |
      [2,3 | fuma_requirement_scope([$expr[0],.,true,
        ($path|source_depth),$env."вход"==[],false]) |
        fuma_branch_reachability([.,$guard[0],$guard[2],$n,$n]) |
        fuma_branch_obligation(["исполнение",.])] as $arms |
      local_signatures as $known | (try shape_signature($known) catch null) as $proof |
      fuma_verified_branch($arms+[$proof.result!=null]) as $slot |
      if $slot==0 then . else ."шаги"[0]."аргументы"."граф"."результат"=$expr[$slot] end
    end
  end;
def check_input($declared):
  (checked_specialization($declared)|input_requirements) as $rules | check_input($rules;$declared);

def compound_kind($initial):
  local_signatures as $functions |
  (length_cases($functions) // vector_cases($functions)) as $cases |
  if $cases!=null and $initial==environment_for($cases.requirements) then $cases.result
  else graph_kind($initial;$functions) end;
def compound_kind: compound_kind({});

def inferred_environment: input_requirements as $rules | environment_for($rules);

def closed_result($initial):
  compound_kind($initial) |
  if closed_kind then . else error("Не определена полная форма результата") end;


def shape_signature: local_signatures as $known | shape_signature($known);
def root_status: fuma_root_status([(.result|closed_kind),.requirements==[]]);
def inferred_signature:
  shape_signature | if root_status!="dynamic" then . else error("Не определена полная форма результата") end;

# Прямая выборка позиций входа. Каждое выходное поле должно иметь
# статический индекс, иначе оставляем только безусловные гарантии.
def field_projection:
  if any(."переменные"[]?; ."имя"=="вход") then null else
  ."результат" |
  if type=="array" and .[0]=="массив" and length>2 then
    (.[1:]|map(origin({"вход":[-1]}))) as $paths |
    if all($paths[]; type=="array" and length==2 and .[0]==-1 and (.[1]|type)=="number")
    then $paths|map(.[1]) else null end
  else null end end;
# Свободный тип входа для построения массивов и прямых выборок.
# Метка не означает, что вход сам является массивом.
def input_parameter: {fromInput:[],parameter:true};

def parameter_signature(requirements):
  def supported:
    if type!="array" then type!="object"
    elif .[0]=="переменная" then length==2
    elif .[0]=="массив" then all(.[1:][];supported)
    elif .[0]=="вызвать" then length==5 and (.[4]|supported)
    else false end;
  input_parameter as $t |
  def complete:
    if .==$t then true
    elif type=="array" and .[0]=="массив" then all(.[1][];complete)
    else closed_kind end;
  ."шаги"[0]."аргументы"."граф" as $g |
  if any(."определения"[]?; ."вход"!="массив" or
       (."граф"| (."переменные"|length)!=0 or field_projection==null)) or
     any($g."переменные"[]; ."имя"=="вход" or (."значение"|supported|not)) or
     ($g."результат"|supported|not) or requirements!=[]
  then error("Не доказан свободный тип входа") else . end |
  compound_kind({"вход":$t}) as $result |
  if ($result|complete) and ($result|any(..; .==$t))
  then {requirements:[],result:$result,parameter:true}
  else error("Результат не сохраняет параметр входа") end;
def parameter_signature: parameter_signature(input_requirements);

# Происхождение типа через выбор поля с запасным пустым массивом.
# Отдельный анализ не даёт допуска вместо замкнутого результата.
def object_modes:
  def operand: if .==["переменная","вход"] then "вход" elif .=={} then "пустой объект" else "" end;
  ."шаги"[0]."аргументы"."граф" |
  ."результат" as $r |
  ($r|type)=="array" and ($r|length)==4 and $r[0]=="если" and
  ($r[1]|type)=="array" and ($r[1]|length)==3 and ($r[1][0]|type)=="string" and
  fuma_object_modes([all(."переменные"[]; ."имя"!="вход"),$r[1][0],($r[1][1]|operand),($r[1][2]|operand)]);
def object_branch($i): ."шаги"[0]."аргументы"."граф"."результат" |= .[$i];
def dependent_signature:
  if object_modes then
    (object_branch(2)|inferred_signature) as $empty |
    (object_branch(3)|inferred_signature) as $other |
    check_input($empty.requirements;["объект",{}]) |
    if any($other.requirements[]; .path==[] and .kind!="объект" and .kind!="с-длиной")
    then error("Непустая ветвь требует несовместимого входа") else
      {requirements:[{path:[],kind:"объект",fields:[]}],
       result:{emptyObject:$empty,nonemptyObject:$other}} end
  else input_requirements as $rules |
  if $rules==[] then parameter_signature($rules) else
  environment_for($rules) as $env |
  if ($env."вход"|type)!="object" or ($env."вход"|has("minimum")|not)
  then error("Нужен массив на входе") else . end |
  compound_kind($env|."вход".fromInput=[]|."вход".originPaths=[[]]) as $result |
  if fuma_result_origin([$result|origin_leaves])
  then {requirements:$rules,result:$result}
  else error("Не установлено происхождение формы результата") end end end;

# Привязка трёх графов FUMA к одному снимку. Свидетельство не меняет допуск.
def conditional_field_trace($doc):
  if .branchesByResultCondition==null then {}
  else $doc."определения" as $catalog |
    (.definition|tojson) as $key |
    (if ($doc|definition_key)==$key then $doc."шаги"[0]."аргументы"."граф"
     else first($catalog[] | select(definition_key==$key) | ."граф") // {} end) as $body |
    fuma_conditional_read_route([($body."переменные" // []),$catalog,.binding])
    as [$route,$answer,$alias] |
    if $route[0] then
      [$catalog,$route,$answer,$alias] as $args |
      fuma_input_field_by_tags($args) as $field |
      if $field[0] then
        fuma_nested_field_by_tags($args) as $nested |
        fuma_neighbor_field_by_tags($args + [$field]) as $neighbor |
        {conditionalFieldLength:({route:$route,field:$field} +
           (if $neighbor[0] then {neighbor:$neighbor} else {} end) + (if $nested[0] then {nested:$nested} else {} end))}
      else {} end
    else {} end
  end;

def dependent_audit:
  . as $doc | try {dependent:dependent_signature} catch
    {dependentFailure:(located_failure($doc) | . + conditional_field_trace($doc))};

def definition_context($known):
  def key: definition_key;
    # Отложенные тела доступны только при доказательстве корня. Они не попадают
    # в счётчик общих сигнатур и не получают тип результата по объявлению.
    (."определения" // []) as $catalog |
    (reduce (definition_order[] | select(. as $d | $known|has($d|key)|not)) as $d ($known;
      . as $prior | try (
        ({"шаги":[{"аргументы":{"граф":$d."граф"}}]}|graph_requirements(true;$prior)) as $rules |
        .[($d|key)]={deferred:true,arg:($d."вход"|interface_kind),out:($d."выход"|interface_kind),
          rules:$rules,catalog:$catalog,body:($d."граф"|grouped_reads)}
      ) catch $prior));

# Отказ в доказательстве не всегда означает противоречие с объявлением.
def translation_report:
  . as $doc |
  (."определения"|length) as $count |
  try ((try validate_literals catch
       if type=="object" and has("suggestion") then error({conflict:true,reason:.reason})
       else error(.) end) |
    local_signatures(true) as $known | ($known|length) as $checked |
    definition_context($known) as $context |
    (try (shape_signature($context) |
      root_status as $root | {root:$root,signature:.} + (if $root=="dynamic" then {reason:{partialResult:.result}} else {} end))
     catch {root:"dynamic",reason:.}) |
    (if ($doc|object_modes) then
       ($doc|dependent_audit) as $audit |
       if ($audit|has("dependent")) then .objectModes="proved"
       else .objectModes="unproved" | .dependentFailure=$audit.dependentFailure end
     else . end) |
    . + {status:fuma_translation_status([$count,$checked,.root,(.objectModes // "none")]),count:$checked,closed:([$known[]|select(.result|closed_kind)]|length)})
  catch if type=="object" and .conflict==true then {status:"conflict",reason:.reason}
        else {status:"dynamic",reason:.} end;

def translation_check: translation_report | del(.signature);

def constructor_type_report:
  (."определения" | length) as $total |
  translation_report |
  .evidence=fuma_type_evidence([.status,(.root // ""),(.count // 0),$total,
    (.objectModes // "none"),(.signature.requirements|length)]) |
  .definitions={checked:.count,total:$total};

def linked_audit:
  . as $doc |
  try (
    (definition_order | map([."идентификатор",."версия"])) as $keys |
    [call_paths as $p | $doc|getpath($p)|.[2:4]] as $calls |
    ($calls-$keys|unique) as $missing |
    if $missing!=[] then error({missing:$missing}) else
      {definitions:$keys,calls:($calls|length)} +
      ((try (shape_signature | if root_status!="dynamic" then {stage:"проверено",signature:.}
         else {stage:"типизация",partial:.,reason:("Не определена полная форма результата"|located_failure($doc))} end)
        catch {stage:"типизация",reason:located_failure($doc)}) |
       # Условная сигнатура может исключить пустой объект даже при одинаковых типах ветвей.
       if .stage=="типизация" or ($doc|object_modes) then
         . + ($doc|dependent_audit)
       else . end)
    end)
  catch {stage:"связывание",reason:.};

# Каждое новое предусловие должно следовать из прежнего на том же пути.
def preserves_rules($before;$after):
  def implies($next):
    if .kind=="целое" and $next.kind=="целое" then
      ($next.upper==null or (.upper!=null and fuma_range_contains([.lower,.upper,$next.lower,$next.upper])))
    elif .==$next then true
    elif $next.kind=="с-длиной" then (.kind|has_length_kind)
    elif .kind!=$next.kind then false
    elif .kind=="объект" then ($next.fields-.fields)==[]
    elif .kind=="массив" then
      . as $old | (.minimum|covers_length($next.minimum)) and
      ($next.element==null or $next.element==.element) and
      all(["shapes","nested","whenLength","suffix","columns"][];
        . as $key | (($next[$key]//[])-($old[$key]//[]))==[])
    else false end;
  ($before|checked_ranges) as $valid |
  reduce ($after|checked_ranges|.[]) as $next (.;
    if any($valid[]; .path==$next.path and implies($next)) then .
    else error("Усилено требование к входу "+($next.path|tostring)) end);

def preserves_inputs($before): preserves_rules($before;input_requirements);

def preserves_source($dependent):
  if $dependent==null then . else
    (try dependent_signature catch null) as $next |
    if $next.result!=$dependent.result then error("Сменился источник формы результата")
    else preserves_rules($dependent.requirements;$next.requirements) end
  end;


def projected_groups($input):
  to_entries | group_by(.value as $i |
    (first($input[] | select(index($i)!=null) | .[0]) // $i)) |
  map(select(length>1)|map(.key));

# Гарантия результата общая для всех ветвей. Пересекаем группы позиций,
# поскольку разные ветви могут получать равные поля из разных источников.
def graph_equalities($known):
  def guaranteed($facts;$env;$at):
    if type!="array" then []
    elif .[0]=="массив" then [$facts[] | select(.at==$at) | .fields]
    elif .[0]=="переменная" then $env[.[1]]//[]
    elif .[0]=="вызвать" and length==5 then
      $known[(.[2:4]|tojson)] as $summary |
      if $summary.projection!=null then
        (.[4]|guaranteed($facts;$env;$at+[4])) as $input |
        $summary.projection | projected_groups($input)
      else $summary.groups//[] end
    elif .[0]=="если" and length==4 then
      (.[2]|guaranteed($facts;$env;$at+[2])) as $left |
      if $left==[] then [] else
        (.[3]|guaranteed($facts;$env;$at+[3])) as $right |
        [$left[] as $a | $right[] as $b | ($a-($a-$b)) | select(length>1)]
      end
    else [] end;
  if ."схема"!="fuma.граф-JSON.2" then [] else
    equal_fields as $facts |
    if $facts==[] and $known=={} then [] else
      (reduce (."переменные"//[]|to_entries[]) as $v ({};
        . as $env | .[$v.value."имя"]=($v.value."значение" |
          guaranteed($facts;$env;["переменные",$v.key,"значение"])))) as $bindings |
      ."результат" | guaranteed($facts;$bindings;["результат"])
    end
  end;


# Равенства выхода по точной версии определения в порядке зависимостей.
def result_equalities:
  (reduce definition_order[] as $d ({};
    . as $known | ($d."граф"|graph_equalities($known)) as $groups |
    ($d."граф"|field_projection) as $projection |
    if $groups==[] and $projection==null then .
    else .[($d|definition_key)]={groups:$groups,projection:$projection} end)) as $known |
  ."шаги"[0]."аргументы"."граф" | graph_equalities($known);

def preserves_equalities($before):
  if $before==[] then . else
    result_equalities as $after |
    reduce $before[] as $group (.;
      if any($after[]; ($group-.)==[]) then .
      else error("Не доказано равенство полей результата "+($group|tostring)) end)
  end;

# END TYPE CORE
def binding_edit($edit;$strict):
  result_equalities as $equal |
  if ($edit|type)!="array" or ($edit|length)!=2 or ($edit[1]|type)!="array"
  then error("Нужны имя и выражение") else . end |
  binding_path($edit[0]) as $p |
  if getpath($p)==$edit[1] then error("Нет изменения")
  else
    # При совпадении типов ветвей общая форма может скрыть чтение поля из {}.
    (if object_modes then try dependent_signature catch if $strict then error(.) else null end else null end) as $modes |
    (if $modes!=null then null else try shape_signature catch if $strict then error(.) else null end end) as $before |
    ($before!=null and ($before|root_status!="dynamic")) as $closed |
    (if $modes!=null then $modes elif $closed then null else try dependent_signature catch null end) as $dependent |
    if $strict and ($closed|not) and $dependent.parameter!=true and $modes==null
    then error("Не определена полная форма результата") else . end |
    binding_types($p;$edit[1]) | setpath($p;$edit[1]) |
    preserves_equalities($equal) |
    if $before==null or $dependent.parameter==true then preserves_source($dependent)
    elif ($closed|not) then
      preserves_source($dependent) |
      shape_signature as $after |
      preserves_rules($before.requirements;$after.requirements) |
      if ($after.result|within_shape($before.result)) then .
      else error("Потеряна доказанная форма результата") end
    elif (preserves_inputs($before.requirements)|closed_result(environment_for($before.requirements)))!=$before.result then error("Сменился тип результата")
    elif inferred_signature.result!=$before.result then error("Потерян вывод типа результата")
    else . end
  end;

def binding_edit($edit): binding_edit($edit;false);

def preview_binding($saved;$edit):
  if .!=$saved or type!="array" or length!=2 or (.[0]|type)!="string" or .[0]==""
  then error("Сменился снимок") else .[1]|fromjson|binding_edit($edit) end;

# Сеанс над копией. Программа не содержит выдачу запросов и весь документ.
def unused_bindings:
  binding_catalog as $catalog | graph_order($catalog) as $checked |
  ([."шаги"[0]."аргументы"."граф"."результат"|call_refs([])] | INDEX(.)) as $roots |
  (reduce ($catalog|reverse[]) as $row ($roots;
    if has($row."имя") then reduce $row."ссылки"[] as $ref (.; .[$ref]=true)
    else . end)) as $live |
  [$catalog[]."имя" | select(. as $name | $live|has($name)|not)];

def constructor_start:
  if (."идентификатор"|type)!="string" or (."версия"|type)!="number"
  then error("Нужны имя и версия программы") else . end |
  binding_catalog as $checked |
  {doc:.,program:{target:[."идентификатор",."версия"],steps:[]},answer:null};

def constructor_name($arg):
  if ($arg|type)=="array" then
    if ($arg|length)!=2 or $arg[0]!="ответ" or ($arg[1]|type)!="number"
       or ($arg[1]|exact_safe_integer|not) or $arg[1]<1 or $arg[1]>(.program.steps|length)
    then error("Нужен номер предыдущего выбора")
    else .choices[($arg[1]|tostring)] // error("Шаг не возвращал имя") end
  else $arg end;

def constructor_matches($fields):
  if (.program.steps[-1][0]!=["каталог"]) or ($fields|type)!="object" or ($fields|length)==0
  then error("Нужны каталог и поля выбора") else . end |
  [.answer[] | . as $row | select(all($fields|keys[]; . as $k |
    ($row|has($k)) and $row[$k]==$fields[$k])) | ."имя"];

def constructor_features($k):
  [(binding_inputs($k)|map([."имя",."значение"])|.[-1][0]=null),binding_impact($k)];

def constructor_step($cmd):
  if ($cmd|type)!="array" then error("Нужна команда") else . end |
  .doc as $d | (if $cmd[0]=="проверить" then $cmd[1] else constructor_name($cmd[1]) end) as $n |
  if $cmd==["каталог"] then .answer=($d|binding_catalog)
  elif $cmd==["вне-результата"] then .answer=($d|unused_bindings)
  elif $cmd==["контракт"] then .answer=($d|inferred_signature)
  elif $cmd==["диагноз-типизации"] then .answer=($d|constructor_type_report)
  elif ($cmd|length)==2 and $cmd[0]=="проверить" then
    if (.program.steps|length)==0 or .answer!=$n then error("Ответ не совпал с ожиданием") else . end
  elif ($cmd|length==2 or length==3) and $cmd[0]=="выбрать" then
    (if ($cmd|length)==3 then constructor_order else [] end) as $checked |
    (constructor_matches($n) |
      if ($cmd|length)==2 then . else
        map(. as $candidate | select(($d|constructor_features($candidate))==$cmd[2]))
      end) as $hits |
    if ($hits|length)!=1 then error("Нужна ровно одна связка") else . end |
    ((.program.steps|length)+1|tostring) as $key |
    .answer=$hits[0] | .choices[$key]=$hits[0]
  elif ($cmd|length)==2 and $cmd[0]=="входы" then .answer=($d|binding_inputs($n))
  elif ($cmd|length)==2 and $cmd[0]=="влияние" then .answer=($d|binding_impact($n))
  elif ($cmd|length)==3 and $cmd[0]=="заменить" then
    ($d|binding_inputs($n)|map([."имя",."значение"])) as $before |
    (.program.preserveInputs==true) as $strict |
    .doc |= binding_edit([$n,$cmd[2]];$strict) |
    (.doc|binding_catalog) as $catalog |
    (.doc|binding_inputs($n)|map([."имя",."значение"])) as $after |
    (reduce $after[] as $row (["вход"];
      if ([$row[1]|call_refs([])]-.|length)>0 then error("Неизвестный вход правки")
      else .+[$row[0]] end)) as $checked |
    .answer=$n | .program.steps+=[[$cmd,$before,($after[:-1]-$before)]]
  else error("Неизвестная команда конструктора") end |
  if $cmd[0]=="заменить" then . else .program.steps+=[[$cmd]] end;

def constructor_replay($program):
  constructor_start |
  if ($program|has("preserveInputs")) then
    if $program.preserveInputs!=true then error("Неверный режим сохранения входа")
    else .program.preserveInputs=true end
  else . end |
  if .program.target!=$program.target or ($program.steps|type)!="array"
  then error("Другая программа или версия") else . end |
  reduce $program.steps[] as $step (.;
    if ($step|type)!="array" or ($step[0]|type)!="array" then error("Нужен шаг")
    elif $step[0][0]=="заменить" and
      ((constructor_name($step[0][1]) as $name |
        .doc|binding_inputs($name)|map([."имя",."значение"]))!=$step[1])
    then error("Изменились входы правки") else . end |
    constructor_step($step[0]) |
    if .program.steps[-1]!=$step then error("Неверная запись шага") else . end);

# Уточнить один неоднозначный выбор без изменения команды записи и проверки.
def constructor_request($program;$number):
  if ($number|type)!="number" or $number<2 or ($number|exact_safe_integer|not) or $number>($program.steps|length)
  then error("Нужен номер выбора") else . end |
  ($number-1) as $i | ["ответ",$number] as $ref |
  $program.steps[$i][0] as $cmd |
  ($program.steps[$number:] | map(.[0])) as $tail |
  if ($cmd|length)!=2 or $cmd[0]!="выбрать" or
     ($tail|length)!=4 or $tail[0]!=["входы",$ref] or $tail[1][:2]!=["заменить",$ref]
     or $tail[2]!=["влияние",$ref] or $tail[3][0]!="проверить"
  then error("Нужна правка с проверкой влияния") else . end |
  (constructor_replay($program|.steps=.steps[:$i])) as $prefix |
  ($prefix|constructor_matches($cmd[1])) as $matches |
  if ($matches|length)<2 then error("Нет неоднозначного выбора") else . end |
  ($prefix|constructor_order) as $checked |
  ($program.steps[$number+1][1] | .[-1][0]=null) as $inputs |
  {names:$matches, input:[[$inputs,$tail[3][1]],
    [$matches[] as $k | $prefix.doc | constructor_features($k)]]};

def constructor_refine($program;$number):
  constructor_request($program;$number) as $request |
  constructor_replay($program | .steps[$number-1][0]+= [$request.input[0]]);

def constructor_selected($program;$number;$request;$answer):
  if constructor_request($program;$number)!=$request then error("Сменился запрос выбора") else . end |
  if ($answer|type)!="array" or ($answer|length)!=1 or ($answer[0]|type)!="number" or
    ($answer[0]|exact_safe_integer|not) or $answer[0]<0 or $answer[0]>=($request.names|length)
  then error("Нет единственного ответа FUMOS") else . end |
  $request.names[$answer[0]] as $name |
  (constructor_replay($program | .steps[$number-1][0][1]."имя"=$name)) |
  {doc,answer,selected:$name};

# BEGIN TYPE CORE
def call_targets: [..|arrays|select(.[0]=="вызвать")|.[2:4]];
def unique_calls($calls):
  (."переменные"[]."значение",."результат") |
  result_nodes(false;false) | select(.[0]=="вызвать") | .[2:4] as $key |
  select(fuma_single_call([$key,$calls]));
def direct_calls:
  call_targets as $calls | ."шаги"[0]."аргументы"."граф" | unique_calls($calls);

def project_env($env):
    if type!="array" then null
    elif .[0]=="переменная" then $env[.[1]]
    elif .[0]=="массив" then ["массив",(.[1:]|map(project_env($env)))]
    elif .[0]=="путь" and length>=3 then
      reduce .[2:][] as $i ((.[1]|project_env($env));
        if type=="object" and has("origin") and ($i|type)=="number" and
           $i>=0 and $i<9007199254740991 and ($i|exact_safe_integer) then .origin+=[$i]
        elif type=="array" and .[0]=="массив" and ($i|type)=="number" and
           $i>=0 and $i< (.[1]|length) and ($i|exact_safe_integer) then .[1][$i] else null end)
    else null end;
def project_type($base): project_env({"вход":$base});

# Через единственное место вызова форма однозначно относится к определению.
def projected_calls($arg):
  . as $doc | call_targets as $calls |
  def descend($inputType):
    . as $graph |
    (reduce ."переменные"[] as $v ({"вход":$inputType};
      . as $env | .[$v."имя"]=($v."значение"|project_env($env)))) as $scope |
    $graph | unique_calls($calls) | .[2:4] as $key |
    (.[4]|project_env($scope)) as $actual |
    select($actual!=null) |
    {target:$key,actual:$actual},
    ($doc."определения"[]? | select([."идентификатор",."версия"]==$key) |
     ."граф"|descend($actual));
  ."шаги"[0]."аргументы"."граф" | descend($arg);


# Один адрес графа для выбора ветви и проверки сохранности её требований.
def length_sites($arg):
  {target:null,actual:$arg,path:["шаги",0,"аргументы","граф"]},
  (projected_calls($arg) as $call |
   ."определения" | to_entries[] | select([.value."идентификатор",.value."версия"]==$call.target) |
   $call+{path:["определения",.key,"граф"]});

# Разбиение по одному вектору. Остальные условия сохраняются в каждой ветви.
def length_requirements:
  def split($name;$excluded):
    compared_lengths($name) as $sizes | if $sizes!=null then
      (if ($excluded|index([$sizes]))==null then {equal:$sizes,expr:.[2]} else empty end),
      (.[3]|split($name;$excluded+[$sizes]))
    else {except:$excluded,expr:.} end;
  local_signatures as $checked | . as $doc |
  [length_sites({origin:[]}) as $call | $call.actual as $base |
   getpath($call.path) | length_vectors as $v |
   select(."результат"|compared_lengths($v."имя")!=null) |
   ($v."значение"[1:]|map(.[1]|project_type($base))) as $types |
   select(all($types[];type=="object" and has("origin"))) |
   {target:$call.target,paths:($types|map(.origin)),branches:[
     ."результат"|split($v."имя";[]) | . as $b |
     del(.expr)+{requirements:($doc|setpath($call.path+["результат"];$b.expr)|input_requirements)}
   ]}];

def preserves_lengths($before):
  if $before==[] then . else
    length_requirements as $after |
    reduce $before[] as $plan (.;
      ([$after[]|select(.target==$plan.target and .paths==$plan.paths)]) as $matches |
      if ($matches|length)!=1 or
         ($matches[0].branches|map(del(.requirements)))!=($plan.branches|map(del(.requirements)))
      then error("Сменилось разбиение по длинам "+($plan.target|tostring))
      else reduce range(0;($plan.branches|length)) as $i (.;
        $plan.branches[$i] as $branch |
        try preserves_rules($branch.requirements;$matches[0].branches[$i].requirements)
        catch error("Ветвь "+([$plan.target,($branch|del(.requirements))]|tostring)+": "+.))
      end)
  end;

def specialize_lengths($arg):
  def choose($name;$sizes):
    compared_lengths($name) as $expected |
    if $expected==null then . else
      compare_evidence($sizes;$expected) as $answer |
      if $answer=="да" then .[2]|choose($name;$sizes)
      elif $answer=="нет" then .[3]|choose($name;$sizes)
      else .[3]|=choose($name;$sizes) end
    end;
  def specialize($actual):
    reduce length_vectors as $v (.;
      $v."значение" as $e |
        ($e[1:]|map(.[1]|project_type($actual))) as $types |
        # Неизвестная длина не подтверждает совпадение. Доказанное отличие
        # другой позиции исключает ветвь даже при неполном входном типе.
        # Для конечного набора минимум берём из самих вариантов.
        ($types|map(length_evidence)) as $sizes |
        ."результат" |= choose($v."имя";$sizes));
  reduce length_sites($arg) as $call (.;
    setpath($call.path; (getpath($call.path)|specialize($call.actual))));

# Раскрываем только измеряемые массивы внутри фиксированных позиций.
# Один путь выбирается один раз, даже если его длину читают несколько раз.
def measured_cases($arg):
  [length_sites({origin:[]}) as $site |
   getpath($site.path) | length_vectors as $v |
   select(."результат"|compared_lengths($v."имя")!=null) |
   $v."значение"[1:][][1] | project_type($site.actual) |
   select(type=="object" and has("origin")) | .origin |
   reduce .[] as $i ([];
     if .==null then null else
       . as $prefix | ($arg|getpath($prefix)) as $parent |
       if ($parent|type)=="array" and $parent[0]=="массив" then .+[1,$i] else null end
     end) | select(.!=null) |
   . as $path | ($arg|getpath($path)) as $kind |
   select(($kind|type)=="array" and $kind[0]=="варианты-массива" and ($kind[1]|length)>0) |
   {path:$path,shapes:$kind[1]}] | unique_by(.path) |
  # При превышении бюджета сохраняем исходный отказ.
  if (reduce .[] as $p (1; fuma_shape_step([.,($p.shapes|length)])))==0 then [] else . end;

def exact_result($arg):
  def check($filter):
  validate_literals |
  # Только закрытая форма задаёт весь набор полей. Список требований может быть пустым
  # и для непустого объекта. Связки вычисляются до выбора ветви и сохраняются.
  def verify($input_type):
    (if ($input_type|type)=="array" and ($input_type|length)==2 and
        $input_type[0]=="объект" and ($input_type[1]|type)=="object" and object_modes then
       object_branch(if $input_type[1]=={} then 2 else 3 end)
     else . end) |
    checked_specialization($input_type) | specialize_lengths($input_type) |
    local_signatures as $verified |
    check_input(graph_requirements(false;$verified;$input_type);$input_type) | closed_result({"вход":$input_type});
  . as $doc | local_signatures(true) as $known |
  definition_context($known) as $context |
  # Передаём FUMA пути чтения из требований тела и связываем ответы с адресами позиций.
  ($arg | if type=="object" and keys==["дерево"] then
    ."дерево" as $tree | fuma_tree_root(fuma_tree_inhabited($tree)) |
    if .=="отказ" then error("Не подтверждён корень дерева")
    elif .=="массив" then
      ([$tree[0][] | .[1][]] | unique | map(. as $id |
        {key:$id,value:fuma_tree_root(fuma_tree_inhabited([$tree[0],$tree[1],$id]))}) | from_entries) as $types |
      ($tree[0] | to_entries | map(.key as $i | .value |
        [.[0],.[1],(.[1]|map($types[.])),($filter==null or $filter[$i])])) as $rows |
      ([$doc | graph_requirements(false;$context)[] | select(.kind=="массив") | .path |
        select(all(.[];type=="number"))] + [[]] | unique) as $paths |
      reduce $paths[] as $path (.;
        fuma_tree_path([$rows,$tree[2],$path]) as $mask |
        [$rows | to_entries[] | select($mask[.key]) | .value[2]] as $choices |
        if $choices==[] then .
        else fuma_tree_positions($choices) as $slots |
          if $slots[0] then
            setpath([$path[] | "positions",tostring];
              {minimum:$slots[1],positions:($slots[2][:$slots[1]]|to_entries|map(.key|=tostring)|from_entries)})
          else error("Не подтверждены позиции дерева") end
        end)
    else . end
  else . end) as $arg |
  ."шаги"[0]."аргументы"."граф" as $body |
  # Передаём FUMA места каждого тела отдельно, сохраняя кратность.
  if fuma_specialization_sites([(."определения"|length),($context|length),
      (($context|keys)-($known|keys)),
      [definition_order|reverse[]|definition_key|select(. as $k|$known|has($k)|not)],
      [(["",$body],(."определения"[]?|[definition_key,."граф"])) as [$parent,$graph] |
        [$parent,[$graph|..|arrays|select(.[0]=="вызвать")|.[2:4]|tojson],
         [($graph."переменные"[]?."значение",$graph."результат")|arrays|
          # Пустой путь уже выдан самим обходом. Каждый спуск ведёт в строгое подвыражение.
          recurse(arrays | (if fuma_checks_all_operands(.[0]) then .[1:][]
                            else getpath(fuma_call_check_paths(.[0])[] | select(length>0)) end) | arrays) |
          select(.[0]=="вызвать")|.[2:4]|tojson]]],[]])
  then check_input(graph_requirements(false;$context;$arg);$arg) |
       graph_kind({"вход":$arg};$context) |
       if closed_kind then . else error("Не определена полная форма результата") end
  else local_signatures as $checked |
  try verify($arg) catch (
    . as $reason | $doc | measured_cases($arg) as $cases |
    if $cases==[] then error($reason) else
      # FUMA строит пути выбора. Подставляем формы только для полного пути.
      [ (reduce $cases[] as $c ([[]];
          ($c.shapes|keys) as $indices |
          [fuma_shape_extensions([.,$indices])[][]]))[] as $choice |
        (reduce ($cases|keys[]) as $i ($arg;
          $cases[$i] as $c | setpath($c.path;["массив",$c.shapes[$choice[$i]]]))) as $one |
        [$doc | verify($one)] | if length==1 then .[0] else error($reason) end] | unique |
      if length==1 then .[0]
      elif all(.[];type=="array" and (.[0]|IN("массив","варианты-массива"))) then join_arrays
      else error($reason) end
    end) end;

  . as $original |
  try check(null) catch (
    . as $failure | $original |
    ."шаги"[0]."аргументы"."граф" as $g | $g."результат" as $r |
    if ($arg|type=="object" and keys==["дерево"]) and
       ($r|type=="array" and length==4 and .[0]=="если") and
       all($g."переменные"[]; ."имя"!="вход")
    then
      # FUMA получает связки от места использования к началу графа.
      def binding_source($bindings):
       . as $expr |
       if (type=="array" and length==2 and .[0]=="переменная") then
         ($bindings|reverse) as $rows |
         fuma_binding_source([$expr[1],($rows|binding_rows)]) as [$found,$i] |
         if $found then [$rows[$i]."значение",($rows[$i+1:]|reverse)] else error($failure) end
       else [$expr,$bindings] end;
      ($r[1] | binding_source($g."переменные")) as [$test,$scope] |
      if ($test|type=="array" and length==3 and .[0]=="равно") then . else error($failure) end |
      ($test[1:] | map(. as $operand | binding_source($scope)[0] |
        if type=="string" then . else $operand end) |
        if (.[0]|type)=="string" then reverse else . end) as [$read,$label] |
      ({"переменные":$scope} | binding_origins) as $env |
      [$read | reference_origin($env) | origin_options] as $paths |
      $arg."дерево" as $tree |
      if ($label|type)=="string" and
         all($paths[]; type=="array" and all(.[];exact_safe_integer)) and
         fuma_single_source_path([1,$paths]) and
         fuma_tree_root(fuma_tree_inhabited($tree))=="массив"
      then
        (object_branch(1)|check(null)) as $condition |
        fuma_tree_label_outcomes([($tree[0]|map(.[1])),$tree[1],($tree[0]|map(.[0])),$paths[0][0],$label]) as $outcomes |
        (object_branch(2)|check($outcomes|map(.[0]))) as $yes |
        (object_branch(3)|check($outcomes|map(.[1]))) as $no |
        if $condition=="логическое" and $yes==$no then $yes else error($failure) end
      else error($failure) end
    else error($failure) end);

def check_admission($cases):
  inferred_signature as $sig |
  if $sig.result!="целое" or ($cases|type)!="array" or ($cases|length)==0
  then error("Нужен целочисленный граф допуска и непустой пакет") else . end |
  reduce range(0;($cases|length)) as $i (.;
    $cases[$i]."вход" as $value |
    try (check_input($sig.requirements;($value|data_kind(true))) |
         check_bounds($sig.requirements;$value))
    catch error("Вход допуска №"+(($i+1)|tostring)+": "+.));

# END TYPE CORE
def compound_session_after_input_check($p):
  result_equalities as $equal |
  if ($p|del(.contract,.preserveInputs)|keys)!=["cases","compound","target"] or
     (($p|has("preserveInputs")) and $p.preserveInputs!=true) or $p.target!=[."идентификатор",."версия"] or
     ($p.cases|type)!="array" or ($p.cases|length)==0 or
     any($p.cases[]; type!="object" or (keys!=["вход","ожидание"])) or
     ($p.compound|type)!="array" or ($p.compound|length)<2 or
     any($p.compound[]; type!="array" or length!=3 or (.[2]|type)!="array") or
     ($p.compound|unique_by(.[0])|length)!=($p.compound|length)
  then error("Нужны разные замены и проверочные случаи") else . end |
  (if ($p|has("contract")) then
     if ($p.contract|keys)!=["вход","выход"]
     then error("Проверочный случай не соответствует контракту")
     else {"вход":$p.contract."вход"} end
   else inferred_environment end) as $initial |
  (if ($p|has("contract")) then try dependent_signature catch null
   elif $initial."вход"=="любое" then try parameter_signature catch null
   else null end) as $dependent |
  def checked_kind:
    # При точном контракте сумма с пустым элементом имеет известный пустой результат.
    if ($p|has("contract")) then exact_result($initial."вход")
    elif $dependent.parameter==true then parameter_signature.result
    else closed_result($initial) end;
  (if $p.preserveInputs==true or ($p|has("contract")|not) then input_requirements else null end) as $before |
  (if $before!=null and ($p|has("contract")) and $dependent.parameter!=true then
     environment_for($before) as $env | {env:$env,result:closed_result($env)}
   else null end) as $general |
  checked_kind as $kind |
  if ($p|has("contract")) and $kind!=$p.contract."выход" then error("Результат не соответствует контракту") else . end |
  # До первой замены все примеры относятся к одному исходному графу.
  ($before // input_requirements) as $case_rules |
  reduce $p.cases[] as $case (.;
    (if ($p|has("contract")) or $initial."вход"=="любое" then . else check_input($case."вход"|data_kind(true)) end) |
    check_bounds($case_rules;$case."вход") |
    (if $dependent.parameter==true and ($p|has("contract")|not) then
       ($case."вход"|data_kind("выход")) as $actual |
       $kind | walk(if .==input_parameter then $actual else . end)
     else $kind end) as $expected |
    if ($expected|accepts_result($case."ожидание"|data_kind("выход"))) then . else error("Неверный тип ожидания") end) |
  length_requirements as $lengths |
  reduce $p.compound[] as $edit (.;
    binding_path($edit[0]) as $path |
    if getpath($path)!=$edit[1] or $edit[1]==$edit[2] then error("Неверное основание замены")
    else setpath($path;$edit[2]) end) |
  preserves_lengths($lengths) |
  preserves_equalities($equal) |
  preserves_source($dependent) |
  (if $before!=null then preserves_inputs($before) else . end) |
  if $general!=null and closed_result($general.env)!=$general.result
  then error("Сменился общий тип результата") else . end |
  if checked_kind!=$kind then error("Сменился тип результата") else {doc:.} end;

# Границы считаются по исходнику. Каждая связка получает только итоговое значение.
def constructor_source($snapshot;$program;apply_compound):
  if type!="string" or .!=$snapshot then error("Сменился исходный текст") else . end |
  . as $raw | fromjson as $old |
  ($program|has("compound")) as $compound |
  ($old|if $compound then apply_compound else constructor_replay($program) end) as $session |
  ([if $compound then $program.compound[][0] else
    $program.steps[][0] | select(.[0]=="заменить") | .[1] as $arg |
    ($session|constructor_name($arg)) end | . as $name | $old|binding_path($name)] | unique) as $paths |
  if $old==$session.doc then error("Нет итогового изменения") else . end |
  (reduce match("\"(?:[^\"\\\\]|\\\\.)*\"|\\[|\\]";"g") as $m
    ({stack:[],spans:[]};
     if $m.string=="[" then .stack+=[$m.offset]
     elif $m.string=="]" then .spans+=[[.stack[-1],$m.offset+1]] | .stack|=.[0:-1]
     else . end)) as $scan |
  [$paths[] as $path |
   ($old|getpath($path)) as $before | ($session.doc|getpath($path)) as $new |
   select($before!=$new) |
   if ($before|type)!="array" then error("Нужно выражение-массив") else . end |
   ($old|setpath($path;$new)) as $one |
   [$scan.spans[] as $s |
    select(($raw[$s[0]:$s[1]]|fromjson)==$before) |
    select((($raw[:$s[0]]+($new|tojson)+$raw[$s[1]:])|fromjson)==$one) |
    [$s[0],$s[1],($new|tojson)]] |
   if length==1 then .[0] else error("Нет однозначной замены в тексте") end] |
  (reduce (sort|reverse[]) as $edit ($raw; .[:$edit[0]]+$edit[2]+.[$edit[1]:])) |
  if fromjson==$session.doc then . else error("Не совпал итог программы") end;

def constructor_source_after_input_check($snapshot;$program):
  constructor_source($snapshot;$program;compound_session_after_input_check($program));

# План для шаг-программы@1. Вход выпуска — [данные, префикс квитанций].
def compile_steps($plan):
  def v($s): ["переменная",$s];
  def bind($s;$x): {"имя":$s,"значение":$x};
  def arg:
    if exact_safe_integer then .
    elif type=="array" and .[0]=="переменная" and length==2 and (.[1]|type)=="string" then .
    elif type=="array" and .[0]=="массив" then .[1:] |= map(arg)
    elif type=="array" and .[0]=="путь" and length==3 and (.[2]|type)=="number"
      and .[2]>=0 and .[2]<=9007199254740991 and (.[2]|exact_safe_integer) then .[1] |= arg
    else error("Недопустимый аргумент шага") end;
  if ."идентификатор"!="связать-шаги" or (."шаги"|length)!=1 or
     ($plan|type)!="array" or ($plan|length)==0 or
     ([."определения"[]|select(."идентификатор"=="шаг-программы" and ."версия"==1)]|length)!=1
  then error("Нужны план и определение шага") else . end |
  ($plan|length) as $n |
  (reduce range($n) as $i ({
    names:["данные"], receipts:["массив"],
    vars:[bind("заявка";["если",["равно",["длина",v("вход")],2],v("вход"),["массив",["массив"],["массив"]]]),
          bind("данные";["путь",v("заявка"),0]),bind("история";["путь",v("заявка"),1]),
          bind("число";["длина",v("история")])],
    ok:["если",["равно",["длина",v("вход")],2],["меньше",v("число"),$n+1],["ложь"]]};
    $plan[$i] as $row |
    if ($row|type)!="array" or ($row|length)!=2 then error("Нужны номер и аргумент") else . end |
    $row[0] as $id | ($row[1]|arg) as $a |
    ("шаг"+($id|tostring)) as $name | ("ответ"+($id|tostring)) as $receipt |
    if ($id|type)!="number" or $id<1 or $id>9007199254740991 or ($id|exact_safe_integer|not) or
       (.names|index($name))!=null or ([ $a|call_refs([]) ]-.names|length)>0
    then error("Повтор, неверный номер или неизвестный источник") else . end |
    ["меньше",$i,v("число")] as $saved |
    ["если",$saved,["путь",v("история"),$i],["массив"]] as $prior |
    ["если",$saved,["равно",["длина",$prior],2],["истина"]] as $valid |
    .vars+=[bind($receipt;["если",.ok,["если",$valid,
      ["вызвать",$name,"шаг-программы",1,["массив",1,["массив",$id,$a],$prior]],["массив"]],["массив"]])] |
    .ok=["равно",["длина",v($receipt)],2] |
    .vars+=[bind($name;["если",.ok,["путь",v($receipt),1],["массив"]])] |
    .names+=[$name] | .receipts+=[v($receipt)])) as $built |
  ."идентификатор"="цепочка-шагов" |
  ."шаги"[0]."аргументы"."граф" |=
    (."переменные"=$built.vars | ."результат"=["если",$built.ok,$built.receipts,["массив"]]);

# Создание из программы конструктора с точным контрактом и примерами.
def create_source_after_input_check($name):
  . as $p |
  # Привязка снимка плана к правилам FUMA. Входные примеры уже проверены конструктором.
  def tree_reference:
    if type=="array" and length==2 and .[0]=="переменная" and (.[1]|type)=="string"
    then .[1] else error("Нужна ссылка на дерево") end;
  def tree_descriptor:
    if type=="object" and keys==["дерево"] and (."дерево"|type=="array" and length==3 and
      (.[2]|type)=="string" and (.[0]|type=="array" and all(.[];
        type=="array" and length==3 and (.[0]|type)=="string" and (.[2]|type)=="string" and
        (.[1]|type=="array" and all(.[];type=="string")))) and
      (.[1]|type=="array" and all(.[];type=="array" and length==3 and all(.[];type=="string"))))
    then ."дерево" else error("Нужен формат описания дерева") end;
  ($p.contract."выход"|type=="object" and keys==["дерево","операции"]) as $composite |
  ($composite or ($p.contract."выход"|type=="object" and keys==["дерево"])) as $tree |
  if $composite and ($p.contract."выход"."операции"|type!="array" or any(.[];type!="array" or length!=4 or any(.[];type!="string")))
  then error("Нужен формат операций дерева") else . end |
  if $tree and ($p.definitions // [])!=[] then error("Нужен план без локальных определений") else . end |
  if (has("definitions") and (.definitions|type)!="array") or (del(.definitions)|keys)!=["cases","contract","create","result"] or
     ($p.contract|keys)!=["вход","выход"] or
     ($p.create|type)!="array" or
     any($p.create[];type!="array" or length!=2 or (.[0]|type)!="string" or .[0]=="") or
     ($p.cases|type)!="array" or ($p.cases|length)==0 or
     any($p.cases[];. as $case | type!="object" or keys!=["вход","ожидание"] or
         (($tree|not) and ($p.contract."выход"|accepts_result($case."ожидание"|data_kind("выход"))|not)))
  then error("Нужны переменные, результат и примеры точного контракта") else . end |
  {"схема":"fum.определение-оператора.2","идентификатор":$name,"версия":1,
   "правила":[],"определения":($p.definitions // []),"шаги":[{"идентификатор":$name,"оператор":"вычислить-JSON",
     "аргументы":{"граф":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей",
       "переменные":($p.create|map({"имя":.[0],"значение":.[1]})),"результат":$p.result}}}]} |
  graph_order as $order |
  if $tree and ($composite|not) and ($p.result|type=="array" and .[0]=="если") then
    # Привязка двух дескрипторов и скалярных полей выражения к контракту FUMA.
    ($p.create|map([.[0],(.[1]|tree_reference)])) as $bindings |
    # Проекция проверки на происхождение имени. Тип и примеры проверяются отдельно.
    def input_ref:
      tree_reference as $name |
      if fuma_tree_return([$bindings,$name,"доказано",true]) then ["переменная","вход"]
      else error("Не доказано происхождение имени дерева") end;
    fuma_tagged_rows($p.contract."вход"|tree_descriptor) as [$ready,$rows] |
    fuma_tagged_rows($p.contract."выход"|tree_descriptor) as [$wanted,$targets] |
    fuma_fork_addresses(fuma_expression_forks({"выражение":$p.result})) as [$complete,$addresses] |
    if $ready and $wanted and $complete and all($addresses[]; . as $address |
       [range(0;length) as $i | ($p.result|getpath($address[:$i])) |
         if type!="array" or length!=4 then error("Нужны две ветви дерева") else . end |
         [.[0],(.[1]|.[1][1] |= input_ref),$address[$i]]] as $edges |
       ($p.result|getpath($address)|.[2][1] |= input_ref) as $leaf |
       all($edges[]; (.[1][2]|type=="string")) and
       ($leaf[1]|type=="string") and ($leaf[2][2]|exact_safe_integer and .>=0) and
       (fuma_branch_edges($edges) as [$ok,$conditions] |
        $ok and fuma_tagged_expression([["если",$edges[-1][1],$leaf,$leaf],
          fuma_tagged_path([$rows,$conditions]),true,$targets])[0]))
    then . else error("Не доказано ожидание ветвей дерева") end
  elif $tree then
    ($p.create|map([.[0],(.[1]|tree_reference)])) as $bindings |
    ($p.result|type=="array" and .[0]=="массив") as $node |
    ($p.result|if $node then .[1:]|map(tree_reference) else [tree_reference] end) as $refs |
    ($p.contract."вход"|tree_descriptor) as $input |
    ($p.contract."выход"|del(."операции")|tree_descriptor) as $output |
    (if $node then fuma_tree_wrap([$input,$refs]) else $input end) as $shape |
    (if $composite then fuma_tree_composite_inclusion([$shape,$output,$p.contract."выход"."операции"])
     else fuma_tree_inclusion([$shape,$output]) end) as $proof |
    ($p.cases|all(.[]; ."вход" as $x |
      ."ожидание"==(if $node then ($refs|map($x)) else $x end))) as $examples |
    def admitted($result): all((["вход"]+$refs)[]; fuma_tree_return([$bindings,.,$result,$examples]));
    if admitted($proof) then .
    elif $composite and ($p.contract."выход"."операции"|length)>0 and $node and ($refs|length)>1 then
      if admitted(fuma_tree_composite_diagonal([$input,$output,$p.contract."выход"."операции",$refs]))
      then . else error("Не доказан возврат дерева") end
    elif ($p.contract."выход"."операции"|length)==0 and $node and ($refs|length)>1 and $proof=="опровергнуто" then
      fuma_tree_rename([$input,$output]) as $pair |
      fuma_tree_diagonal([$pair[0],$pair[3],$refs]) as $goals |
      if ($goals|length)>0 and all($goals[]; admitted(fuma_tree_compare(fuma_tree_union_goals([$pair,.]))))
      then . else error("Не доказан возврат дерева") end
    else error("Не доказан возврат дерева") end
  elif exact_result($p.contract."вход")!=$p.contract."выход"
  then error("Результат не соответствует контракту") else . end;

# Явный контракт проверяется отдельно от вывода без подсказок.
def verify_creation_plan_after_input_check($plan):
  . as $graph |
  ($plan | if has("definitions") then . else .definitions=$graph."определения" end |
    create_source_after_input_check($graph."идентификатор")) as $built |
  if $built!=$graph then error("План конструктора расходится с графом")
  else {verified:true,cases:($plan.cases|length)} end;
