# Проверяем сохранённую десятичную запись до округления арифметикой jq.
def exact_safe_integer:
  type=="number" and fabs<=9007199254740991 and floor==. and
  (tostring |
    if test("^-?[0-9]+$") then true
    else
      capture("^-?(?<whole>[0-9]+)(?:[.](?<frac>[0-9]+))?(?:[Ee](?<exp>[+-]?[0-9]+))?$") |
      (.frac // "") as $fraction | (.whole+$fraction) as $digits |
      ($digits|test("^0+$")) or
      (($digits|sub("0+$";"")|length) <= ((.whole|length)+((.exp // "0")|ltrimstr("+")|tonumber)))
    end);

# Короткая запись значений графа. Слова true, false и null зарезервированы.
def path_word: "[\\p{L}_][\\p{L}\\p{M}0-9_-]*(?:\\.(?:0|[1-9][0-9]*)){1,9}";
def is_path_word: test("\\A"+path_word+"\\z");
def path_value:
  split(".") | ["путь",["переменная",.[0]]] + (.[1:]|map(fromjson));
def short_path:
  type=="array" and .[0]=="путь" and length>=3 and length<=11 and
  (.[1]|type=="array" and length==2 and .[0]=="переменная" and (.[1]|type=="string")) and
  all(.[2:][]; type=="number") and
  (.[1][1]|test("\\A[\\p{L}_][\\p{L}\\p{M}0-9_-]*\\z")) and all(.[2:][]; tojson|test("\\A[0-9]+\\z"));
def short_min:
  type=="array" and length==4 and .[0]=="если" and
  (.[2]|short_path) and (.[3]|short_path) and
  (.[1]|tojson)==(["меньше",.[2],.[3]]|tojson);
def minimum_word:
  "\\(минимум\\s+"+path_word+"\\s+"+path_word+"\\s*\\)";
def minimum_value:
  [scan(path_word)|path_value] | ["если",["меньше",.[0],.[1]],.[0],.[1]];
def bare_name:
  .!="true" and .!="false" and .!="null" and
  test("\\A[\\p{L}_][\\p{L}\\p{M}0-9._-]*\\z");
def fuma_text:
  if short_min then "(минимум "+(.[2]|fuma_text)+" "+(.[3]|fuma_text)+")"
  elif short_path then .[1][1]+"."+(.[2:]|map(tojson)|join("."))
  elif type=="array" then "(" + (map(fuma_text)|join(" ")) + ")"
  elif type=="object" then
    "{" + (to_entries|map((.key|fuma_text)+":"+(.value|fuma_text))|join(" ")) + "}"
  elif type=="string" and bare_name and .!="минимум" and (is_path_word|not) then .
  else tojson end;

def fuma_read:
  # Последняя альтернатива не даёт пропустить незакрытую кавычку.
  [scan(minimum_word+"|\"(?:\\\\.|[^\"\\\\])*\"|[(){}:]|[ \\t\\r\\n]+|[^(){}:\" \\t\\r\\n]+|\"")] as $tokens |
  # Выдаём только текущую лексему, чтобы не копировать весь префикс.
  ([$tokens[]|select(.==":")]|length) as $count |
  [foreach $tokens[] as $t ({end:false,gap:false};
    .out=[] |
    if ($t|test("\\A[ \\t\\r\\n]")) then .gap=true
    elif $t==":" or $t==")" or $t=="}" then
      .out += [if $t==")" then "]" else $t end] |
      .end=($t!=":") | .gap=false
    else
      if .end then
        if .gap then .out += [","] else error("Нужен разделитель") end
      else . end |
      .out += [($t |
        if .=="(" then "[" elif .=="{" then "{"
        elif startswith("(минимум") then minimum_value|tojson
        elif is_path_word then path_value|tojson
        elif bare_name then tojson
        elif startswith("\"") or test("\\A(?:true|false|null|-?(?:0|[1-9][0-9]*)(?:\\.[0-9]+)?(?:[eE][+-]?[0-9]+)?)\\z") then .
        else error("Недопустимая лексема") end)] |
      .end=($t!="(" and $t!="{") | .gap=false
    end; .out[])] | join("") | fromjson |
  if ([..|objects|length]|add//0)!=$count then error("Повтор ключа") else . end;
