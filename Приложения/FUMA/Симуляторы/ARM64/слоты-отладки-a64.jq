def debugSlotWords($available):
    ([
      {first:(if $available then 0 else 6 end), last:(if $available then 6 else 16 end),
       families:[["DBGBVR","8","9"],["DBGBCR","a","b"]]},
      {first:(if $available then 0 else 4 end), last:(if $available then 4 else 16 end),
       families:[["DBGWVR","c","d"],["DBGWCR","e","f"]]}
    ][]) as $range
    | "0123456789abcdef" as $digits
    | range($range.first;$range.last) as $index
    | $digits[$index:$index+1] as $digit
    | $range.families[] as $family
    | {register:($family[0]+"<n>_EL1"),encoding:($family[0]+"<m>_EL1"),index:$index} as $access
    | ($access + {operation:"A64.MRS",word:("d5300"+$digit+$family[1]+(if $available then "4" else "3" end))}),
      ($access + {operation:"A64.MSRregister",word:("d5100"+$digit+(if $available then $family[1]+"4" else $family[2]+"f" end))});
