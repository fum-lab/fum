# Короткая запись значений графа. Слова true, false и null зарезервированы.
def bare_name:
  .!="true" and .!="false" and .!="null" and
  test("\\A[\\p{L}_][\\p{L}\\p{M}0-9._-]*\\z");
def fuma_text:
  if type=="array" then "(" + (map(fuma_text)|join(" ")) + ")"
  elif type=="object" then
    "{" + (to_entries|map((.key|fuma_text)+":"+(.value|fuma_text))|join(" ")) + "}"
  elif type=="string" and bare_name then .
  else tojson end;

def fuma_read:
  # Последняя альтернатива не даёт пропустить незакрытую кавычку.
  [scan("\"(?:\\\\.|[^\"\\\\])*\"|[(){}:]|[ \\t\\r\\n]+|[^(){}:\" \\t\\r\\n]+|\"")] as $tokens |
  reduce $tokens[] as $t ({out:[],keys:0,end:false,gap:false};
    if ($t|test("\\A[ \\t\\r\\n]")) then .gap=true
    elif $t==":" or $t==")" or $t=="}" then
      if $t==":" then .keys+=1 else . end |
      .out += [if $t==")" then "]" else $t end] |
      .end=($t!=":") | .gap=false
    else
      if .end then
        if .gap then .out += [","] else error("Нужен разделитель") end
      else . end |
      .out += [($t |
        if .=="(" then "[" elif .=="{" then "{"
        elif bare_name then tojson
        elif startswith("\"") or test("\\A(?:true|false|null|-?(?:0|[1-9][0-9]*)(?:\\.[0-9]+)?(?:[eE][+-]?[0-9]+)?)\\z") then .
        else error("Недопустимая лексема") end)] |
      .end=($t!="(" and $t!="{") | .gap=false
    end) |
  .keys as $count | (.out|join("")|fromjson) |
  if ([..|objects|length]|add//0)!=$count then error("Повтор ключа") else . end;
