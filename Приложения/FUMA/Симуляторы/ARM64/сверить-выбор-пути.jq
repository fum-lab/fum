def require($ok; $why): if $ok then . else error($why) end;
def natural: type=="number" and .>=0 and .==floor;
def elapsed: .firstEnd-.firstStart;
def median: sort | (.[5]+.[6])/2;
require(.schema=="fum.a64-vz-history-choice.1" and (.samples|length)==72 and (.choices|length)==24
  and .historySHA256=="c45caf2520e935696fcecda6d002f7b0a3213fdc0588b125b540d3d61d636ea7"
  and .policySHA256=="f7dcdcb17b6ac8b487d77719aa2a27a6f25fb56e3a042e1a20e8c1e0a67a7631"
  and .policyBytes==924 and (.imageSHA256|test("^[0-9a-f]{64}$")); "история, правило или объём")
| .samples as $s | .choices as $c
| require(($s|map(.frequencyHz)|unique|length)==1; "разные частоты")
| require(all(range(24); . as $i |
    $s[3*$i:3*$i+3] as $t |
    (if $i==0 then [0,0] else
      $s[3*$i-3:3*$i] | [(.[]|select(.strategy=="disk")|elapsed),(.[]|select(.strategy=="recompute")|elapsed)]
     end) as $past |
    (["disk","recompute","adaptive"] | . + .) as $order |
    ($t|map(.strategy))==$order[($i%3):($i%3+3)] and
    $c[$i].previousTicks==$past and $c[$i].read==(if $past[0]<$past[1] then 1 else 0 end) and
    $c[$i].address==(if $i<12 then 4120 else 8280 end) and ($c[$i].hostChoiceNs|natural and .>0) and
    all($t[]; .sample==($i+1) and
      .mode==(if .strategy=="disk" or (.strategy=="adaptive" and $c[$i].read==1) then "hit" else "absent" end)
      and [.computations,.virtioCacheReads]==(if .mode=="hit" then [0,9] else [8,1] end)
      and ([.frequencyHz,.firstStart,.firstEnd,.ramStart,.ramEnd,.hostPeakRSS]|all(natural))
      and .hostPeakRSS>0 and .frequencyHz>0 and elapsed>0 and .ramStart>=.firstEnd and .ramEnd>=.ramStart)
  ); "порядок, решение, время или счётчики")
| [0,12] | map(. as $i |
    {address:$c[$i].address, reads:($c[$i:$i+12]|map(.read)|add),
     choiceUs:($c[$i:$i+12]|map(.hostChoiceNs/1000)|median),
     results:($s[3*$i:3*$i+36] | group_by(.strategy) |
       map({strategy:.[0].strategy, firstUs:(map(elapsed*1000000/.frequencyHz)|median),
            peakRSS:(map(.hostPeakRSS)|max)}))})
