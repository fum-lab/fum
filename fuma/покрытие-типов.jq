# Повторные включения одного определения считаются в каждом контексте вызова.
def type_coverage:
  def metric($n;$total):
    {count:$n,total:$total,percent:(if $total==0 then null else (($n*1000/$total|round)/10) end)};
  def graphs(test): metric(([.[]|select(test)]|length);length);
  def natural: type=="number" and .>=0 and floor==.;
  if length==0 or any(.[];
    (.definitions|type)!="array" or
    (.translation|(.root|IN("checked","conditional","dynamic")|not) or
      (.status|IN("checked","dynamic")|not) or (.count|natural|not) or
      (.closed|natural|not) or .closed>.count) or .translation.count>(.definitions|length))
  then error("Неполные или противоречивые данные покрытия типов") else
    (map(.definitions|length)|add) as $total |
    {localSignatures:metric((map(.translation.count)|add);$total),
     closedLocalResults:metric((map(.translation.closed)|add);$total),
     allLocalSignatures:graphs(.translation.count==(.definitions|length)),
     inferredRoots:graphs(.translation.root!="dynamic"),
     conditionalRoots:graphs(.translation.root=="conditional"),
     dynamicRoots:graphs(.translation.root=="dynamic"),
     checkedGraphs:graphs(.translation.status=="checked")}
  end;
