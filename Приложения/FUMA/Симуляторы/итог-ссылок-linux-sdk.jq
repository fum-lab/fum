# Идентификаторы графов и ссылки компилятора считаются раздельно.
def graphSymbol:
  split("::SYNTHESIZED::")[0] |
  if startswith("s:") then sub("^s:"; "$s") | sub("cfc$"; "cfC")
  elif startswith("c:@F@") then sub("^c:@F@"; "")
  else empty end;

($keys[0]) as $names |
($ids | split("\n") | map(select(length > 0) | graphSymbol) |
  reduce .[] as $symbol ({}; .[$symbol] = true)) as $known |
($refs | split("\n") | map(select(length > 0) | split("\t") |
  {i:(.[0]|tonumber), op:.[1], symbol:.[2]})) as $rows |
if ($rows | map(select(.op == "probe") | .i) | sort) != [range(0;$names|length)] or
   any($rows[]; .i < 0 or .i >= ($names|length))
then error("Нарушена полнота проб SIL") else . end |
($rows | map(select(.op != "probe")) | group_by(.i) |
  map({key:(.[0].i|tostring),value:(map(del(.i))|unique)}) | from_entries) as $map |
($names | to_entries | map(
  ($map[(.key | tostring)] // []) as $refs |
  {"ключ":.value, "ссылки":$refs,
   "совпадения":[$refs[] | select(.op == "function_ref" and $known[.symbol]) | .symbol]}
)) as $items |
{
  "итог":{
    "схема":"fum.фактические-ссылки-sil-linux-sdk.1",
    "ключей":($items|length),
    "сПрямойСсылкой":([$items[] | select(any(.["ссылки"][]; .op == "function_ref"))]|length),
    "сДинамическойДиспетчеризацией":([$items[] | select(any(.["ссылки"][]; .op != "function_ref"))]|length),
    "сСовпадениемВГрафах":([$items[] | select(.["совпадения"]|length > 0)]|length),
    "безИзвлечённыхСсылок":([$items[] | select(.["ссылки"]|length == 0)]|length)
  },
  "записи":$items
}
