def require($ok; $why): if $ok then . else error($why) end;
def stats:
  sort | {n:length, medianUs:((.[5]+.[6])/2), p95Us:.[11]};
require(.schema=="fum.a64-vz-page-strategies.1" and .format=="FUMPGC02" and
  (.samples|length)==72; "нужны 24 тройки")
| require(.pageSHA256=="00733c570c8f6ae285cbeab85b5477006903f8ec0553023a823b4c41156f34af"
  and (.imageSHA256|test("^[0-9a-f]{64}$")); "страница или образ")
| .samples as $s
| require(all(range(24); . as $i |
    $s[3*$i:3*$i+3] as $t |
    (["disk","recompute","mixed"] | . + .) as $order |
    ($t|map(.strategy))==$order[($i%3):($i%3+3)] and
    all($t[]; .sample==($i+1) and
      .mode==(if .strategy=="disk" or (.strategy=="mixed" and $i%2==0) then "hit" else "absent" end)
      and .computations==(if .mode=="hit" then 0 else 8 end)
      and ([.frequencyHz,.firstStart,.firstEnd,.ramStart,.ramEnd]|all(type=="number" and .>=0 and .==floor))
      and .frequencyHz>0 and .firstEnd>.firstStart and .ramStart>=.firstEnd and .ramEnd>=.ramStart)
  ); "нарушена тройка")
| [0,36] | map(. as $start | $s[$start:$start+36] | group_by(.strategy)
  | map({strategy:.[0].strategy, first:(map((.firstEnd-.firstStart)*1000000/.frequencyHz)|stats)}))
