def metric($n;$total):
    {count:$n,total:$total,percent:(if $total==0 then null else (($n*1000/$total|round)/10) end)};

# Повторные включения одного определения считаются в каждом контексте вызова.
def type_coverage:
  def graphs(test): metric(([.[]|select(test)]|length);length);
  def natural: type=="number" and .>=0 and floor==.;
  if length==0 or any(.[];
    (.definitions|type)!="array" or
    (has("declaredContract") and (.declaredContract |
      type!="object" or .verified!=true or (.cases|natural|not) or .cases==0)) or
    (.translation|(.root|IN("checked","conditional","dynamic")|not) or
      (.status|IN("checked","dynamic")|not) or (.count|natural|not) or
      (.closed|natural|not) or .closed>.count) or .translation.count>(.definitions|length))
  then error("Неполные или противоречивые данные покрытия типов") else
    (map(.definitions|length)|add) as $total |
    {localSignatures:metric((map(.translation.count)|add);$total),
     closedLocalResults:metric((map(.translation.closed)|add);$total),
     allLocalSignatures:graphs(.translation.count==(.definitions|length)),
     inferredRoots:graphs(.translation.root!="dynamic"),
     contractOnlyRoots:graphs(.translation.root=="dynamic" and has("declaredContract")),
     coveredRoots:graphs(.translation.root!="dynamic" or has("declaredContract")),
     conditionalRoots:graphs(.translation.root=="conditional"),
     dynamicRoots:graphs(.translation.root=="dynamic"),
     checkedGraphs:graphs(.translation.status=="checked")}
  end;

# Одно имя — одна единица, включая перегрузки. Справочники без аргумента не считаем.
def migration($generated;$manual;$extra):
  [$generated|split("\n")[]|scan("^def (fuma_[a-z0-9_]+)\\(\\$arg\\):")|.[0]] as $rules |
  # Считаем прямые вызовы, исключая текстовые упоминания и части других имён.
  def direct: [split("\n")[]|gsub("\"(?:\\\\.|[^\"\\\\])*\"|#.*$";" ")|
    scan("(?<![a-zA-Z0-9_])(fuma_[a-z0-9_]+)\\s*\\(")|.[0]] | unique;
  ($manual|direct) as $calls | ($extra|direct) as $other |
  ($manual|split("\n")|reduce .[] as $line ({inside:false,blocks:0,names:[]};
    if $line=="# BEGIN TYPE CORE" then
      if .inside then error("Вложенная область типизации") else .inside=true end
    elif $line=="# END TYPE CORE" then
      if .inside then .inside=false | .blocks+=1 else error("Лишний конец области типизации") end
    elif .inside and ($line|startswith("def ")) then
      .names+=[($line|capture("^def (?<name>[a-zA-Z0-9_]+)").name)]
    else . end)) as $core |
  if ($rules|length)==0 or $core.inside or $core.blocks==0 or ($rules|unique|length)!=($rules|length) or
     ($rules-$calls-$other|length)>0
  then error("Проверьте границы ядра и подключение правил типизации") else
    ($rules-($rules-$calls)|length) as $n | metric($n;$n+($core.names|unique|length))
  end;
def migration($generated;$manual): migration($generated;$manual;"");

def progress_bar($n;$total):
  if $total<=0 or $n<0 or $n>$total then error("Неверные границы шкалы") else
    ($n*20/$total|floor) as $filled | "█"*$filled+"░"*(20-$filled)
  end;

def type_progress:
  def row($name): "\($name)  \(progress_bar(.count;.total))  \(.percent)%  (\(.count)/\(.total))";
  (.migration | row("Перенос jq → FUMA")),
  (.coverage.inferredRoots | row("Вывод без подсказок")),
  (.coverage.coveredRoots | row("С учётом контрактов")),
  "Функций на jq — \(.migration.total-.migration.count). Графов с условиями на вход — \(.coverage.conditionalRoots.count), без условий — \(.coverage.inferredRoots.count-.coverage.conditionalRoots.count).";
